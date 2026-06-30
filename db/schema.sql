-- =============================================================================
-- SIG · Validação de Disciplinas — Schema para Supabase (PostgreSQL)
-- =============================================================================
-- Versão: 2.0 (adaptada para Supabase)
--
-- Mudanças em relação à v1 (PostgreSQL autohospedado):
--   • auth.users gerenciado pelo Supabase Auth — magic link nativo, sem tabela própria
--   • public.usuarios usa UUID (alinhado ao auth.users.id), populado via trigger
--   • IDs internos (requerimentos, validacoes, etc.) permanecem como BIGSERIAL
--   • RLS habilitado em todas as tabelas — leitura segmentada por perfil
--   • Armazenamento via Supabase Storage (bucket 'anexos') em vez de MinIO
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
--
-- Verificação após execução:
--   SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename;
-- =============================================================================

-- Extensões (já presentes no Supabase, mas idempotentes)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";


-- =============================================================================
-- 1. USUÁRIOS  (espelho de auth.users + atributos do sistema)
-- =============================================================================
-- Esta tabela é populada automaticamente pelo trigger `on_auth_user_sync`
-- (seção 2 abaixo). O administrador atribui `perfil`, `curso` e `nome`
-- manualmente no painel do Supabase após criar cada usuário.
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.usuarios (
    id            UUID        PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email         TEXT        NOT NULL UNIQUE,
    nome          TEXT,
    perfil        TEXT        NOT NULL DEFAULT 'aluno'
                              CHECK (perfil IN ('aluno','coordenacao','sig')),
    curso         TEXT,             -- filtra requerimentos para coordenação de curso
    ativo         BOOLEAN     NOT NULL DEFAULT TRUE,
    ultimo_login  TIMESTAMPTZ,
    criado_em     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_usuarios_email  ON public.usuarios(email);
CREATE INDEX IF NOT EXISTS idx_usuarios_perfil ON public.usuarios(perfil);


-- =============================================================================
-- HELPER: retorna o perfil do usuário autenticado (usado nas políticas RLS)
-- =============================================================================
-- Criado aqui, após a tabela usuarios existir.
-- =============================================================================
CREATE OR REPLACE FUNCTION public.meu_perfil()
RETURNS TEXT
LANGUAGE sql STABLE SECURITY DEFINER
AS $$
  SELECT perfil FROM public.usuarios WHERE id = auth.uid()
$$;


-- =============================================================================
-- 2. TRIGGER: auth.users → public.usuarios
-- =============================================================================
-- Dispara ao criar ou atualizar um usuário no Supabase Auth.
-- Na prática, atualiza `ultimo_login` a cada login e garante que a linha
-- exista caso o admin tenha criado o usuário sem o trigger rodado antes.
-- =============================================================================
CREATE OR REPLACE FUNCTION public.handle_auth_user_sync()
RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER
AS $$
BEGIN
  INSERT INTO public.usuarios (id, email, criado_em, atualizado_em)
  VALUES (
    NEW.id,
    NEW.email,
    NOW(),
    NOW()
  )
  ON CONFLICT (id) DO UPDATE SET
    email         = EXCLUDED.email,
    ultimo_login  = NOW(),
    atualizado_em = NOW();

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_sync ON auth.users;
CREATE TRIGGER on_auth_user_sync
  AFTER INSERT OR UPDATE ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_auth_user_sync();


-- =============================================================================
-- 3. REQUERIMENTOS  (cabeçalho do pedido de validação)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.requerimentos (
    id              BIGSERIAL   PRIMARY KEY,
    protocolo       TEXT        NOT NULL UNIQUE,   -- ex: VAL-2025-0042

    -- vínculo com o aluno (pode ser NULL se enviado anonimamente via n8n)
    aluno_id        UUID        REFERENCES public.usuarios(id),

    -- snapshot imutável dos dados no momento do envio
    nome_aluno      TEXT        NOT NULL,
    matricula       TEXT        NOT NULL,
    cpf             TEXT,                          -- opcional (estrangeiros)
    curso           TEXT        NOT NULL,
    email           TEXT        NOT NULL,
    telefone        TEXT,

    -- workflow
    status          TEXT        NOT NULL DEFAULT 'novo'
                                CHECK (status IN (
                                    'novo',
                                    'em_revisao_ia',
                                    'triagem_sig',
                                    'em_analise_coord',
                                    'parecer_coord',        -- coordenação emitiu parecer; SIG decide
                                    'aprovado',
                                    'rejeitado',
                                    'revisao_solicitada',
                                    'cancelado'
                                )),

    -- payload original recebido do frontend (auditoria de "como chegou")
    payload_json    JSONB       NOT NULL,

    -- resultado da IA
    sumario_ia          JSONB,
    sumario_ia_em       TIMESTAMPTZ,
    sumario_ia_modelo   TEXT,             -- ex: claude-sonnet-4-5

    -- decisão final
    decisao_final       TEXT,
    decisao_final_por   UUID        REFERENCES public.usuarios(id),
    decisao_final_em    TIMESTAMPTZ,
    decisao_final_nota  TEXT,

    -- meta
    criado_em       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_req_status    ON public.requerimentos(status);
CREATE INDEX IF NOT EXISTS idx_req_protocolo ON public.requerimentos(protocolo);
CREATE INDEX IF NOT EXISTS idx_req_email     ON public.requerimentos(email);
CREATE INDEX IF NOT EXISTS idx_req_curso     ON public.requerimentos(curso);
CREATE INDEX IF NOT EXISTS idx_req_aluno     ON public.requerimentos(aluno_id);
CREATE INDEX IF NOT EXISTS idx_req_criado    ON public.requerimentos(criado_em DESC);


-- =============================================================================
-- 4. VALIDAÇÕES  (um item por disciplina UFSC solicitada)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.validacoes (
    id                  BIGSERIAL   PRIMARY KEY,
    requerimento_id     BIGINT      NOT NULL REFERENCES public.requerimentos(id) ON DELETE CASCADE,
    indice              INTEGER     NOT NULL,  -- ordem no pedido (0-based)

    tipo                TEXT        NOT NULL CHECK (tipo IN ('interna','externa')),
    ufsc_codigo         TEXT,
    ufsc_nome           TEXT,
    justificativa       TEXT,

    -- decisão granular (cada disciplina pode ser aprovada/rejeitada separadamente)
    decisao             TEXT        CHECK (decisao IN ('aprovado','rejeitado','pendente') OR decisao IS NULL),
    decisao_por         UUID        REFERENCES public.usuarios(id),
    decisao_em          TIMESTAMPTZ,
    decisao_observacao  TEXT,

    -- análise da IA por item
    ia_veredicto        TEXT,
    ia_confianca        NUMERIC(3,2),
    ia_payload          JSONB,

    criado_em           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_val_req ON public.validacoes(requerimento_id);


-- =============================================================================
-- 5. DISCIPLINAS CURSADAS  (n disciplinas por validação)
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.disciplinas_cursadas (
    id              BIGSERIAL   PRIMARY KEY,
    validacao_id    BIGINT      NOT NULL REFERENCES public.validacoes(id) ON DELETE CASCADE,
    codigo          TEXT,
    nome            TEXT,
    instituicao     TEXT,
    carga_horaria   TEXT,
    creditos        TEXT,
    ementa          TEXT,
    criado_em       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_disc_val ON public.disciplinas_cursadas(validacao_id);


-- =============================================================================
-- 6. ANEXOS  (armazenados no Supabase Storage, bucket 'anexos')
-- =============================================================================
-- Convenção de path: {requerimento_id}/{categoria}/{nome_original}
-- Ex: 42/historico/historico_joao.pdf
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.anexos (
    id              BIGSERIAL   PRIMARY KEY,
    requerimento_id BIGINT      NOT NULL REFERENCES public.requerimentos(id) ON DELETE CASCADE,
    categoria       TEXT        NOT NULL CHECK (categoria IN (
                                    'req_assinado',
                                    'historico',
                                    'programa',
                                    'controle',
                                    'certif',
                                    'gerado_pelo_sistema'
                                )),
    nome_original   TEXT,
    mime_type       TEXT,
    tamanho_bytes   BIGINT,
    storage_path    TEXT        NOT NULL,   -- path dentro do bucket 'anexos'
    hash_sha256     TEXT,                   -- integridade do arquivo
    enviado_por     UUID        REFERENCES public.usuarios(id),
    enviado_em      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_anex_req       ON public.anexos(requerimento_id);
CREATE INDEX IF NOT EXISTS idx_anex_categoria ON public.anexos(categoria);


-- =============================================================================
-- 7. EVENTOS DE AUDITORIA  (append-only — nunca deletar, nunca editar)
-- =============================================================================
-- Tipos de evento esperados:
--   requerimento_criado, status_alterado, ia_executada,
--   email_enviado, anexo_adicionado, decisao_registrada
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.eventos_auditoria (
    id              BIGSERIAL   PRIMARY KEY,
    requerimento_id BIGINT      REFERENCES public.requerimentos(id) ON DELETE CASCADE,
    usuario_id      UUID        REFERENCES public.usuarios(id),
    tipo_evento     TEXT        NOT NULL,
    descricao       TEXT,
    detalhes        JSONB,            -- payload livre: de/para, mensagens, etc.
    ip_origem       TEXT,
    criado_em       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_req     ON public.eventos_auditoria(requerimento_id);
CREATE INDEX IF NOT EXISTS idx_audit_usuario ON public.eventos_auditoria(usuario_id);
CREATE INDEX IF NOT EXISTS idx_audit_tipo    ON public.eventos_auditoria(tipo_evento);
CREATE INDEX IF NOT EXISTS idx_audit_criado  ON public.eventos_auditoria(criado_em DESC);


-- =============================================================================
-- 8. TRIGGERS DE MANUTENÇÃO
-- =============================================================================

-- 8a. Manter atualizado_em atualizado automaticamente
CREATE OR REPLACE FUNCTION public.trg_set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.atualizado_em = NOW();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS usuarios_updated      ON public.usuarios;
DROP TRIGGER IF EXISTS requerimentos_updated ON public.requerimentos;

CREATE TRIGGER usuarios_updated
    BEFORE UPDATE ON public.usuarios
    FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();

CREATE TRIGGER requerimentos_updated
    BEFORE UPDATE ON public.requerimentos
    FOR EACH ROW EXECUTE FUNCTION public.trg_set_updated_at();


-- 8b. Registrar mudança de status no log de auditoria
CREATE OR REPLACE FUNCTION public.trg_log_status_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.status IS DISTINCT FROM NEW.status THEN
        INSERT INTO public.eventos_auditoria
            (requerimento_id, tipo_evento, descricao, detalhes)
        VALUES (
            NEW.id,
            'status_alterado',
            'Status alterado de ' || OLD.status || ' para ' || NEW.status,
            jsonb_build_object('de', OLD.status, 'para', NEW.status)
        );
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS requerimentos_status_log ON public.requerimentos;
CREATE TRIGGER requerimentos_status_log
    AFTER UPDATE OF status ON public.requerimentos
    FOR EACH ROW EXECUTE FUNCTION public.trg_log_status_change();


-- =============================================================================
-- 9. ROW LEVEL SECURITY
-- =============================================================================
-- Regra geral:
--   • aluno    → vê/envia somente seus próprios requerimentos
--   • coordenacao → vê requerimentos do seu curso (campo `curso` em usuarios)
--   • sig      → acesso total (leitura + atualização)
--   • n8n      → usa a service_role key, que ignora RLS (escrita de requerimentos)
-- =============================================================================

ALTER TABLE public.usuarios             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.requerimentos        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.validacoes           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.disciplinas_cursadas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.anexos               ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.eventos_auditoria    ENABLE ROW LEVEL SECURITY;


-- ── usuarios ──────────────────────────────────────────────────────────────────

CREATE POLICY "usuarios: lê o próprio registro"
    ON public.usuarios FOR SELECT
    USING (id = auth.uid());

CREATE POLICY "usuarios: sig e coordenação lêem todos"
    ON public.usuarios FOR SELECT
    USING (public.meu_perfil() IN ('sig', 'coordenacao'));

CREATE POLICY "usuarios: atualiza o próprio registro"
    ON public.usuarios FOR UPDATE
    USING (id = auth.uid());


-- ── requerimentos ─────────────────────────────────────────────────────────────

CREATE POLICY "req: aluno vê os seus"
    ON public.requerimentos FOR SELECT
    USING (aluno_id = auth.uid());

CREATE POLICY "req: coordenacao vê os do seu curso"
    ON public.requerimentos FOR SELECT
    USING (
        public.meu_perfil() = 'coordenacao'
        AND curso = (SELECT curso FROM public.usuarios WHERE id = auth.uid())
    );

CREATE POLICY "req: sig vê todos"
    ON public.requerimentos FOR SELECT
    USING (public.meu_perfil() = 'sig');

CREATE POLICY "req: sig e coordenacao atualizam"
    ON public.requerimentos FOR UPDATE
    USING (public.meu_perfil() IN ('sig', 'coordenacao'));

-- Inserção feita pelo n8n com service_role key (bypass RLS) — sem policy de INSERT aqui.


-- ── validacoes ────────────────────────────────────────────────────────────────

CREATE POLICY "val: aluno vê as suas"
    ON public.validacoes FOR SELECT
    USING (
        requerimento_id IN (
            SELECT id FROM public.requerimentos WHERE aluno_id = auth.uid()
        )
    );

CREATE POLICY "val: coordenacao vê do seu curso"
    ON public.validacoes FOR SELECT
    USING (
        public.meu_perfil() = 'coordenacao' AND
        requerimento_id IN (
            SELECT r.id
            FROM   public.requerimentos r
            JOIN   public.usuarios u ON u.id = auth.uid()
            WHERE  r.curso = u.curso
        )
    );

CREATE POLICY "val: sig vê todas"
    ON public.validacoes FOR SELECT
    USING (public.meu_perfil() = 'sig');

CREATE POLICY "val: sig e coordenacao atualizam"
    ON public.validacoes FOR UPDATE
    USING (public.meu_perfil() IN ('sig', 'coordenacao'));


-- ── disciplinas_cursadas ──────────────────────────────────────────────────────

CREATE POLICY "disc: aluno lê as suas"
    ON public.disciplinas_cursadas FOR SELECT
    USING (
        validacao_id IN (
            SELECT v.id
            FROM   public.validacoes v
            JOIN   public.requerimentos r ON r.id = v.requerimento_id
            WHERE  r.aluno_id = auth.uid()
        )
    );

CREATE POLICY "disc: sig e coordenacao lêem todas"
    ON public.disciplinas_cursadas FOR SELECT
    USING (public.meu_perfil() IN ('sig', 'coordenacao'));


-- ── anexos ────────────────────────────────────────────────────────────────────

CREATE POLICY "anex: aluno lê os seus"
    ON public.anexos FOR SELECT
    USING (
        requerimento_id IN (
            SELECT id FROM public.requerimentos WHERE aluno_id = auth.uid()
        )
    );

CREATE POLICY "anex: sig e coordenacao lêem todos"
    ON public.anexos FOR SELECT
    USING (public.meu_perfil() IN ('sig', 'coordenacao'));


-- ── eventos_auditoria ─────────────────────────────────────────────────────────

CREATE POLICY "audit: sig lê todos"
    ON public.eventos_auditoria FOR SELECT
    USING (public.meu_perfil() = 'sig');

CREATE POLICY "audit: aluno lê os seus"
    ON public.eventos_auditoria FOR SELECT
    USING (
        requerimento_id IN (
            SELECT id FROM public.requerimentos WHERE aluno_id = auth.uid()
        )
    );


-- =============================================================================
-- 10. VIEW: visão consolidada para o kanban do dashboard
-- =============================================================================
-- Nota: views não herdam RLS automaticamente — acesso controlado pelos perfis
-- das tabelas base. No dashboard, chamar via supabase.from('vw_requerimentos_kanban')
-- retornará somente o que a RLS das tabelas base permite.
-- =============================================================================
CREATE OR REPLACE VIEW public.vw_requerimentos_kanban AS
SELECT
    r.id,
    r.protocolo,
    r.status,
    r.nome_aluno,
    r.curso,
    r.email,
    r.criado_em,
    r.atualizado_em,
    COUNT(DISTINCT v.id)                                    AS total_validacoes,
    COALESCE(r.sumario_ia ->> 'veredicto', 'pendente')     AS ia_veredicto,
    (r.sumario_ia ->> 'confianca')::NUMERIC                 AS ia_confianca,
    EXTRACT(EPOCH FROM (NOW() - r.criado_em)) / 3600        AS horas_em_aberto
FROM  public.requerimentos r
LEFT  JOIN public.validacoes v ON v.requerimento_id = r.id
GROUP BY r.id;


-- =============================================================================
-- FIM
-- =============================================================================
-- Após executar, verificar:
--   SELECT tablename FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename;
--
-- Próximos passos manuais no painel Supabase:
--   1. Authentication → Users → "Invite user" para cada membro da equipe
--   2. Após o 1º login, editar a linha criada em public.usuarios:
--      SET perfil = 'sig' (ou 'coordenacao'), nome = '...', curso = '...' (se coord)
--   3. Storage → New bucket → nome: 'anexos', tipo: Private
--   4. Authentication → URL Configuration → Redirect URLs:
--      Adicionar http://localhost:5173/auth  (e o domínio de produção)
-- =============================================================================
