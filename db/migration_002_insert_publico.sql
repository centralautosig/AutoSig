-- =============================================================================
-- Migration 002 — Políticas de INSERT para o formulário público
-- =============================================================================
-- Contexto:
--   O formulário de requerimento é preenchido por alunos não autenticados.
--   As gravações usam a anon key do Supabase e precisam de políticas de INSERT
--   explícitas (RLS bloqueia tudo por padrão).
--
--   O n8n continua sendo chamado para processamento de IA, mas a persistência
--   principal agora é feita diretamente pelo frontend via SDK.
--
-- Como aplicar:
--   Supabase Dashboard → SQL Editor → New query → cole e execute
-- =============================================================================

-- ── requerimentos ─────────────────────────────────────────────────────────────
CREATE POLICY "req: inserção via formulário público"
    ON public.requerimentos FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

-- ── validacoes ────────────────────────────────────────────────────────────────
CREATE POLICY "val: inserção via formulário público"
    ON public.validacoes FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

-- ── disciplinas_cursadas ──────────────────────────────────────────────────────
CREATE POLICY "disc: inserção via formulário público"
    ON public.disciplinas_cursadas FOR INSERT
    TO anon, authenticated
    WITH CHECK (true);

-- Verificação:
-- SELECT policyname, cmd, roles
-- FROM   pg_policies
-- WHERE  schemaname = 'public'
-- ORDER  BY tablename, policyname;
