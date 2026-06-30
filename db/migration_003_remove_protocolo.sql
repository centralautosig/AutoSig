-- =============================================================================
-- Migration 003 — Remover protocolo e atualizar RPC de submissão
-- =============================================================================
-- Contexto:
--   O número de protocolo foi removido do projeto. O requerimento é identificado
--   pelo seu id (BIGSERIAL) gerado pelo banco. O n8n e os e-mails de confirmação
--   passam a referenciar o id diretamente.
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
-- =============================================================================


-- =============================================================================
-- 1. DROPAR VIEW dependente (obrigatório antes de remover a coluna)
-- =============================================================================

DROP VIEW IF EXISTS public.vw_requerimentos_kanban;


-- =============================================================================
-- 2. REMOVER COLUNA protocolo de public.requerimentos
-- =============================================================================

-- Remove o índice antes de dropar a coluna
DROP INDEX IF EXISTS public.idx_req_protocolo;

-- Remove a coluna (e o UNIQUE constraint junto)
ALTER TABLE public.requerimentos
    DROP COLUMN IF EXISTS protocolo;


-- =============================================================================
-- 3. RECRIAR VIEW vw_requerimentos_kanban (sem protocolo)
-- =============================================================================

CREATE OR REPLACE VIEW public.vw_requerimentos_kanban AS
SELECT
    r.id,
    r.status,
    r.nome_aluno,
    r.matricula,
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
-- 4. RECRIAR RPC submeter_requerimento (sem protocolo no payload)
-- =============================================================================
-- Recebe um payload JSONB com os dados do aluno + array de validações.
-- Grava atomicamente: requerimentos → validacoes → disciplinas_cursadas.
-- Retorna o id gerado para o requerimento.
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
        status,
        payload_json
    ) VALUES (
        payload->>'nome_aluno',
        payload->>'matricula',
        NULLIF(payload->>'cpf', ''),
        payload->>'curso',
        payload->>'email',
        NULLIF(payload->>'telefone', ''),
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
-- Verificação após execução:
--   SELECT column_name FROM information_schema.columns
--   WHERE table_name = 'requerimentos' AND table_schema = 'public'
--   ORDER BY ordinal_position;
-- =============================================================================
