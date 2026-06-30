-- ===========================================================================
-- SEED — Currículo Medicina [Araranguá] 20251
-- Execute no SQL Editor do Supabase APÓS rodar curriculo_schema_supabase.sql
-- Fonte: CURRICULO_MEDICINA_[CAMPUS_ARARANGUÁ]_20251.pdf
-- Disciplinas: 43 (31 obrigatórias/estágio, 12 optativas)
-- Fases 9-12 = Internato (tipo Es, tratado como Obrigatória)
-- ===========================================================================

INSERT INTO public.curriculos (
  codigo, curriculo_codigo, nome, campus,
  habilitacao, titulacao, diplomado_em,
  objetivo,
  periodo_min_semestres, periodo_max_semestres,
  carga_horaria_ufsc_ha, carga_horaria_cne_h,
  carga_horaria_estagio_ha,
  aulas_semanais_min, aulas_semanais_max,
  coordenador, telefone, ativo
) VALUES (
  '656', '20251',
  'Medicina', 'Araranguá',
  'Medicina', 'Médico', 'Medicina',
  'O curso de Medicina do Campus Araranguá visa formar um médico com formação geral e humanista, de conduta ética, crítica e reflexiva, orientada por competência, com autonomia desenvolvida pela utilização de métodos construtivistas, integração ensino-pesquisa-extensão por meio de atendimento qualificado à saúde nos diversos cenários de prática segundo os princípios do SUS, e capacidade de atuar em quaisquer cenários da realidade profissional contemporânea.',
  12, 18,
  9144, 7200,
  3312,
  22, 48,
  'Prof.ª Dr.ª Tamiris Dal Bó Martinello', '37214680', TRUE
)
ON CONFLICT (codigo, curriculo_codigo) DO UPDATE SET
  nome                     = EXCLUDED.nome,
  campus                   = EXCLUDED.campus,
  habilitacao              = EXCLUDED.habilitacao,
  titulacao                = EXCLUDED.titulacao,
  diplomado_em             = EXCLUDED.diplomado_em,
  objetivo                 = EXCLUDED.objetivo,
  periodo_min_semestres    = EXCLUDED.periodo_min_semestres,
  periodo_max_semestres    = EXCLUDED.periodo_max_semestres,
  carga_horaria_ufsc_ha    = EXCLUDED.carga_horaria_ufsc_ha,
  carga_horaria_cne_h      = EXCLUDED.carga_horaria_cne_h,
  carga_horaria_estagio_ha = EXCLUDED.carga_horaria_estagio_ha,
  aulas_semanais_min       = EXCLUDED.aulas_semanais_min,
  aulas_semanais_max       = EXCLUDED.aulas_semanais_max,
  coordenador              = EXCLUDED.coordenador,
  telefone                 = EXCLUDED.telefone,
  updated_at               = NOW();

DO $$
DECLARE v_id INT;
BEGIN
  SELECT id INTO v_id FROM public.curriculos
    WHERE codigo = '656' AND curriculo_codigo = '20251';

  DELETE FROM public.curriculo_disciplinas WHERE curriculo_id = v_id;

  INSERT INTO public.curriculo_disciplinas
    (curriculo_id, curriculo_codigo, curso_codigo, codigo, nome, tipo, tipo_raw,
     carga_horaria_ha, aulas_semanais, fase, ementa, equivalentes, pre_requisitos, pre_ch, ativo)
  VALUES
    -- Fase 1
    (v_id, '20251', '656', 'DCM1101', 'Módulo Sequencial I', 'Obrigatória', 'Ob',
     432, 24, 1, 'Educação médica. Modelo pedagógico do curso de Medicina da UFSC Araranguá. Acompanhamento do desenvolvimento integral do ser humano, priorizando a adolescência.',
     '["DCM8200", "DCS8100", "DCS8101", "DCS8200"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1102', 'Habilidades e Humanidades I', 'Obrigatória', 'Ob',
     144, 8, 1, 'Introdução à história da Medicina, Antropologia e Sociologia em saúde. Habilidades e atitudes médicas na relação médico paciente. Comunicação em saúde. Abordagem dos aspectos éticos da relação médico paciente. Introdução dos aspectos psicodinâmicos. Psicologia da saúde. Educação em Direitos Humanos. Introdução ao estudo da semiologia médica.',
     '["DCS8111", "DCS8201"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1103', 'Saúde Coletiva I', 'Obrigatória', 'Ob',
     72, 4, 1, 'Introdução à Saúde Pública. Introdução à Saúde Coletiva. Introdução a Políticas Públicas. Introdução aos Sistemas de Saúde',
     '["DCS8121", "DCS8202", "DCS8302"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    -- Fase 2
    (v_id, '20251', '656', 'DCM1201', 'Módulo Sequencial II', 'Obrigatória', 'Ob',
     432, 24, 2, 'Acompanhamento do desenvolvimento integral e cuidados do ser humano, priorizando a gestação. Diagnóstico e acompanhamento da gravidez por meio da assistência e cuidados pré-natais.',
     '["DCM8203", "DCS8102", "DCS8110", "DCS8203"]'::jsonb, '["DCM1101"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1202', 'Habilidades e Humanidades II', 'Obrigatória', 'Ob',
     144, 8, 2, 'Habilidades e atitudes médicas na relação médico-paciente. Comunicação na Medicina. Humanidades como um conjunto de conceitos: filosóficos, históricos, sociológicos, antropológicos e psicológicos; relacionados a situações cotidianas de atenção à saúde individual e coletiva. Psicologia do desenvolvimento humano, possibilitando uma melhor compreensão do ser humano e das principais etapas do ciclo vital. Semiologia médica dos aparelhos e Sistemas.',
     '["DCS8112", "DCS8204"]'::jsonb, '["DCM1102"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1203', 'Saúde Coletiva II', 'Obrigatória', 'Ob',
     72, 4, 2, 'Ciências Humanas e Sociais em Saúde, Antropologia da Saúde; Sociologia da Saúde, Filosofia da Saúde.',
     '["DCM8305", "DCS8122", "DCS8205", "DCS8305"]'::jsonb, '["DCM1103"]'::jsonb, NULL, TRUE),
    -- Fase 3
    (v_id, '20251', '656', 'DCM1301', 'Módulo Sequencial III', 'Obrigatória', 'Ob',
     432, 24, 3, 'Acompanhamento do desenvolvimento integral e cuidados do ser humano, priorizando o recémnascido e a infância. Agravos comuns na infância.',
     '["DCS8103", "DCS8120"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1302', 'Habilidades e Humanidades III', 'Obrigatória', 'Ob',
     144, 8, 3, 'Habilidades e atitudes médicas na relação médico paciente. Comunicação na Medicina. Humanidades como um conjunto de conceitos: filosóficos, históricos, sociológicos, antropológicos e psicológicos; relacionados a situações cotidianas de atenção à saúde individual e coletiva. Psicologia do desenvolvimento humano, possibilitando uma melhor compreensão do ser humano e das principais etapas do ciclo vital. Semiologia médica dos aparelhos e sistemas.',
     '["DCS8113"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1303', 'Saúde Coletiva III', 'Obrigatória', 'Ob',
     144, 8, 3, 'Epidemiologia. Vigilância em Saúde . Extensão vinculada ao Programa Saúde Coletiva e Educação em Saúde',
     '["DCS8123", "DCS8304", "DCS8323"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    -- Fase 4
    (v_id, '20251', '656', 'DCM1401', 'Módulo Sequencial IV', 'Obrigatória', 'Ob',
     432, 24, 4, 'Acompanhamento do desenvolvimento integral e cuidados do ser humano, priorizando a saúde do homem. Principais problemas relacionados à saúde do homem, bem como as modificações, complicações e cuidados específicos. Extensão vinculada ao Programa Saúde Coletiva e Educação em Saúde.',
     '["DCM8104", "DCS8104", "DCS8130"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1402', 'Habilidades e Humanidades IV', 'Obrigatória', 'Ob',
     144, 8, 4, 'Habilidades e atitudes médicas na relação médico paciente. Comunicação na Medicina. Humanidades como um conjunto de conceitos: filosóficos, históricos, sociológicos, antropológicos e psicológicos; relacionados a deontologia médica e bioética. Semiologia médica dos aparelhos e sistemas.',
     '["DCS8114"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1403', 'Saúde Coletiva IV', 'Obrigatória', 'Ob',
     144, 8, 4, 'Planejamento em Saúde; Gestão em Saúde; Avaliação em Saúde; Monitoramento em Saúde; Financiamento em Saúde.',
     '["DCM8324", "DCS8124", "DCS8306", "DCS8324"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    -- Fase 5
    (v_id, '20251', '656', 'DCM1501', 'Módulo Sequencial V (EXT 36-a)', 'Obrigatória', 'Ob',
     432, 24, 5, 'Acompanhamento do desenvolvimento integral e cuidados do ser humano, priorizando a saúde da mulher. Principais problemas relacionados à saúde da mulher, bem como as modificações, complicações e cuidados específicos.',
     '["DCM8105", "DCS8105", "DCS8140"]'::jsonb, '["DCM1401"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1502', 'Habilidades e Humanidades V', 'Obrigatória', 'Ob',
     144, 8, 5, 'Relação médico paciente. Comunicação em saúde. Conceitos e práticas em biossegurança. Interdisciplinaridade e práticas multiprofissionais. Educação em Direitos Humanos. Semiologia médica especial.',
     '["DCS8115"]'::jsonb, '["DCM1402"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1503', 'Saúde Coletiva V e Metodologia da Pesquisa I', 'Obrigatória', 'Ob',
     144, 8, 5, 'Atenção Primária em Saúde I, Introdução à metodologia científica, Método científico, Projeto de pesquisa, Delineamento de pesquisa.',
     '["DCM8325", "DCS8307", "DCS8325"]'::jsonb, '["DCM1403"]'::jsonb, NULL, TRUE),
    -- Fase 6
    (v_id, '20251', '656', 'DCM1601', 'Módulo Sequencial VI', 'Obrigatória', 'Ob',
     432, 24, 6, 'Acompanhamento do desenvolvimento integral e cuidados do ser humano, priorizando o processo de envelhecimento. Principais problemas relacionados ao envelhecimento, bem como as complicações e cuidados relacionados à finitude da vida.',
     '["DCM8106", "DCS8106", "DCS8150"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1602', 'Habilidades e Humanidades VI', 'Obrigatória', 'Ob',
     144, 8, 6, 'Relação médico paciente. Comunicação em saúde. Interdisciplinaridade e práticas multiprofissionais. Semiologia médica especial e Psicopatologia',
     '["DCM8116", "DCS8116", "DCS8119"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1603', 'Medicina de Família e Comunidade I e Metodologia da Pesquisa II', 'Obrigatória', 'Ob',
     144, 8, 6, 'Atenção Primária em Saúde II. Métodos quantitativos. Métodos qualitativos. Produção de dados científicos Análise de dados. Divulgação científica.',
     '["DCM8326", "DCS8326"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1604', 'Trabalho de Conclusão de Curso I', 'Obrigatória', 'Ob',
     18, 1, 6, 'Elaboração, desenvolvimento e apresentação de Trabalho de Conclusão de Curso.',
     '["DCS8131"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    -- Fase 7
    (v_id, '20251', '656', 'DCM1701', 'Módulo Sequencial VII', 'Obrigatória', 'Ob',
     2, 24, 7, 'Acompanhamento do desenvolvimento e cuidados relacionados ao ser humano em todos os ciclos de vida. Abordagem ao paciente com doenças relacionadas aos sistemas do corpo humano.',
     '["CM8107"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1702', 'Habilidades e Humanidades VII', 'Obrigatória', 'Ob',
     4, 8, 7, 'Relação médico paciente. Comunicação em saúde. Medicina Legal e forense. Dilemas, problemas e conflitos na ética médica. Interdisciplinaridade e práticas multiprofissionais. O paciente crítico.',
     '["CS8117"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1703', 'Medicina de Família e Comunidade II (EXT', 'Obrigatória', 'Ob',
     2, 4, 7, 'Atenção Primária em Saúde III',
     '["CM8329"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1704', 'Trabalho de Conclusão de Curso II', 'Obrigatória', 'Ob',
     8, 1, 7, 'Elaboração, desenvolvimento e apresentação de Trabalho de Conclusão de Curso.',
     '[]'::jsonb, '[]'::jsonb, NULL, TRUE),
    -- Fase 8
    (v_id, '20251', '656', 'DCM1801', 'Módulo Sequencial VIII', 'Obrigatória', 'Ob',
     432, 24, 8, 'Acompanhamento do desenvolvimento integral e cuidados do ser humano em todos os ciclos de vida. Abordagem ao paciente com doenças e agravos relacionadas aos sistemas do corpo humano.',
     '["DCM8108", "DCM1701", "DCS8108", "DCS8170"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1802', 'Habilidades e Humanidades VIII', 'Obrigatória', 'Ob',
     144, 8, 8, 'Relação médico paciente. Comunicação em saúde. Medicina Legal e forense. Interdisciplinaridade e práticas multiprofissionais. Educação em Direitos Humanos. Técnica cirúrgica',
     '["DCS8118", "DCM1702"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1803', 'Medicina de Família e Comunidade III (EXT', 'Obrigatória', 'Ob',
     144, 8, 8, 'Atenção Primária em Saúde IV.',
     '["DCM8328", "DCM1703", "DCS8310", "DCS8328"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1804', 'Trabalho de Conclusão de Curso III', 'Obrigatória', 'Ob',
     18, 1, 8, 'Elaboração, desenvolvimento e apresentação de Trabalho de Conclusão de Curso.',
     '["DCS8133", "DCM1704"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    -- Fase 9 — Internato
    (v_id, '20251', '656', 'DCM1901', 'Internato Médico I', 'Obrigatória', 'Ob',
     828, 36, 9, 'Medicina de Família e Comunidade I, Clínica Médica I e Clínica Cirúrgica I. Bases conceituais da ESF. A Unidade Básica de Saúde, o território e a população adscrita. Assistência à população adscrita na perspectiva individual, familiar e comunitária. Estudo global das patologias clínicas mais comuns. Relação médico paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica com ênfase na interdisciplinaridade. Propedêutica e terapêutica das doenças prevalentes. Treinamento da prática médica sob supervisão. Promoção e proteção à saúde incluindo aspecto biopsicossocial e ambiental. Prevenção de riscos e agravos. Diagnóstico e tratamento das patologias de demanda em crianças, adultos, idosos e mulher em núcleo urbano diferente da área original de atuação. Saúde da Família. Exame ginecológico. Doenças mais prevalentes do trato genital feminino. Instrumentação dos principais procedimentos cirúrgicos em Ginecologia. Propiciar o atendimento na atenção integral da saúde da criança e do adolescente em suas diferentes fases do desenvolvimento. Desenvolvimento de conhecimentos, habilidades e atitudes para o atendimento na atenção primária em saúde. Trabalho em equipe interprofissional. NASF. Identificação de urgências e emergências, procedimentos de reanimação, indicação de UTI. Estudo para a formação de médicos generalista com conhecimento científico na área de emergências e urgências na atenção à saúde do Adulto, do Idoso, da Mulher e da Criança. Transtornos Psiquiátricos ma',
     '["DCS8145"]'::jsonb, '[]'::jsonb, 5598, TRUE),
    -- Fase 10 — Internato
    (v_id, '20251', '656', 'DCM1902', 'Internato Médico II', 'Obrigatória', 'Ob',
     828, 36, 10, 'Medicina de Família e Comunidade II, Pediatria I e Ginecologia e Obstetrícia I Bases conceituais da ESF. A Unidade Básica de Saúde, o território e a população adscrita. Assistência à população adscrita na perspectiva individual, familiar e comunitária. Estudo global das patologias clínicas mais comuns. Relação médico paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica com ênfase na interdisciplinaridade. Propedêutica e terapêutica das doenças prevalentes. Treinamento da prática médica sob supervisão. Promoção e proteção à saúde incluindo aspecto biopsicossocial e ambiental. Prevenção de riscos e agravos. Diagnóstico e tratamento das patologias de demanda em crianças, adultos, idosos e mulher em núcleo urbano diferente da área original de atuação. Saúde da Família. Exame ginecológico. Doenças mais prevalentes do trato genital feminino. Instrumentação dos principais procedimentos cirúrgicos em Ginecologia. Propiciar o atendimento na atenção integral da saúde da criança e do adolescente em suas diferentes fases do desenvolvimento. Desenvolvimento de conhecimentos, habilidades e atitudes para o atendimento na atenção primária em saúde. Trabalho em equipe interprofissional. NASF. Identificação de urgências e emergências, procedimentos de reanimação, indicação de UTI. Transtornos Psiquiátricos mais comuns Prevenção, Diagnóstico e Tratamento. Classificações. Síndromes. Higiene mental. Psicopatologia forense. Psico farmacoterapia. Relação médico paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica. Possibilidades de prevenção do adoecer psíquico em suas três dimensões. Abordagem do paciente psiquiátrico e seus familiares. O estágio propicia ao aluno trabalhar na atenção integral da saúde da criança e do adolescente em suas diferentes fases do desenvolvimento. Promoção e proteção à saúde incluindo aspectos biopsicossocial e ambiental. Prevenção de riscos e agravos. Propedêutica e terapêutica das doenças prevalentes. Desenvolvimento de conhecimentos, habilidades e atitudes para o atendimento. Estimular o desenvolvimento pessoal de princípios éticos, humanístico e relacional com ênfase na interdisciplinaridade.',
     '["DCS8146"]'::jsonb, '["DCM1901"]'::jsonb, 5598, TRUE),
    -- Fase 11 — Internato
    (v_id, '20251', '656', 'DCM1903', 'Internato Médico III', 'Obrigatória', 'Ob',
     828, 36, 11, 'Medicina de Família e Comunidade III, Clínica Médica II e Clínica Cirúrgica II: ementa: Bases conceituais da ESF. A Unidade Básica de Saúde, o território e a população adscrita. Assistência à população adscrita na perspectiva individual, familiar e comunitária. Estudo global das patologias clínicas mais comuns. Relação médico-paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica com ênfase na interdisciplinaridade. Propedêutica e terapêutica das doenças prevalentes. Treinamento da prática médica sob supervisão. Promoção e proteção à saúde incluindo aspecto biopsicossocial e ambiental. Prevenção de riscos e agravos. Diagnóstico e tratamento das patologias de demanda em crianças, adultos, idosos e mulher em núcleo urbano diferente da área original de atuação. Saúde da Família. Exame ginecológico. Doenças mais prevalentes do trato genital feminino. Instrumentação dos principais procedimentos cirúrgicos em Ginecologia. Propiciar o atendimento na atenção integral da saúde da criança e do adolescente em suas diferentes fases do desenvolvimento. Desenvolvimento de conhecimentos, habilidades e atitudes para o atendimento na atenção primária em saúde. Trabalho em equipe interprofissional. NASF. Identificação de urgências e emergências, procedimentos de reanimação, indicação de UTI. Estudo para a formação de médicos generalista com conhecimento científico na área de emergências e urgências na atenção à saúde do Adulto, do Idoso, da Mulher e da Criança. Transtornos Psiquiátricos mais comuns – Prevenção, Diagnóstico e Tratamento. Classificações. Síndromes. Higiene mental. Psicopatologia forense. Psico- farmacoterapia. Relação médico-paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica. Possibilidades de prevenção do adoecer psíquico em suas três dimensões. Abordagem do paciente psiquiátrico e seus familiares. Estudo das patologias mais comuns nas especialidades clínicas. Diagnóstico, tratamento. Medidas de prevenção. Relação médico-paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica. Treinamento da prática médica sob supervisão.Estudo para a formação de médicos com conhecimento científico na área de cirurgia, compreendendo os diagnósticos das principais patologias cirúrgicas, suas complicações e indicações cirúrgicas eletivas e emergenciais. Ambiente cirúrgico. Avaliação cirúrgica pré-operatória e pós-operatória. Anestesia.',
     '["DCS8147"]'::jsonb, '[]'::jsonb, 7488, TRUE),
    -- Fase 12 — Internato
    (v_id, '20251', '656', 'DCM1904', 'Internato Médico IV', 'Obrigatória', 'Ob',
     828, 36, 12, 'Medicina de Família e Comunidade IV, Pediatria II e Ginecologia e Obstetrícia II Bases conceituais da ESF. A Unidade Básica de Saúde, o território e a população adscrita. Assistência à população adscrita na perspectiva individual, familiar e comunitária. Estudo global das patologias clínicas mais comuns. Relação médico-paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica com ênfase na interdisciplinaridade. Propedêutica e terapêutica das doenças prevalentes. Treinamento da prática médica sob supervisão. Promoção e proteção à saúde incluindo aspecto biopsicossocial e ambiental. Prevenção de riscos e agravos. Diagnóstico e tratamento das patologias de demanda em crianças, adultos, idosos e mulher em núcleo urbano diferente da área original de atuação. Saúde da Família. Exame ginecológico. Doenças mais prevalentes do trato genital feminino. Instrumentação dos principais procedimentos cirúrgicos em Ginecologia. Propiciar o atendimento na atenção integral da saúde da criança e do adolescente em suas diferentes fases do desenvolvimento. Desenvolvimento de conhecimentos, habilidades e atitudes para o atendimento na atenção primária em saúde. Trabalho em equipe interprofissional. NASF. Identificação de urgências e emergências, procedimentos de reanimação, indicação de UTI. Transtornos Psiquiátricos mais comuns – Prevenção, Diagnóstico e Tratamento. Classificações. Síndromes. Higiene mental. Psicopatologia forense. Psico-farmacoterapia. Relação médico-paciente. Aspectos éticos, morais, sociais e fisiopatológicos na prática médica. Possibilidades de prevenção do adoecer psíquico em suas três dimensões. Abordagem do paciente psiquiátrico e seus familiares.O estágio propicia ao aluno trabalhar na atenção integral da saúde da criança e do adolescente em suas diferentes fases do desenvolvimento. Promoção e proteção à saúde incluindo aspectos biopsicossocial e ambiental. Prevenção de riscos e agravos. Propedêutica e terapêutica das doenças prevalentes. Desenvolvimento de conhecimentos, habilidades e atitudes para o atendimento. Estimular o desenvolvimento pessoal de princípios éticos, humanístico e relacional com ênfase na interdisciplinaridade.',
     '["DCS8148"]'::jsonb, '["DCM1903"]'::jsonb, NULL, TRUE),
    -- Optativas
    (v_id, '20251', '656', 'DCM1001', 'Programa de Intercâmbio I', 'Optativa', 'Op',
     NULL, NULL, NULL, 'Programa de Intercâmbio I',
     '["DCS7001"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1002', 'Programa de Intercâmbio II', 'Optativa', 'Op',
     NULL, NULL, NULL, 'Programa de Intercâmbio II',
     '["DCS7002"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1003', 'Raciocínio Clínico', 'Optativa', 'Op',
     18, 1, NULL, 'Bases para o Raciocínio Clínico',
     '["DCS7980"]'::jsonb, '["DCM1401"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1004', 'Emergências Pediátricas', 'Optativa', 'Op',
     36, 2, NULL, 'Principais emergências pediátricas atendidas em Unidades de Pronto Atendimento e Emergências',
     '["DCS7981"]'::jsonb, '["DCM1301"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1008', 'Medicina e Educação para as Relações Étnico-Raciais', 'Optativa', 'Op',
     72, 4, NULL, 'Educação para as relações étnico raciais. Raça, racismo e saúde mental. Racismo institucional. Racismo Estrutural. Racionalidades médicas. Medicinas africanas, afro brasileiras e indígenas.',
     '[]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1009', 'Anatomia Topográfica', 'Optativa', 'Op',
     36, 2, NULL, 'Fundamentos da Anatomia Topográfica. Dissecação Regional do corpo humano. Correlação Anatomoclínica. Técnicas de dissecação e utilização de instrumentos cirúrgicos.',
     '[]'::jsonb, '["DCM1101", "DCM1201", "DCM1301"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DCM1010', 'Raciocínio Clínico', 'Optativa', 'Op',
     36, 2, NULL, 'Bases para o Raciocínio Clínico.',
     '[]'::jsonb, '["DCM1401"]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DFT1105', 'Saúde Coletiva', 'Optativa', 'Op',
     54, 3, NULL, 'Processo Saúde-doença. A Saúde Pública no Brasil: histórico, políticas públicas, implicações e intersetorialidade. Organização dos Serviços de Saúde no Brasil. Sistema Único de Saúde (SUS): princípios, diretrizes e desenvolvimento. Níveis de Atenção em Saúde. Atenção Primária em Saúde: promoção, proteção e recuperação da saúde.',
     '["DCS7405"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DFT1201', 'Saúde Coletiva II', 'Optativa', 'Op',
     36, 2, NULL, 'Bases conceituais, história e usos da epidemiologia. Epidemiologia Descritiva. Distribuição das doenças relativa à pessoa, lugar e tempo. Medidas de ocorrência de doenças. Medidas de morbidade e mortalidade. Indicadores de Saúde e Sistemas de Informação em Saúde. Vigilância em Saúde. Delineamento da pesquisa epidemiológica.',
     '["DCS7429"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DFT1305', 'Psicologia', 'Optativa', 'Op',
     36, 2, NULL, 'Psicologia da saúde e diversidade; Saúde mental coletiva; Clínica ampliada; Ferramentas e gestão do cuidado; Abordagem e trabalho interdisciplinar e multiprofissional. Relação terapeuta-paciente.',
     '["DCS7443", "DCS7490"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'DFT1405', 'Metodologia de Pesquisa', 'Optativa', 'Op',
     54, 3, NULL, 'Características do conhecimento científico. Tipos de conhecimento. Método científico. Teoria. Conceito e Constructo. Pergunta científica. Definição do problema. Hipóteses. Variáveis. Tipos de delineamento de pesquisa (tipos de estudo). Validade e Reprodutibilidade. Busca em bancos de dados. Elaboração do projeto de pesquisa. Plataforma Brasil. Normas da ABNT.',
     '["DCS7437"]'::jsonb, '[]'::jsonb, NULL, TRUE),
    (v_id, '20251', '656', 'LSB7244', 'Língua Brasileira de Sinais - Libras I', 'Optativa', 'Op',
     72, 4, NULL, 'Prática de conversação em Libras habilitando o aluno a se comunicar nível básico. Mitos e Crenças relacionadas à Língua Brasileira de Sinais (Libras) e aos Surdos. Noções sobre os estudos linguísticos das línguas de sinais em diferentes níveis da descrição linguística. Conceitos básicos da Língua Brasileira de Sinais como iconicidade e arbitrariedade e aspectos culturais e históricos específicos da comunidade surda brasileira. Educação de surdos, papéis dos professores e de intérpretes de libras-português em uma perspectiva inclusiva. Atividades de prática como componente curricular aplicadas à comunicação em Libras.',
     '["LSB7904"]'::jsonb, '[]'::jsonb, NULL, TRUE);

  RAISE NOTICE 'Currículo 656/20251 carregado. Disciplinas inseridas: %',
    (SELECT COUNT(*) FROM public.curriculo_disciplinas WHERE curriculo_id = v_id);
END $$;