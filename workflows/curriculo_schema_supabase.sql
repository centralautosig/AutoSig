-- =============================================================================
-- SETUP — Tabelas de Currículo de Curso no Supabase (schema public)
-- Execute este script no SQL Editor do Supabase antes de usar o editor.
--
-- Estas tabelas são o espelho "vigente" dos currículos.
-- O histórico de versões é gerenciado pelo n8n (bronze.curriculo_raw).
-- =============================================================================

-- ── Currículos (metadados do curso) ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.curriculos (
  id                        SERIAL PRIMARY KEY,
  codigo                    VARCHAR(20)   NOT NULL,       -- ex: '655'
  curriculo_codigo          VARCHAR(20)   NOT NULL,       -- ex: '20201'
  nome                      VARCHAR(300),                 -- ex: 'Engenharia de Computação'
  campus                    VARCHAR(100),                 -- ex: 'Araranguá'
  habilitacao               VARCHAR(200),
  titulacao                 VARCHAR(200),                 -- ex: 'Engenheiro de Computação'
  diplomado_em              VARCHAR(200),
  objetivo                  TEXT,
  periodo_min_semestres     INT,
  periodo_max_semestres     INT,
  carga_horaria_ufsc_ha     INT,
  carga_horaria_cne_h       INT,
  carga_horaria_estagio_ha  INT,
  aulas_semanais_min        INT,
  aulas_semanais_max        INT,
  coordenador               VARCHAR(200),
  telefone                  VARCHAR(30),
  ativo                     BOOLEAN       DEFAULT TRUE,
  updated_at                TIMESTAMPTZ   DEFAULT NOW(),
  updated_by                VARCHAR(200),
  UNIQUE (codigo, curriculo_codigo)
);

COMMENT ON TABLE public.curriculos IS
  'Dados vigentes dos currículos de cursos UFSC. Editado via painel SIG Staff.';

-- ── Disciplinas vinculadas a cada currículo ───────────────────────────────────
CREATE TABLE IF NOT EXISTS public.curriculo_disciplinas (
  id                SERIAL PRIMARY KEY,
  curriculo_id      INT           NOT NULL REFERENCES public.curriculos(id) ON DELETE CASCADE,
  curriculo_codigo  VARCHAR(20)   NOT NULL,
  curso_codigo      VARCHAR(20),
  codigo            VARCHAR(20)   NOT NULL,        -- ex: 'DEC0012'
  nome              VARCHAR(300)  NOT NULL,
  tipo              VARCHAR(20),                   -- 'Obrigatória' | 'Optativa' | 'Eletiva' | 'Específica'
  tipo_raw          VARCHAR(5),                    -- 'Ob' | 'Op' | 'Es' | 'Ex'
  carga_horaria_ha  INT,                           -- horas-aula totais no semestre
  aulas_semanais    INT,                           -- aulas por semana
  fase              INT,                           -- NULL = disciplina optativa
  ementa            TEXT,
  equivalentes      JSONB         DEFAULT '[]',    -- array de códigos ex: ["DEC7143","DEC7531"]
  pre_requisitos    JSONB         DEFAULT '[]',    -- array de códigos
  pre_ch            INT,                           -- pré-requisito em horas (ex: 1080)
  ativo             BOOLEAN       DEFAULT TRUE,
  updated_at        TIMESTAMPTZ   DEFAULT NOW()
);

COMMENT ON TABLE public.curriculo_disciplinas IS
  'Disciplinas de cada currículo. Toda vez que o currículo é salvo pelo editor SIG, '
  'as linhas antigas são removidas e as novas são inseridas.';

-- Índices de consulta
CREATE INDEX IF NOT EXISTS idx_curriculo_disciplinas_curriculo
  ON public.curriculo_disciplinas (curriculo_id, ativo);

CREATE INDEX IF NOT EXISTS idx_curriculo_disciplinas_fase
  ON public.curriculo_disciplinas (curriculo_id, fase, ativo);

-- ── Row Level Security (RLS) ──────────────────────────────────────────────────
-- Habilite RLS e adicione políticas conforme o perfil de acesso desejado.
-- Exemplo mínimo: somente usuários autenticados podem ler e escrever.

ALTER TABLE public.curriculos            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.curriculo_disciplinas ENABLE ROW LEVEL SECURITY;

-- Leitura: qualquer usuário autenticado pode ver currículos
CREATE POLICY "curriculos_read" ON public.curriculos
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "curriculo_disciplinas_read" ON public.curriculo_disciplinas
  FOR SELECT USING (auth.role() = 'authenticated');

-- Escrita: somente usuários autenticados (ajuste para perfil 'staff' se necessário)
CREATE POLICY "curriculos_write" ON public.curriculos
  FOR ALL USING (auth.role() = 'authenticated');

CREATE POLICY "curriculo_disciplinas_write" ON public.curriculo_disciplinas
  FOR ALL USING (auth.role() = 'authenticated');

-- =============================================================================
-- DADOS DE EXEMPLO — remova após confirmar o funcionamento
-- =============================================================================
/*
INSERT INTO public.curriculos (
  codigo, curriculo_codigo, nome, campus,
  habilitacao, titulacao, diplomado_em,
  periodo_min_semestres, periodo_max_semestres,
  carga_horaria_ufsc_ha, carga_horaria_cne_h,
  aulas_semanais_min, aulas_semanais_max,
  coordenador
) VALUES (
  '655', '20201',
  'Engenharia de Computação', 'Araranguá',
  'Engenharia de Computação', 'Engenheiro de Computação', 'Engenharia de Computação',
  10, 18,
  3888, 3600,
  14, 24,
  'Profº. Drº. Antonio Carlos Sobieranski'
);
*/
