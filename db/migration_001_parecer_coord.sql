-- =============================================================================
-- Migration 001 — Adicionar status 'parecer_coord'
-- =============================================================================
-- Contexto:
--   Adiciona uma fase intermediária entre 'em_analise_coord' e 'aprovado'/'rejeitado'.
--   Representa o momento em que a coordenação emitiu seu parecer e o processo
--   retorna ao SIG para a decisão final.
--
-- Fluxo atualizado:
--   novo → em_revisao_ia → triagem_sig → em_analise_coord
--       → parecer_coord → aprovado | rejeitado | revisao_solicitada
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
-- =============================================================================

-- 1. Remove o CHECK constraint atual
ALTER TABLE public.requerimentos
    DROP CONSTRAINT IF EXISTS requerimentos_status_check;

-- 2. Recria com o novo valor incluído
ALTER TABLE public.requerimentos
    ADD CONSTRAINT requerimentos_status_check
    CHECK (status IN (
        'novo',
        'em_revisao_ia',
        'triagem_sig',
        'em_analise_coord',
        'parecer_coord',
        'aprovado',
        'rejeitado',
        'revisao_solicitada',
        'cancelado'
    ));

-- Verificação:
-- SELECT conname, pg_get_constraintdef(oid)
-- FROM   pg_constraint
-- WHERE  conrelid = 'public.requerimentos'::regclass
-- AND    conname  = 'requerimentos_status_check';
