-- =============================================================================
-- Migration 004 — Adicionar numero_processo a requerimentos
-- =============================================================================
-- Contexto:
--   Campo preenchido manualmente pela SIG durante o processamento do pedido.
--   Corresponde ao número gerado no SPA/SOLAR da UFSC para o processo físico.
--   Utilizado para busca no dashboard e para rastreio interno.
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
-- =============================================================================

ALTER TABLE public.requerimentos
    ADD COLUMN IF NOT EXISTS numero_processo TEXT;

CREATE INDEX IF NOT EXISTS idx_req_numero_processo
    ON public.requerimentos(numero_processo)
    WHERE numero_processo IS NOT NULL;

-- Verificação:
-- SELECT column_name, data_type FROM information_schema.columns
-- WHERE table_name = 'requerimentos' AND column_name = 'numero_processo';
