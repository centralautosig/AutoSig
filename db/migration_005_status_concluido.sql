-- =============================================================================
-- Migration 005 — Adicionar status 'concluido' ao check constraint
-- =============================================================================
-- Contexto:
--   O kanban do dashboard usa 'concluido' como estado final unificado,
--   mas o constraint original só tinha 'aprovado' e 'rejeitado'.
--   Esta migration adiciona 'concluido' à lista de valores permitidos.
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
-- =============================================================================

-- 1. Remove o constraint atual
ALTER TABLE public.requerimentos
    DROP CONSTRAINT IF EXISTS requerimentos_status_check;

-- 2. Recria com 'concluido' incluído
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
        'cancelado',
        'concluido'
    ));

-- Verificação:
-- SELECT pg_get_constraintdef(oid)
-- FROM pg_constraint
-- WHERE conrelid = 'public.requerimentos'::regclass
-- AND conname = 'requerimentos_status_check';
