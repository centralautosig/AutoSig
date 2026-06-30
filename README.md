# AutoSIG — Repositório do Projeto

Sistema web para solicitação e gestão de requerimentos de validação e equivalência de disciplinas da UFSC Araranguá, com painel interno por kanban e automações via n8n.

---

## Organização das pastas

```
ufsc-validacao/          ← raiz do repositório
│
├── ufsc-validacao/      ← código-fonte da aplicação web (React + Vite)
│   ├── src/             ← componentes, serviços, rotas
│   ├── workflows/       ← workflows n8n de notificação (versionados junto ao código)
│   ├── docs/            ← CHANGELOG e documentação de integração
│   ├── db/              ← migration_000: schema completo consolidado para Supabase
│   └── README.md        ← documentação técnica principal do projeto
│
├── db/                  ← migrations incrementais aplicadas no Supabase
│   ├── schema.sql       ← schema base v2 (Supabase) — aplicar na criação do projeto
│   ├── migration_001 a 007 ← evoluções do schema, em ordem numérica
│   ├── seed.sql         ← dados iniciais (usuários e configurações de teste)
│   └── README.md        ← instruções de aplicação das migrations
│
├── n8n/                 ← workflows completos do n8n (banco de dados + IA + notificações)
│   ├── db/              ← workflows de manutenção do banco (criar, limpar, sync, purga)
│   ├── notificações/    ← workflows de e-mail (novo pedido, mudança de status, relatório)
│   ├── workflow-D-analise-ia.json ← análise de requerimentos com IA
│   └── README.md        ← inventário e instruções de importação
│
├── workflows/           ← workflows auxiliares e scripts de banco
│   ├── setup-banco-autosig.json     ← setup inicial (histórico; produção usa Supabase)
│   ├── workflow_sig_curriculo.json  ← workflow de atualização de currículos de curso
│   ├── curriculo_schema_supabase.sql ← tabelas de currículo no Supabase
│   ├── seed_652 a 656.sql           ← seeds dos currículos por código de curso
│   └── README.md        ← documentação desta pasta
│
└── referencia documental/  ← PDFs dos currículos oficiais dos cursos (fonte primária
                               usada para alimentar as tabelas de currículo no Supabase)
```

---

## Onde começar

- Para **entender a aplicação**: leia `ufsc-validacao/README.md`
- Para **configurar o banco**: veja `db/README.md`
- Para **importar os workflows n8n**: veja `n8n/README.md`
- Para **carregar currículos de curso**: veja `workflows/README.md`

---

## Deploy

A aplicação está em produção na **Vercel**. As variáveis de ambiente de produção estão configuradas no painel da Vercel (Settings → Environment Variables). Veja `ufsc-validacao/README.md` para a lista completa de variáveis.

---

## Conformidade legal

Sistema em conformidade com o **Decreto Federal nº 8.539/2015** (uso do meio eletrônico para processos administrativos na administração pública federal).
