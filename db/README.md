# db/ — Migrations do Supabase

Histórico incremental de alterações no schema do banco. Todos os arquivos rodam no **Supabase Dashboard → SQL Editor**.

---

## Ordem de aplicação

| Arquivo | O que faz |
|---|---|
| `schema.sql` | **Base — aplicar primeiro.** Schema completo v2 para Supabase: 8 tabelas, triggers, RLS e view kanban. |
| `seed.sql` | Dados iniciais (usuários de teste). Aplicar após o schema em ambiente de desenvolvimento. |
| `migration_001_parecer_coord.sql` | Adiciona status `parecer_coord` ao CHECK constraint de `requerimentos.status`. |
| `migration_002_insert_publico.sql` | Adiciona políticas de INSERT para o formulário público (alunos não autenticados via anon key). |
| `migration_003_remove_protocolo.sql` | Remove a coluna `protocolo` e atualiza a RPC de submissão para identificar requerimentos pelo `id`. |
| `migration_004_numero_processo.sql` | Adiciona coluna `numero_processo` (preenchida manualmente pela SIG durante o processamento no SPA/SOLAR). |
| `migration_005_status_concluido.sql` | Adiciona `concluido` ao CHECK constraint (o kanban usa esse estado final unificado). |
| `migration_006_simplificar_status.sql` | Remove os status `aprovado`, `rejeitado`, `revisao_solicitada` e `cancelado`; unifica em `concluido`. |
| `migration_007_tipo_requerimento.sql` | Adiciona coluna `tipo_requerimento` (`validacao` ou `equivalencia`) e atualiza a RPC e a view kanban. |

---

## Fluxo de status atual (após migration 006)

```
novo → triagem_sig → em_analise_coord → parecer_coord → concluido
```

> `em_revisao_ia` existe no schema base mas é opcional — usado quando o workflow de IA está ativo.

---

## Relação com `ufsc-validacao/db/migration_000_schema_completo.sql`

O arquivo `ufsc-validacao/db/migration_000_schema_completo.sql` é uma **versão consolidada** do schema, incorporando todas as evoluções das migrations acima em um único arquivo. É útil para criar um ambiente novo sem precisar rodar as migrations em sequência.

Em produção, o Supabase foi configurado aplicando `schema.sql` + migrations `001–007` em ordem. O `migration_000` serve como referência e para novos ambientes.

---

## Como aplicar uma migration

1. Abra o **Supabase Dashboard** do projeto
2. Vá em **SQL Editor → New query**
3. Cole o conteúdo do arquivo e clique em **Run**
4. Confirme o resultado na aba de output

Todos os scripts são idempotentes onde possível (`IF NOT EXISTS`, `CREATE OR REPLACE`, `DROP CONSTRAINT IF EXISTS`).
