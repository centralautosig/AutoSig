-- =============================================================================
-- Migration 006 — Simplificar status: unificar estados finais em 'concluido'
-- =============================================================================
-- Contexto:
--   Os status 'aprovado', 'rejeitado', 'revisao_solicitada' e 'cancelado'
--   são removidos. Todos os requerimentos com esses valores passam a 'concluido'.
--
-- Status finais após esta migration:
--   novo → em_revisao_ia → triagem_sig → em_analise_coord → parecer_coord → concluido
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
-- =============================================================================

-- 1. Migrar registros existentes para 'concluido'
UPDATE public.requerimentos
SET status = 'concluido'
WHERE status IN ('aprovado', 'rejeitado', 'revisao_solicitada', 'cancelado');

-- 2. Recriar o constraint sem esses valores
ALTER TABLE public.requerimentos
    DROP CONSTRAINT IF EXISTS requerimentos_status_check;

ALTER TABLE public.requerimentos
    ADD CONSTRAINT requerimentos_status_check
    CHECK (status IN (
        'novo',
        'em_revisao_ia',
        'triagem_sig',
        'em_analise_coord',
        'parecer_coord',
        'concluido'
    ));

-- Verificação:
-- SELECT status, COUNT(*) FROM public.requerimentos GROUP BY status ORDER BY status;
