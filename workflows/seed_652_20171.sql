-- ===========================================================================
-- SEED — Currículo TIC - Tecnologias da Informação e Comunicação [Araranguá] 20171
-- Execute no SQL Editor do Supabase APÓS rodar curriculo_schema_supabase.sql
-- Disciplinas: 59 (35 obrigatórias, 24 optativas)
-- ===========================================================================

-- 1. Cria / atualiza o registro do curso
INSERT INTO public.curriculos (
  codigo, curriculo_codigo, nome, campus, habilitacao, titulacao, diplomado_em,
  objetivo, coordenador, telefone,
  periodo_min_semestres, periodo_max_semestres,
  carga_horaria_ufsc_ha, carga_horaria_cne_h, carga_horaria_estagio_ha,
  aulas_semanais_min, aulas_semanais_max, ativo
) VALUES (
  '652', '20171',
  'Tecnologias da Informação e Comunicação', 'Araranguá',
  'Tecnologias da Informação e Comunicação',
  'Bacharel em Tecnologias da Informação e Comunicação',
  'Tecnologias da Informação e Comunicação',
  'O Curso de Tecnologia da Informação e Comunicação da UFSC tem por objetivo promover a formação de recursos humanos com competências para utilizar e modelar soluções com TIC nos ambientes econômicos, social, educacional e cultural.',
  'Fernando Jose Spanhol', '37217163',
  6, 11,
  2916, 2880, 180,
  12, 28, TRUE
)
ON CONFLICT (codigo, curriculo_codigo) DO UPDATE SET
  nome                    = EXCLUDED.nome,
  campus                  = EXCLUDED.campus,
  habilitacao             = EXCLUDED.habilitacao,
  titulacao               = EXCLUDED.titulacao,
  diplomado_em            = EXCLUDED.diplomado_em,
  objetivo                = EXCLUDED.objetivo,
  coordenador             = EXCLUDED.coordenador,
  telefone                = EXCLUDED.telefone,
  periodo_min_semestres   = EXCLUDED.periodo_min_semestres,
  periodo_max_semestres   = EXCLUDED.periodo_max_semestres,
  carga_horaria_ufsc_ha   = EXCLUDED.carga_horaria_ufsc_ha,
  carga_horaria_cne_h     = EXCLUDED.carga_horaria_cne_h,
  carga_horaria_estagio_ha= EXCLUDED.carga_horaria_estagio_ha,
  aulas_semanais_min      = EXCLUDED.aulas_semanais_min,
  aulas_semanais_max      = EXCLUDED.aulas_semanais_max,
  updated_at              = NOW();

-- 2. Insere disciplinas (apaga as antigas primeiro)
DO $$
DECLARE v_id INT;
BEGIN
  SELECT id INTO v_id FROM public.curriculos
    WHERE codigo = '652' AND curriculo_codigo = '20171';

  DELETE FROM public.curriculo_disciplinas WHERE curriculo_id = v_id;

  INSERT INTO public.curriculo_disciplinas
    (curriculo_id, curriculo_codigo, curso_codigo, codigo, nome, tipo, tipo_raw,
     carga_horaria_ha, aulas_semanais, fase, ementa, equivalentes, pre_requisitos, pre_ch, ativo)
  VALUES
    -- CIT7122 - Elaboração de Trabalhos Acadêmicos
    (v_id, '20171', '652', 'CIT7122', 'Elaboração de Trabalhos Acadêmicos', 'Obrigatória', 'Ob',
     36, 2, 1,
     'Normas da ABNT para trabalhos acadêmicos: citações e referências bibliográficas. Fontes de pesquisa. Produção de relatório, resumo e resenha. Técnicas de leitura, produção e apresentação de trabalhos científicos.',
     '["ARA7122"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7203 - Informática na Educação I
    (v_id, '20171', '652', 'CIT7203', 'Informática na Educação I', 'Obrigatória', 'Ob',
     72, 4, 1,
     'História da Informática na Educação. Conceitos das teorias de aprendizagem. Uso de tecnologias de Informação e Comunicação aplicadas as teorias de aprendizagem. Exemplos de softwares educacionais. Avaliação de Software Educacional. Redes sociais na educação. Recursos multimídia como recurso didático. Informática na Educação Especial.',
     '["ARA7203"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7212 - Empreendedorismo
    (v_id, '20171', '652', 'CIT7212', 'Empreendedorismo', 'Obrigatória', 'Ob',
     72, 4, 1,
     'Empreendedorismo: fundamentos e conceitos. Perfil do empreendedor. Processo empreendedor. Ambientes da inovação: pré-incubadoras, incubadoras e parques tecnológicos. Geração de ideias e análise de oportunidades. Fundamentos e componentes do Plano de Negócios. Mecanismos e procedimentos para criação de empresas. Planejamento de um empreendimento a partir do Modelo Canvas.',
     '["ARA7212"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7243 - Introdução às Tecnologias da Informação e Comunica
    (v_id, '20171', '652', 'CIT7243', 'Introdução às Tecnologias da Informação e Comunicação', 'Obrigatória', 'Ob',
     72, 4, 1,
     'Áreas de aplicação das TIC. Tipos de computadores e seus dispositivos. Tipos de software tanto proprietário quanto software livre. Introdução às tecnologias web, tais como intranet, extranet e Internet, como meios para a comunicação e transferência de dados mediante o uso serviços Web e/ou utilizando tecnologias móveis. Breve análise do impacto dos computadores na sociedade, abordando problemas de segurança e legais que surgem através do uso da informação assim como aspectos de ética. Breve introdução sobre comércio eletrônico, suas ameaças e dispositivos de segurança, aspectos de marketing e de planejamento de recursos empresariais.',
     '["ARA7120", "ARA7243", "ARA7530", "DEC7530"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7580 - Algoritmos e Programação
    (v_id, '20171', '652', 'CIT7580', 'Algoritmos e Programação', 'Obrigatória', 'Ob',
     108, 6, 1,
     'Conceito e estrutura de algoritmo. Pseudo-código e fluxograma. Paradigma de programação estruturado x orientado a objetos. Linguagem Compilada x Interpretada. Noções de lógica de programação. Dados, expressões e algoritmos sequenciais. Comandos de entrada e saída, estruturas de controle de fluxo, operadores lógicos e aritméticos, estruturas de dados homogêneas e heterogêneas. Tipos definidos pelo usuário. Modularização. Introdução à uma Linguagem de Programação de alto nível. Atividades em laboratório com a linguagem selecionada.',
     '["CIT7140", "CIT7141", "ARA7140", "ARA7141", "ARA7580", "ARA7143", "ARA7531", "DEC7143", "DEC7531"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7121 - Fundamentos Matemáticos para Computação
    (v_id, '20171', '652', 'DEC7121', 'Fundamentos Matemáticos para Computação', 'Obrigatória', 'Ob',
     72, 4, 1,
     'Lógica matemática. Indução finita. Conjuntos. Relações e funções. Contagem. Álgebra booleana. Recursão. Fundamentos de grafos.',
     '["ARA7121"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7139 - Programação em Computadores
    (v_id, '20171', '652', 'CIT7139', 'Programação em Computadores', 'Obrigatória', 'Ob',
     72, 4, 2,
     'Conceitos de classes, atributos, métodos e objetos. Encapsulamento. Herança. Polimorfismo. Mensagens. Tratamento de exceções. Reusabilidade. Criação e utilização de bibliotecas de classes. Persistência de Objetos. Estudo de biblioteca gráfica para o desenvolvimento de interfaces com o usuário. Desenvolvimento de aplicações utilizando uma linguagem orientada a objetos.',
     '["ARA7127", "ARA7532", "DEC7532"]'::jsonb,
     '["ARA7580", "CIT7580", "ARA7140", "ARA7141", "CIT7141", "ARA7143", "ARA7531", "DEC7143", "DEC7531"]'::jsonb, NULL, TRUE),
    -- CIT7244 - Estruturas de Computadores
    (v_id, '20171', '652', 'CIT7244', 'Estruturas de Computadores', 'Obrigatória', 'Ob',
     72, 4, 2,
     'Introdução aos computadores. Perspectiva Histórica. Lei de Moore e tendências.Representação da informação: Representação de inteiros. Representação posicional dos números. Sistema de numeração em base dois. Operações aritméticas. Códigos intermediários. Representações octal e hexadecimal. Conversões entre códigos. Representação de reais. Notação exponencial. Normalização IEEE 754. Representação de caracteres. Código ASCII. Código UNICODE. Rendimento, Custo e Potência computacional. Benchmarks. Estrutura funcional de um computador. O processador. Organização básica do processador. Parâmetros mais importantes do processador. Organização do subsistema de memória. Conceito de hierarquia de memória. O que é uma memória cache? A memória principal e seus parâmetros fundamentais. Memória secundária. Interconexão e dispositivos de E/S de um computador. Hierarquia de barramentos. Técnicas de Entrada/Saída: Entrada/Saída programada, Entrada/Saída por interrupções e Entrada/Saída por DMA.',
     '["ARA7123", "ARA7244", "DEC7123"]'::jsonb,
     '["ARA7243", "CIT7243", "ARA7120", "ARA7530", "DEC7530"]'::jsonb, NULL, TRUE),
    -- CIT7581 - Gestão Estratégica Orientada ao Mercado
    (v_id, '20171', '652', 'CIT7581', 'Gestão Estratégica Orientada ao Mercado', 'Obrigatória', 'Ob',
     72, 4, 2,
     'Fundamentos e Critérios da Excelência da Gestão pela Qualidade. O Processo de gestão estratégica. Planejamento estratégico orientado ao Mercado. Controle estratégico. Estrutura organizacional e Gestão de processos. Estilo de gestão. Modelos de gestão e de organização de negócios digitais.',
     '["ARA7204", "ARA7208", "ARA7581"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7595 - Educação a Distância
    (v_id, '20171', '652', 'CIT7595', 'Educação a Distância', 'Obrigatória', 'Ob',
     72, 4, 2,
     'Conceituação de Educação a Distância (EaD) e Educação Hibrida. Histórico nacional e Internacional. Características, regulamentações, políticas de EaD. Modelos de cursos e projetos. Mediação pedagógica na modalidade. Papeis do Professor na EaD. Atuação da Tutoria em EaD. A Importância da elaboração do material didático para EAD. Design Educacional Mídia e Conhecimento. Educação é Cultura Digital.',
     '["ARA7207", "ARA7595", "CIT7207"]'::jsonb,
     '["ARA7203", "CIT7203"]'::jsonb, NULL, TRUE),
    -- CIT7596 - Sistemas Multimídias
    (v_id, '20171', '652', 'CIT7596', 'Sistemas Multimídias', 'Obrigatória', 'Ob',
     72, 4, 2,
     'Tecnologias multimídia e Aplicações multimídia. Plataformas multimídia. Representação Digital da Informação. Representação de dados multimídia: imagem, gráficos vetoriais, texto, áudio, animação por computador e vídeo. Conceitos de compressão de imagem, áudio e vídeo. Estudo de Aplicações Web multimídia. Projeto e Desenvolvimento de Aplicações Multimídia.',
     '["ARA7206", "ARA7596"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7126 - Redes de Computadores I
    (v_id, '20171', '652', 'DEC7126', 'Redes de Computadores I', 'Obrigatória', 'Ob',
     72, 4, 2,
     'Redes de computadores e a Internet. Camada de aplicação. Camada de transporte. Camada de rede. A camada de enlace e redes locais.',
     '["ARA7126", "ARA7557", "DEC7557"]'::jsonb,
     '["ARA7121", "DEC7121"]'::jsonb, NULL, TRUE),
    -- CIT7582 - Gestão de Marketing
    (v_id, '20171', '652', 'CIT7582', 'Gestão de Marketing', 'Obrigatória', 'Ob',
     72, 4, 3,
     'Conceitos e abordagens evolutivas do Marketing. O ambiente de Marketing. O mercado e sua visão de segmentação e posicionamento. Marketing voltado para o valor. Comportamento do consumidor, influência na compra e o processo de decisão de compra. Mix de marketing: produto, preço, praça e promoção. Marketing aplicado aos negócios digitais.',
     '["ARA7205", "ARA7208"]'::jsonb,
     '["ARA7204", "ARA7208", "ARA7581", "CIT7581"]'::jsonb, NULL, TRUE),
    -- CIT7583 - Gestão do Capital Intelectual
    (v_id, '20171', '652', 'CIT7583', 'Gestão do Capital Intelectual', 'Obrigatória', 'Ob',
     72, 4, 3,
     'Gestão de pessoas para a inovação e competitividade. Os processos de gestão de pessoas. A gestão de Pessoas na Era Digital. Modelos de Negócios Digitais para integração e relacionamento com stakeholders. Gestão do capital intelectual. Gestão dos profissionais do conhecimento. Gestão da sustentabilidade e inovação.',
     '["ARA7201", "ARA7583"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7584 - Estrutura de Dados e Algoritmos
    (v_id, '20171', '652', 'CIT7584', 'Estrutura de Dados e Algoritmos', 'Obrigatória', 'Ob',
     72, 4, 3,
     'Listas lineares e suas generalizações: listas ordenadas, listas encadeadas, pilhas e filas. Aplicações de listas. Algoritmos de ordenação de dados: inserção, remoção e consulta. Tabelas de espalhamento, árvores e fundamentos de grafos. Métodos de pesquisa. Técnicas de implementação iterativa e recursiva de estruturas de dados.',
     '["ARA7125", "DEC7125"]'::jsonb,
     '["ARA7127", "ARA7139", "ARA7141", "ARA7532", "CIT7139", "CIT7141", "DEC7530"]'::jsonb, NULL, TRUE),
    -- CIT7597 - Ambientes Virtuais de Ensino e Aprendizagem
    (v_id, '20171', '652', 'CIT7597', 'Ambientes Virtuais de Ensino e Aprendizagem', 'Obrigatória', 'Ob',
     72, 4, 3,
     'Introdução aos Ambientes Virtuais de Ensino e Aprendizagem (AVEA). Processo de ensino e aprendizagem em AVEA em diferentes contextos. Tecnologias de AVEAs. Funcionalidades dos recursos de um AVEA. Design Educacional para AVEAs. Tendências de AVEA para educação corporativa. Estratégias pedagógicas e de avaliação por meio de AVEA. Modelagem de um curso no AVEA.',
     '["ARA7211", "ARA7597", "CIT7211"]'::jsonb,
     '["ARA7207", "ARA7595", "CIT7207", "CIT7595"]'::jsonb, NULL, TRUE),
    -- DEC7124 - Engenharia de Software I
    (v_id, '20171', '652', 'DEC7124', 'Engenharia de Software I', 'Obrigatória', 'Ob',
     72, 4, 3,
     'Análise de requisitos: requisitos funcionais e requisitos não-funcionais; técnicas para levantamento e representação de requisitos, incluindo casos de uso. Modelagem orientada a objetos. Projeto orientado a objetos: técnicas para projeto; padrões de projeto, componentes e frameworks; projeto de arquitetura. Linguagem de especificação orientada a objetos. Métodos de análise e projeto orientados a objetos.',
     '["ARA7124", "ARA7138", "DEC7138"]'::jsonb,
     '["ARA7127", "ARA7139", "ARA7532", "CIT7139", "DEC7532"]'::jsonb, NULL, TRUE),
    -- DEC7128 - Redes de Computadores II
    (v_id, '20171', '652', 'DEC7128', 'Redes de Computadores II', 'Obrigatória', 'Ob',
     72, 4, 3,
     'Introdução. Redes sem fio e redes móveis. Roteamento. Administração de Redes de Computadores. Segurança. Aplicações.',
     '["ARA7128", "DEC7563"]'::jsonb,
     '["ARA7126", "DEC7126", "ARA7557", "DEC7557"]'::jsonb, NULL, TRUE),
    -- CIT7585 - Análise da Viabilidade Econômica de Novos Empreend
    (v_id, '20171', '652', 'CIT7585', 'Análise da Viabilidade Econômica de Novos Empreendimentos', 'Obrigatória', 'Ob',
     72, 4, 4,
     'A decisão de Investir. Fundamentos de matemática financeira Juros; Taxa de Juros; Fluxo de Caixa; Série Uniforme; Valor Futuro; Valor Presente. Indicadores financeiros para análise de projetos de investimentos: Taxa de Mínima Atratividade; Método do Valor Presente Líquido; Índice Benefício/Custo; Retorno Adicional sobre o Investimento; Taxa Interna de Retorno e Período de recuperação do investimento. Comparação de alternativas de investimento. Estudo de viabilidade econômica.',
     '["ARA7202", "ARA7585"]'::jsonb,
     '["ARA7212", "CIT7212"]'::jsonb, NULL, TRUE),
    -- CIT7586 - Gestão de Projetos I
    (v_id, '20171', '652', 'CIT7586', 'Gestão de Projetos I', 'Obrigatória', 'Ob',
     72, 4, 4,
     'Conceitos básicos de projetos. Fases e gerenciamento de projetos. Aplicação de metodologias. Escopo, objetivos, justificativas, produtos e entregas do projeto. Qualidade, estudo de viabilidade, riscos e custos de projetos. Produção de propostas. Estratégias e ferramentas de apoio a decisão.',
     '["ARA7210", "ARA7566", "ARA7586", "CIT7210", "DEC7566"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7587 - Visualização de Dados
    (v_id, '20171', '652', 'CIT7587', 'Visualização de Dados', 'Obrigatória', 'Ob',
     72, 4, 4,
     'Introdução a visualização de dados. Fundamentos em visualização da informação. Processo de Visualização. Representações visuais de dados multivariados. Representações visuais de hierarquias e árvores. Representações visuais de grafos e redes. Representações visuais de textos e documentos. Prática didática com desenvolvimento de sistemas e ferramentas de visualização.',
     '["ARA7209", "ARA7587", "CIT7209"]'::jsonb,
     '["ARA7206", "CIT7584", "ARA7125", "CIT7206", "DEC7125", "ARA7584", "ARA7596", "CIT7596"]'::jsonb, NULL, TRUE),
    -- DEC7130 - Engenharia de Software II
    (v_id, '20171', '652', 'DEC7130', 'Engenharia de Software II', 'Obrigatória', 'Ob',
     72, 4, 4,
     'Evolução da prática de desenvolvimento de software; Critérios de qualidade de artefatos de software; 94 modelos de ciclo de vida; metodologias de desenvolvimento de software; manutenção de software; engenharia reversa; modelagem formal de sistemas; abordagens voltadas ao reuso de software; teste de software; gerenciamento do processo de produção de software e técnicas de apoio ao gerenciamento do processo de produção de software; apoio automatizado ao desenvolvimento de software.',
     '["ARA7130"]'::jsonb,
     '["ARA7124", "DEC7124", "ARA7138", "DEC7138"]'::jsonb, NULL, TRUE),
    -- DEC7131 - Sistemas Operacionais
    (v_id, '20171', '652', 'DEC7131', 'Sistemas Operacionais', 'Obrigatória', 'Ob',
     72, 4, 4,
     'Histórico e evolução dos sistemas operacionais. Arquitetura de sistemas operacionais. Gerenciamento de processos. Gerenciamento de memória. Gerenciamento de dispositivos de entrada e saída. Sistemas de arquivos. Segurança em sistemas operacionais. Estudos de caso.',
     '["ARA7131", "ARA7556", "DEC7556"]'::jsonb,
     '["CIT7244", "CIT7584", "ARA7244", "ARA7584", "ARA7125", "DEC7125"]'::jsonb, NULL, TRUE),
    -- DEC7588 - Banco de Dados
    (v_id, '20171', '652', 'DEC7588', 'Banco de Dados', 'Obrigatória', 'Ob',
     72, 4, 4,
     'Introdução aos sistemas de gerência de bancos de dados. Projeto de banco de dados: conceitual, lógico e físico. Projeto conceitual de dados: entidades, relacionamentos, atributos, generalização e especialização. Projeto lógico para o modelo de dados relacional. Dependências funcionais e normalização. Linguagens de definição e de manipulação de dados. Restrições de integridade e visões. Desenvolvimento de aplicação de banco de dados.',
     '["ARA7129", "ARA7588", "DEC7129"]'::jsonb,
     '["ARA7584", "CIT7584", "ARA7125", "DEC7125"]'::jsonb, NULL, TRUE),
    -- CIT7213 - Interface Humano-Computador
    (v_id, '20171', '652', 'CIT7213', 'Interface Humano-Computador', 'Obrigatória', 'Ob',
     72, 4, 5,
     'Princípios de Ergonomia Interfaces humano-computador (IHC). Recomendações ergonômicas para IHC. Padrões de projetos em IHC. Ciclo de engenharia de usabilidade. Técnicas de análise contextual, concepção e avaliação. Experiência do usuário. Acessibilidade na Web. Prática didática com as ferramentas de usabilidade e acessibilidade na web.',
     '["ARA7213"]'::jsonb,
     '["ARA7124", "DEC7124", "ARA7138", "DEC7138"]'::jsonb, NULL, TRUE),
    -- CIT7222 - Redes Sociais e Virtuais
    (v_id, '20171', '652', 'CIT7222', 'Redes Sociais e Virtuais', 'Obrigatória', 'Ob',
     72, 4, 5,
     'Definição de Redes sociais e suas influências culturais, organizacionais e tecnológicas. Tipologia de redes. Noções de Comunidade de prática. Análise e avaliação de redes sociais virtuais e comunidades de prática. Estudos de caso e ou análise de recursos e ferramentas tecnológicas de análise de redes.',
     '["ARA7222"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7245 - Estágio Obrigatório
    (v_id, '20171', '652', 'CIT7245', 'Estágio Obrigatório', 'Obrigatória', 'Ob',
     180, 10, 5,
     'O estágio obrigatório deverá ser realizado nas áreas afins do Curso de Graduação. As atividades de estágio obrigatório estão regulamentadas pela UFSC em http://portal.estagios.ufsc.br e na página do curso em http://tic.ufsc.br você encontra o regulamento de estágios do curso, bem como, outras informações necessárias.',
     '["ARA7245"]'::jsonb,
     '[]'::jsonb, 1224, TRUE),
    -- CIT7246 - Projeto Integrador em Tecnologias de Informação e 
    (v_id, '20171', '652', 'CIT7246', 'Projeto Integrador em Tecnologias de Informação e Comunicação I', 'Obrigatória', 'Ob',
     36, 2, 5,
     'Projetos em Tecnologias de Informação e Comunicação. Metodologia para elaboração de proposta de projeto. Orientação para a fase inicial do projeto. Método e pesquisa científica. Elaboração de proposta formal de projeto. Ética na pesquisa científica. Normas da ABNT.',
     '["ARA7246"]'::jsonb,
     '["ARA7586", "CIT7586", "ARA7210", "CIT7210", "ARA7566", "DEC7566"]'::jsonb, NULL, TRUE),
    -- CIT7589 - Gestão de Projetos II
    (v_id, '20171', '652', 'CIT7589', 'Gestão de Projetos II', 'Obrigatória', 'Ob',
     36, 2, 5,
     'Gerenciamento de Projetos. Ciclo de vida de projetos. Ferramentas para Gerenciamento de Projetos. Redes de Projetos. Associações de Gerenciamento de Projetos. Áreas de Gerenciamento de Projetos: Integração. Escopo. Tempo. Custos. Qualidade. Recursos Humanos. Comunicações. Riscos. Aquisições. Gerenciamento das Partes interessadas. Escritório de projetos.',
     '[]'::jsonb,
     '["ARA7586", "CIT7586", "ARA7210", "CIT7210", "ARA7566", "DEC7566"]'::jsonb, NULL, TRUE),
    -- CIT7598 - Desenvolvimento de Sistemas Web
    (v_id, '20171', '652', 'CIT7598', 'Desenvolvimento de Sistemas Web', 'Obrigatória', 'Ob',
     72, 4, 5,
     'Características da arquitetura de aplicações na Web. Paradigma de desenvolvimento de aplicações para a Web. Plataformas para desenvolvimento de aplicações para a web. Banco de dados para Web. Estudo de casos.',
     '["ARA7216", "ARA7598", "CIT7216"]'::jsonb,
     '["ARA7588", "DEC7588", "ARA7129", "DEC7129"]'::jsonb, NULL, TRUE),
    -- DEC7133 - Inteligência Artificial
    (v_id, '20171', '652', 'DEC7133', 'Inteligência Artificial', 'Obrigatória', 'Ob',
     72, 4, 5,
     'Introdução e histórico. Teoria de problemas e sua resolução. Paradigmas da IA. Modelagem de Agentes Inteligentes. Métodos de busca. Representação e aquisição de Conhecimento. Métodos de raciocínio. Tratamento de incertezas. Sistemas especialistas. Fundamentos de: lógica nebulosa, redes neurais artificiais e algoritmos genéticos.',
     '["ARA7133", "ARA7541", "ARA7542", "DEC7542", "DEC7541"]'::jsonb,
     '["DEC7121", "CIT7584", "ARA7121", "ARA7584", "ARA7125", "DEC7125"]'::jsonb, NULL, TRUE),
    -- CIT7226 - Plano de Negócios
    (v_id, '20171', '652', 'CIT7226', 'Plano de Negócios', 'Obrigatória', 'Ob',
     72, 4, 6,
     'Conceito de Plano de Negócios. Benefícios. Aplicações. Estrutura. Sumário executivo. Descrição da empresa e características do empreendimento. Funções fundamentais do negócio. Planejamento estratégico. Análise do mercado e fatores de competitividade. Produtos e serviços. Estratégicas competitivas. Marketing. Gestão e estrutura organizacional. Plano operacional. Plano financeiro de custeio e de investimentos. Fontes de financiamento.',
     '["ARA7226"]'::jsonb,
     '["ARA7204", "CIT7204", "ARA7581", "CIT7581"]'::jsonb, NULL, TRUE),
    -- CIT7236 - Gestão de Tecnologia
    (v_id, '20171', '652', 'CIT7236', 'Gestão de Tecnologia', 'Obrigatória', 'Ob',
     72, 4, 6,
     'Planejamento estratégico do desenvolvimento tecnológico. Gestão das Tecnologias e do Capital Intelectual nas Organizações. Análises e oportunidades no Desenvolvimento Tecnológico. Organização para a tecnologia. Empreendedorismo x Gestão de Negócios. Projetos de desenvolvimento de produtos e processos de base tecnológica. Ferramentas de Gestão da Tecnologia. Engenharia simultânea. Processos, cenários e atores na Transferência de Tecnologia.',
     '["ARA7236"]'::jsonb,
     '["ARA7204", "CIT7204", "ARA7581", "CIT7581"]'::jsonb, NULL, TRUE),
    -- CIT7247 - Projeto Integrador em Tecnologias de Informação e 
    (v_id, '20171', '652', 'CIT7247', 'Projeto Integrador em Tecnologias de Informação e Comunicação II', 'Obrigatória', 'Ob',
     72, 4, 6,
     'O regulamento de TCC. A elaboração de trabalhos de conclusão de cursos para a área das TICs. Pesquisa em bases de dados. Orientação para a implementação do projeto em Tecnologias de Informação e Comunicação. Seminários e Relatórios sobre o andamento do trabalho. Técnicas de apresentação e defesa pública. Normas da ABNT.',
     '["ARA7247"]'::jsonb,
     '["ARA7246", "CIT7246"]'::jsonb, 1692, TRUE),
    -- CIT7590 - Ciências, Tecnologia e Sociedade
    (v_id, '20171', '652', 'CIT7590', 'Ciências, Tecnologia e Sociedade', 'Obrigatória', 'Ob',
     72, 4, 6,
     'Estudo das relações entre ciência, tecnologia e sociedade ao longo da história, com ênfase na atualidade; filosofia da ciência; análise de valores e ideologias envolvendo a produção e divulgação da ciência e da tecnologia; influências das diferenças culturais, ou diferenças etnológicas, nas concepções de ciência e tecnologia e de suas relações com as sociedades; a participação da sociedade na definição de políticas relativas às questões científicas, tecnológicas, econômicas e ecológicas. O impacto da informática na sociedade. Clima e Projetos de Mecanismos de Desenvolvimento Limpo.',
     '["ARA7590"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7132 - Computação Distribuída
    (v_id, '20171', '652', 'CIT7132', 'Computação Distribuída', 'Optativa', 'Op',
     72, 4, NULL,
     'Características da arquitetura de aplicações na Web. Paradigma de desenvolvimento de aplicações para a Web. Plataformas para desenvolvimento de aplicações para a web. Banco de dados para Web. Estudo de casos.',
     '["ARA7132", "ARA7558", "DEC7558"]'::jsonb,
     '["ARA7131", "ARA7557", "DEC7131", "DEC7557", "ARA7126", "ARA7556", "DEC7126", "DEC7556"]'::jsonb, NULL, TRUE),
    -- CIT7219 - Tópicos Especiais em Tecnologias Digitais
    (v_id, '20171', '652', 'CIT7219', 'Tópicos Especiais em Tecnologias Digitais', 'Optativa', 'Op',
     72, 4, NULL,
     'Disciplina da matriz curricular aberta à tópicos de estudo na área de tecnologias digitais que promova a integração das Tecnologias da Informação e Comunicação.',
     '["ARA7219"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7221 - Informática na Educação II
    (v_id, '20171', '652', 'CIT7221', 'Informática na Educação II', 'Optativa', 'Op',
     72, 4, NULL,
     'Análise e inserção da informática na educação no ensino fundamental e médio. Análise de Software Educacional para conteúdos curriculares do ensino fundamental, médio e profissionalizante. Tecnologia Inclusiva. Desenvolvimento de recursos didáticos para auxiliar aos professores e alunos da rede de ensino na aplicação de software educacional que apoie o processo ensino-aprendizagem em uma área de conhecimento.',
     '["ARA7221"]'::jsonb,
     '["ARA7203", "CIT7203"]'::jsonb, NULL, TRUE),
    -- CIT7223 - Tópicos Especiais em Educação e Cultura Digital I
    (v_id, '20171', '652', 'CIT7223', 'Tópicos Especiais em Educação e Cultura Digital I', 'Optativa', 'Op',
     72, 4, NULL,
     'Disciplina da matriz curricular aberta à tópicos de estudo na área de educação e cultura digital que promova a integração das Tecnologias da Informação e Comunicação.',
     '["ARA7223"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7224 - Gestão do Conhecimento
    (v_id, '20171', '652', 'CIT7224', 'Gestão do Conhecimento', 'Optativa', 'Op',
     72, 4, NULL,
     'Evolução histórica da Gestão do Conhecimento. Modelos de Gestão do Conhecimento. Organizações Intensivas em Conhecimento. Princípios e Processos da Gestão do Conhecimento. Cultura organizacional para a gestão do conhecimento. Estratégias de Gestão do Conhecimento. Auditoria de conhecimento. Memória organizacional. Métodos, Técnicas e tecnologias de apoio a gestão do conhecimento nas organizações.',
     '["ARA7224"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7232 - Tecnologias de Informação e Comunicação e suas Evo
    (v_id, '20171', '652', 'CIT7232', 'Tecnologias de Informação e Comunicação e suas Evoluções', 'Optativa', 'Op',
     72, 4, NULL,
     'Introdução as Tecnologias da Informação e Comunicação (TIC´s). Historia das Telecomunicações. Componentes básicos dos sistemas de Telecomunicações. Sistemas Telefônicos. Sistemas de Comunicação via Rádio. Sistemas de Comunicação via satélites. Sistema de comunicação via meios ópticos. Sistemas de comunicação móveis. Histórico das Comunicações Móveis. Ambiente Móvel Celular. Telefonia Móvel Digital. Tipos de Sistema Rádio Móvel: AMPS, IS-54, GSM, IS-95 e DECT (1; 2; 2,5; 3; 4G - LTE)). Redes de Comunicação de Dados de Alta Velocidade. Tecnologia de Interconexão de Redes. Redes integradas e serviços de telecomunicações. Evolução dos sistemas de telecomunicações. Princípios e tendências.',
     '["ARA7232"]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7567 - Inovação e Propriedade Intelectual
    (v_id, '20171', '652', 'CIT7567', 'Inovação e Propriedade Intelectual', 'Optativa', 'Op',
     72, 4, NULL,
     'e suas Evoluções Conceitos Básicos de Inovação. Os principais modelos de inovação nas instituições. As condições para inovação e os modelos de Gestão para a inovação. Proteção das inovações e Introdução à propriedade intelectual - PI - tipos de proteção. A Inovação e Propriedade Intelectual como garantias de divisas. As funções de Núcleo de Inovação nas Instituições. A Inovação e PI na Tecnologia, Biotecnológica e no meio ambiente. A Lei de Inovação e as legislação e entidades. Perspectivas econômicas da Lei de Inovação. Inovação como fator de competitividade. P&D e Inovação nas Organizações. Inovação como parte do Planejamento Estratégico. Gestão para inovação. Criatividade: fundamentos teóricos. Postura empreendedora. A Propriedade Intelectual - conceitos, deveres e direitos. Formas de proteção do conhecimento. A Propriedade Intelectual na empresa.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7591 - Produção Audiovisual
    (v_id, '20171', '652', 'CIT7591', 'Produção Audiovisual', 'Optativa', 'Op',
     72, 4, NULL,
     'Princípios e técnicas de comunicação audiovisual. Estúdio: hardware e software. Princípios de iluminação e ambientação. linguagem, estética e enquadramento. Pré-produção, produção e pós-produção. Formatos de áudio e vídeo para canais de distribuição de mídia. Roteiro e produção de áudio e vídeo para educação. Streamming de áudio e vídeo. Video On-Demand. Padrões de rádio e TV no Brasil e no mundo.',
     '["ARA7591"]'::jsonb,
     '["ARA7206", "CIT7206", "ARA7596", "CIT7596"]'::jsonb, NULL, TRUE),
    -- CIT7592 - Tecnologias Sociais
    (v_id, '20171', '652', 'CIT7592', 'Tecnologias Sociais', 'Optativa', 'Op',
     72, 4, NULL,
     'Conceito de Tecnologias Sociais. Cooperativas e empreendimentos sociais. Economia Solidária. Economia Verde. Empresas e Negócios Sociais. Desenvolvimento inclusivo e sustentável. Economia e empreendedorismo social. Quarto setor e a inovação social. Incubadoras Sociais e Economia Criativa.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7593 - Tópicos Especiais em Negócios Digitais II
    (v_id, '20171', '652', 'CIT7593', 'Tópicos Especiais em Negócios Digitais II', 'Optativa', 'Op',
     72, 4, NULL,
     'Princípios e conceitos da transformação digital; Cultura Digital nas organizações; Liderança na transformação digital; Estratégias organizacionais baseadas no uso de dados; Transformação Digital na Indústria; Tecnologias habilitadoras da transformação digital; Profissões do futuro impactadas pela transformação digital.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7594 - Relações Interétnicas
    (v_id, '20171', '652', 'CIT7594', 'Relações Interétnicas', 'Optativa', 'Op',
     72, 4, NULL,
     'Multiculturalismo. Temas de História e cultura Afro-Brasileira e indígena. Grupos étnicos. Processos sócio-culturais de construção de identidade étnicas. Etnicidades e questões raciais, acomodações e conflitos. Sociedades pluriétnicas, cultura e política. Tecnologia e Multiculturalismo. Tecnologia e Relações Interétnicas. Redes Sociais e Multiculturalismo.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7600 - Disciplina Extracurricular de Estágio
    (v_id, '20171', '652', 'CIT7600', 'Disciplina Extracurricular de Estágio', 'Optativa', 'Op',
     72, 4, NULL,
     '',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7601 - Disciplina Extracurricular de Monitoria
    (v_id, '20171', '652', 'CIT7601', 'Disciplina Extracurricular de Monitoria', 'Optativa', 'Op',
     72, 4, NULL,
     'Disciplina aprovada pelo NDE do curso, na 5ª reunião ordinária de 2018, para validação de atividades de monitoria devidamente registradas no Sistema Moni e com carga horária mínima de 80 horas semestrais.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7602 - Disciplina Extracurricular de Pesquisa
    (v_id, '20171', '652', 'CIT7602', 'Disciplina Extracurricular de Pesquisa', 'Optativa', 'Op',
     72, 4, NULL,
     'Disciplina aprovada pelo NDE do curso, na 5ª reunião ordinária de 2018, para validação de atividades de extensão devidamente registradas no SIGPEX e com carga horária mínima de 80 horas semestrais.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- CIT7603 - Disciplina Extracurricular de Extensão
    (v_id, '20171', '652', 'CIT7603', 'Disciplina Extracurricular de Extensão', 'Optativa', 'Op',
     72, 4, NULL,
     'Disciplina aprovada pelo NDE do curso, na 5ª reunião ordinária de 2018, para validação de atividades de extensão devidamente registradas no SIGPEX e com carga horária mínima de 80 horas semestrais.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7502 - Lógica Aplicada à Computação
    (v_id, '20171', '652', 'DEC7502', 'Lógica Aplicada à Computação', 'Optativa', 'Op',
     72, 4, NULL,
     'Introdução à Lógica; Lógica Proposicional - símbolos proposicionais, tabelas verdade, operadores lógicos, fórmulas bem formadas, tautologias, contradições, contingência, métodos de prova; Lógica de Predicados - sintaxe e semântica, interpretação das variáveis, funções e predicados, equivalência entre fórmulas, métodos de prova; programação em Lógica - Introdução, cláusulas de Horn, resolvente e unificação, SLD derivação e refutação, linguagem de programação Prolog. Lógicas não Clássicas - lógica modal, de multivalores, temporal e não monotônica.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7510 - Linguagens Formais e Autômatos
    (v_id, '20171', '652', 'DEC7510', 'Linguagens Formais e Autômatos', 'Optativa', 'Op',
     72, 4, NULL,
     'Conceitos Centrais: Símbolos, Alfabeto, Strings e Linguagem. Linguagens Regulares. Expressões Regulares. Automatos Finitos e Expressões Regulares. Propriedades das Linguagens Regulares. Linguagens Livres de Contexto. Automato de Pilha. Introdução a Máquinas de Turing.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7535 - Teoria Geral de Sistemas
    (v_id, '20171', '652', 'DEC7535', 'Teoria Geral de Sistemas', 'Optativa', 'Op',
     72, 4, NULL,
     'A origem e o conceito da Teoria Geral de Sistemas. O conceito de sistema. Componentes genéricos de um sistema. As relações entre sistema e ambiente. Hierarquia de sistemas. Classificações dos sistemas. Enfoque sistêmico. O pensamento sistêmico aplicado na resolução de problemas. O pensamento sistêmico aplicado às organizações. Modelagem de Sistemas.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7536 - Projeto e Análise de Algoritmos
    (v_id, '20171', '652', 'DEC7536', 'Projeto e Análise de Algoritmos', 'Optativa', 'Op',
     72, 4, NULL,
     'Técnicas de análise de algoritmos identificando classes de problemas e soluções eficientes. Algoritmos clássicos. Complexidade de Algoritmos. Projetos de algoritmos. Estruturas de dados Avançadas. Teoria dos Grafos: conceitos básicos, algorítmos e aplicações.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7542 - Inteligência Artificial II
    (v_id, '20171', '652', 'DEC7542', 'Inteligência Artificial II', 'Optativa', 'Op',
     72, 4, NULL,
     'Introdução Inteligência Computacional. Lógica Nebulosa/Fuzzy. Conjuntos nebulosos. Tratamento de Incertezas: fuzificação e defuzificação. Raciocínio e inferência em lógica nebulosa. Algoritmos Genéticos e Programação Genética. Sistemas de Colônia de Formigas. Redes Neurais Artificiais. Aprendizado não supervisionado e supervisionado.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7548 - Comunicação de Dados
    (v_id, '20171', '652', 'DEC7548', 'Comunicação de Dados', 'Optativa', 'Op',
     72, 4, NULL,
     'Fundamentos de comunicação de dados. Formas de transmissão de dados. Modulação por amplitude, ângulo e pulso. Demodulação. Modulação e Transmissão Digital. Meios de transmissão de dados. Detecção e correção de erros. Interfaces de comunicação de dados. Padronização de comunicação de dados.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7562 - Sistemas Operacionais Embarcados
    (v_id, '20171', '652', 'DEC7562', 'Sistemas Operacionais Embarcados', 'Optativa', 'Op',
     72, 4, NULL,
     'Conceitos de sistemas embarcados e sistemas operacionais embarcados. Projeto de sistemas operacionais embarcados. Sistemas operacionais embarcados de tempo real. Implementação de sistemas operacionais embarcados.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- DEC7564 - Projetos de Sistemas Ubíquos
    (v_id, '20171', '652', 'DEC7564', 'Projetos de Sistemas Ubíquos', 'Optativa', 'Op',
     72, 4, NULL,
     'Fundamentos de Sistemas Ubíquos e Pervasivos: computação móvel e embarcada, computação sensível ao contexto e descoberta de serviços. Fundamentos de sistemas operacionais embarcados, sistemas autônomos e reconfiguráveis. Tecnologias de Sistemas ubíquos: Middleware para sistemas ubíquos, Redes de Sensores Sem Fio, Identificação por Rádio Frequência (RFID), FlexRay, TinyOs, Android, Bluetooth.',
     '[]'::jsonb,
     '[]'::jsonb, NULL, TRUE),
    -- LSB7244 - Língua Brasileira de Sinais - Libras I (PCC 18h-a)
    (v_id, '20171', '652', 'LSB7244', 'Língua Brasileira de Sinais - Libras I (PCC 18h-a)', 'Optativa', 'Op',
     72, 4, NULL,
     'Prática de conversação em Libras habilitando o aluno a se comunicar nível básico. Mitos e Crenças relacionadas à Língua Brasileira de Sinais (Libras) e aos Surdos. Noções sobre os estudos linguísticos das línguas de sinais em diferentes níveis da descrição linguística. Conceitos básicos da Língua Brasileira de Sinais como iconicidade e arbitrariedade e aspectos culturais e históricos específicos da comunidade surda brasileira. Educação de surdos, papéis dos professores e de intérpretes de libras-português em uma perspectiva inclusiva. Atividades de prática como componente curricular aplicadas à comunicação em Libras.',
     '["LSB7904"]'::jsonb,
     '[]'::jsonb, NULL, TRUE);

END $$;

-- Total: 59 disciplinas (35 Ob + 24 Op)