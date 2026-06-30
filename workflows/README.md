# workflows/ — Workflows Auxiliares e Scripts de Banco

Esta pasta contém workflows e scripts usados para configurar e alimentar as tabelas de currículo de curso no Supabase.

---

## Inventário

| Arquivo | O que faz |
|---|---|
| `curriculo_schema_supabase.sql` | Cria as tabelas `curriculos` e `curriculo_disciplinas` no Supabase. **Rode antes dos seeds.** |
| `seed_652_20171.sql` | Seed do currículo 652/20171 — Tecnologias da Informação e Comunicação (noturno) |
| `seed_653_20251.sql` | Seed do currículo 653/20251 — Engenharia de Energia |
| `seed_654_20161.sql` | Seed do currículo 654/20161 — Fisioterapia |
| `seed_655_20201.sql` | Seed do currículo 655/20201 — Engenharia de Computação |
| `seed_656_20251.sql` | Seed do currículo 656/20251 — Medicina |
| `workflow_sig_curriculo.json` | Workflow n8n para atualização e histórico de currículos de curso. |
| `setup-banco-autosig.json` | *(Histórico)* Setup inicial em PostgreSQL autohospedado — não usado em produção. Ver nota abaixo. |

---

## Passo a passo — currículos de curso

### 1. Criar as tabelas de currículo

No **Supabase Dashboard → SQL Editor**, cole e execute o conteúdo de:

```
curriculo_schema_supabase.sql
```

O script cria as tabelas `curriculos` e `curriculo_disciplinas` com RLS habilitado. É idempotente (`CREATE TABLE IF NOT EXISTS`).

### 2. Carregar os seeds

Ainda no SQL Editor, execute os arquivos `seed_*.sql` dos cursos desejados. Cada arquivo é independente e pode ser rodado separadamente.

Os PDFs de origem estão em `referencia documental/` (raiz do repositório) e foram a fonte para gerar esses seeds.

### 3. Importar o workflow de currículo

Para versionar e rastrear atualizações via n8n:

1. Abra o n8n → **Workflows → Import from file**
2. Selecione `workflow_sig_curriculo.json`
3. Configure a credencial do Supabase (service_role key) antes de ativar

---

## Nota sobre `setup-banco-autosig.json`

Este é o setup original do projeto, quando o banco rodava em PostgreSQL autohospedado (banco `autosig`). O projeto migrou para Supabase. O arquivo está mantido aqui por referência histórica, não é utilizado em produção.
