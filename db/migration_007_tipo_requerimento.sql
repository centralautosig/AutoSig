-- =============================================================================
-- Migration 007 — Tipo de Requerimento
--
-- Adiciona suporte a múltiplos tipos de requerimento:
--   'validacao'   → Validação de Disciplinas (fluxo atual)
--   'equivalencia' → Equivalência de Disciplinas (novo, somente interno)
--
-- Passos:
--   1. Adicionar coluna tipo_requerimento
--   2. Atualizar RPC submeter_requerimento para gravar o tipo
--   3. Recriar a view vw_requerimentos_kanban incluindo o novo campo
-- =============================================================================

-- =============================================================================
-- 1. COLUNA tipo_requerimento
-- =============================================================================

ALTER TABLE public.requerimentos
  ADD COLUMN IF NOT EXISTS tipo_requerimento TEXT NOT NULL DEFAULT 'validacao';

-- Validação de domínio (aplicar depois de ADD COLUMN para evitar erro se já existir)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'requerimentos_tipo_requerimento_check'
  ) THEN
    ALTER TABLE public.requerimentos
      ADD CONSTRAINT requerimentos_tipo_requerimento_check
      CHECK (tipo_requerimento IN ('validacao', 'equivalencia'));
  END IF;
END $$;

-- =============================================================================
-- 2. ATUALIZAR RPC submeter_requerimento
-- =============================================================================
-- Agora lê payload->>'tipo_requerimento' e grava na tabela.
-- Mantém compatibilidade: se ausente no payload, usa 'validacao'.
-- =============================================================================

CREATE OR REPLACE FUNCTION public.submeter_requerimento(payload JSONB)
RETURNS BIGINT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_req_id    BIGINT;
    v_val_id    BIGINT;
    v_validacao JSONB;
    v_cursada   JSONB;
BEGIN
    -- ── 1. Inserir requerimento ───────────────────────────────────────────────
    INSERT INTO public.requerimentos (
        nome_aluno,
        matricula,
        cpf,
        curso,
        email,
        telefone,
        tipo_requerimento,
        status,
        payload_json
    ) VALUES (
        payload->>'nome_aluno',
        payload->>'matricula',
        NULLIF(payload->>'cpf', ''),
        payload->>'curso',
        payload->>'email',
        NULLIF(payload->>'telefone', ''),
        COALESCE(NULLIF(payload->>'tipo_requerimento', ''), 'validacao'),
        'novo',
        payload
    )
    RETURNING id INTO v_req_id;

    -- ── 2. Inserir validações ─────────────────────────────────────────────────
    FOR v_validacao IN
        SELECT * FROM jsonb_array_elements(payload->'validacoes')
    LOOP
        INSERT INTO public.validacoes (
            requerimento_id,
            indice,
            tipo,
            ufsc_codigo,
            ufsc_nome,
            justificativa
        ) VALUES (
            v_req_id,
            (v_validacao->>'indice')::INTEGER,
            v_validacao->>'tipo',
            v_validacao->>'ufsc_codigo',
            v_validacao->>'ufsc_nome',
            v_validacao->>'justificativa'
        )
        RETURNING id INTO v_val_id;

        -- ── 3. Inserir disciplinas cursadas ───────────────────────────────────
        FOR v_cursada IN
            SELECT * FROM jsonb_array_elements(v_validacao->'cursadas')
        LOOP
            INSERT INTO public.disciplinas_cursadas (
                validacao_id,
                codigo,
                nome,
                instituicao,
                carga_horaria,
                creditos,
                ementa
            ) VALUES (
                v_val_id,
                v_cursada->>'codigo',
                v_cursada->>'nome',
                v_cursada->>'instituicao',
                v_cursada->>'carga_horaria',
                v_cursada->>'creditos',
                v_cursada->>'ementa'
            );
        END LOOP;
    END LOOP;

    -- ── 4. Registrar evento de auditoria ──────────────────────────────────────
    INSERT INTO public.eventos_auditoria (requerimento_id, tipo_evento, descricao)
    VALUES (v_req_id, 'requerimento_criado', 'Requerimento submetido pelo aluno via formulário');

    RETURN v_req_id;
END;
$$;

-- =============================================================================
-- 3. RECRIAR VIEW vw_requerimentos_kanban (adiciona tipo_requerimento)
-- =============================================================================

DROP VIEW IF EXISTS public.vw_requerimentos_kanban;

CREATE OR REPLACE VIEW public.vw_requerimentos_kanban AS
SELECT
    r.id,
    r.status,
    r.tipo_requerimento,
    r.nome_aluno,
    r.matricula,
    r.curso,
    r.email,
    r.numero_processo,
    r.criado_em,
    r.atualizado_em,
    r.sumario_ia
FROM public.requerimentos r;

-- =============================================================================
-- Verificação após execução:
--   SELECT column_name FROM information_schema.columns
--   WHERE table_name = 'requerimentos' AND table_schema = 'public'
--   ORDER BY ordinal_position;
-- =============================================================================
