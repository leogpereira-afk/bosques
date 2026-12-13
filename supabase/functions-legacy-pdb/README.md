# Funções legadas pdb-* (Portal dos Bosques v1)

- **Origem:** repositório `leogpereira-afk/portal-bosques`, commit `938dda84f894fa5df546f7004018b2731936ad40` (28/09/2026), pasta `supabase/`.
- **Data da cópia:** 13/12/2026.
- **Motivo:** preservar o código-fonte das 6 funções `pdb-acervo`, `pdb-nucleo`, `pdb-omie`, `pdb-p`, `pdb-rotina`, `pdb-setup`, que continuam ativas no Supabase "Projetos Léo", antes de desativar o repositório `portal-bosques`. O sistema oficial em uso é o `bosques` (funções `bsq-*`).

## Conteúdo

- `functions/pdb-*/index.ts`: as 6 funções.
- `functions/_shared/`: módulos que elas importam (`../_shared/...`), no mesmo caminho relativo.
- `config.toml` e `migrations/`: configuração e migrações originais do `portal-bosques`, como referência.

## Atenção

Pasta de arquivo histórico. Nada aqui é publicado automaticamente; as funções em uso pelo `bosques` ficam em `supabase/functions/bsq-*`. Não fazer deploy a partir desta pasta sem aprovação do Léo.
