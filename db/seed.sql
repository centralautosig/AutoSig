-- =============================================================================
-- SIG · Seed inicial — usuários da SIG e coordenações
-- =============================================================================
-- Aplicação:
--   psql -h localhost -U postgres -d autosig -f db/seed.sql
--
-- Substitua os e-mails pelos reais antes de aplicar.
-- =============================================================================

-- Usuários da SIG (acesso total)
INSERT INTO usuarios (email, nome, perfil, curso) VALUES
    ('sig.cts.ara@contato.ufsc.br', 'SIG · Coordenação Acadêmica Integrada', 'sig', NULL),
    ('moniquedemoraes@hotmail.com',  'Monique de Moraes',                    'sig', NULL)
ON CONFLICT (email) DO UPDATE
    SET perfil = EXCLUDED.perfil,
        nome   = COALESCE(EXCLUDED.nome, usuarios.nome);

-- Coordenações por curso (acesso ao kanban do próprio curso)
INSERT INTO usuarios (email, nome, perfil, curso) VALUES
    ('coord.engcomp.ara@contato.ufsc.br', 'Coord. Engenharia de Computação',                  'coordenacao', 'Engenharia de Computação'),
    ('coord.engenergia.ara@contato.ufsc.br', 'Coord. Engenharia de Energia',                  'coordenacao', 'Engenharia de Energia'),
    ('coord.fisio.ara@contato.ufsc.br',     'Coord. Fisioterapia',                            'coordenacao', 'Fisioterapia'),
    ('coord.medicina.ara@contato.ufsc.br',  'Coord. Medicina',                                'coordenacao', 'Medicina'),
    ('coord.tic.ara@contato.ufsc.br',       'Coord. Tecnologias da Informação e Comunicação', 'coordenacao', 'Tecnologias da Informação e Comunicação')
ON CONFLICT (email) DO UPDATE
    SET perfil = EXCLUDED.perfil,
        nome   = COALESCE(EXCLUDED.nome, usuarios.nome),
        curso  = EXCLUDED.curso;

-- Verificação
SELECT email, perfil, curso FROM usuarios ORDER BY perfil, curso, email;
