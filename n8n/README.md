# n8n/ — Workflows de Automação do AutoSIG

Workflows completos prontos para importação no n8n. Organizados em duas categorias: **banco de dados** (sincronização e manutenção) e **notificações** (e-mails automáticos e IA).

> **Contexto de desenvolvimento:** os workflows foram desenvolvidos e testados em n8n local com banco PostgreSQL local. As credenciais salvas nos JSONs são do ambiente de desenvolvimento — **precisam ser reconfiguradas após importação em qualquer outra instância do n8n**, incluindo a produção.

---

## Inventário

### db/ — Banco de dados

| Arquivo | Trigger | O que faz |
|---|---|---|
| `AutoSIG — 01 Criar Banco PostgreSQL.json` | Manual | Cria os schemas (`workflow`, `referencia`, `controle`) e todas as tabelas espelho no PostgreSQL local. **Rode primeiro ao configurar um novo ambiente.** |
| `AutoSIG — 02 Sync Diário.json` | Cron `0 2 * * *` (02:00) | Lê os dados do Supabase via API e sincroniza para o banco PostgreSQL local (UPSERT). |
| `AutoSIG — 03 Purga Semestral.json` | Manual / Cron | Remove registros antigos do banco local ao fim do semestre. |

### notificações/

| Arquivo | Trigger | O que faz |
|---|---|---|
| `SIG — A: Novo Pedido (notifica SIG + aluno).json` | Webhook `POST /sig-requerimento` | Recebe novo requerimento; envia e-mail de confirmação ao aluno e aviso interno à SIG. |
| `SIG — B: Mudança de Status (coordenação + aluno).json` | Webhook `POST /sig-status` | Detecta mudança de status; roteia e-mail ao aluno, à coordenação ou à SIG conforme o destino. |
| `SIG — C: Relatório Quinzenal (toda segunda alternada).json` | Cron quinzenal | Gera e envia relatório de requerimentos em aberto para a SIG. |
| `workflow-E-erro-handler.json` | Sub-workflow | Captura e notifica erros disparados pelos demais workflows. |

### raiz

| Arquivo | Trigger | O que faz |
|---|---|---|
| `SIG — D: Análise de IA (Gemini).json` | Webhook `POST /sig-analise-ia` | Recebe requerimento após submissão, consulta currículo no Supabase, chama Gemini para análise e salva o sumário de volta no Supabase. |

---

## ⚠️ Pontos de atenção ao importar em novo ambiente

### 1. Credenciais do PostgreSQL — workflows de banco (01, 02, 03)

Todos os nós Postgres dos workflows `01`, `02` e `03` estão vinculados à credencial **`Postgres autosig`** criada no n8n de desenvolvimento local. Após importar, essa credencial não existirá (ou apontará para o banco errado).

**O que fazer:**
1. No n8n, crie uma credencial em **Credentials → New → Postgres**:
   - **Name:** `Postgres autosig` (use este nome exato — os workflows já referenciam ele)
   - **Host / Port / Database / User / Password:** dados do novo banco PostgreSQL
   - **SSL:** conforme o ambiente (disable em local, require em produção)
2. Abra cada workflow de banco
3. Clique em qualquer nó Postgres → campo **"Credential to connect with"** → selecione `Postgres autosig`
4. O n8n perguntará se deseja aplicar a todos os nós do mesmo tipo — confirme

### 2. Credencial do Supabase — workflow 02 (Sync Diário)

O workflow `02` usa a credencial **`Supabase account`** para ler dados via API REST do Supabase.

**O que fazer:**
1. Crie em **Credentials → New → Supabase**
2. Preencha com a URL e a **service_role key** do projeto Supabase
3. Re-vincule nos nós HTTP que apontam para `sygcnmuyhfacujmsaeus.supabase.co`

### 3. Credenciais do Gmail — workflows de notificação (A, B, C, E)

Os nós de e-mail (ex: `Gmail — Notificar SIG1`, `Gmail — Confirmar Aluno`) estão vinculados a uma conta Gmail do ambiente de desenvolvimento.

**O que fazer:**
1. Crie em **Credentials → New → Gmail OAuth2** com a conta Gmail da SIG
2. Re-vincule em cada nó de envio de e-mail nos workflows A, B, C e E

### 4. Credencial do Gemini — workflow D (Análise IA)

O workflow D usa a API do Gemini. A chave está configurada como credencial no n8n de desenvolvimento.

**O que fazer:**
1. Crie em **Credentials → New → Google Gemini(PaLM) Api** (ou equivalente)
2. Re-vincule no nó de chamada ao Gemini dentro do workflow D

> **Atenção — chave substituída por placeholder:** os workflows D, B e C continham a service_role key do Supabase hardcoded nos headers HTTP. Nos arquivos deste repositório a chave foi substituída pelo placeholder `SUPABASE_SERVICE_ROLE_KEY`. Após importar, edite manualmente cada nó HTTP afetado e cole a chave real (ou, preferencialmente, mova-a para uma credencial do n8n).
>
> **Se a chave original ficou exposta** (ex: foi commitada antes da substituição), **rotacione-a imediatamente** no Supabase: **Project Settings → API → service_role → Regenerate**. Depois atualize a nova chave nos workflows no n8n e em qualquer outro lugar onde ela seja usada.

---

## ⚠️ URL do front-end hardcoded — atualizar no deploy oficial

No workflow **A (Novo Pedido)**, dentro do nó `Montar Emails`, há uma URL do front-end usada para compor o link do botão no e-mail enviado à SIG:

```js
const appUrl = 'https://sigv-2-8wj41mu1r-moniquer-ms-projects.vercel.app/';
```

Esta é a URL do deploy de preview na Vercel. **Após o deploy oficial, atualizar para a URL definitiva** (ex: `https://sig.ufsc.br` ou o domínio final configurado).

**Como atualizar:**
1. Abra o workflow A no n8n
2. Clique no nó `Montar Emails` (Code node)
3. Altere o valor de `appUrl` para a URL de produção
4. Salve e reative o workflow

---

## Ordem de ativação recomendada

Para um ambiente novo do zero:

1. Rode **workflow 01** (manual) — cria o banco local
2. Configure todas as credenciais (Postgres, Supabase, Gmail, Gemini)
3. Ative **workflow 02** — sync diário passa a rodar às 02:00
4. Ative **workflows A, B, C, E** — notificações passam a responder aos webhooks
5. Ative **workflow D** — análise de IA passa a responder ao webhook
6. Workflow **03** (purga semestral) pode ser ativado ou deixado para execução manual

---

## Webhooks e URLs de produção

Os workflows de notificação e IA esperam receber chamadas na instância de produção do n8n (`https://n8n.pide.ufsc.br`). Confirme que as variáveis de ambiente do front-end apontam para os paths corretos:

```env
VITE_N8N_WEBHOOK_URL=https://n8n.pide.ufsc.br/webhook/sig-requerimento
VITE_N8N_WEBHOOK_STATUS=https://n8n.pide.ufsc.br/webhook/sig-status
VITE_N8N_WEBHOOK_AI=https://n8n.pide.ufsc.br/webhook/sig-analise-ia
VITE_N8N_WEBHOOK_HISTORICO=https://n8n.pide.ufsc.br/webhook/sig/curriculo/historico
```
