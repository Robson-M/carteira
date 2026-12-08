# Carteira

Aplicação Rails para **montar** carteiras de investimento:

```
Portfolio (carteira) 1 ──< N Category (categoria) 1 ──< N Asset (ativo)
```

Por enquanto todos os valores (saldo, aporte, % ideal, alocado…) são preenchidos manualmente.

- `/` — lista de carteiras, com criação inline.
- `/portfolios/:id` — editor da carteira: nome, totais, categorias e ativos num único
  formulário (nested attributes). Linhas novas são adicionadas sem recarregar
  (Stimulus `nested-rows`); excluir = marcar o checkbox e salvar.

## Modelo de dados

| Tabela       | Colunas principais |
|--------------|--------------------|
| `portfolios` | `name`, `description`, `total_value`, `monthly_contribution` |
| `categories` | `portfolio_id`, `name`, `target_percentage`, `allocated_value`, `monthly_contribution` |
| `assets`     | `category_id`, `name`, `balance`, `monthly_contribution`, `target_price`, `quantity`, `target_percentage` |

Valores monetários: `decimal(15,2)`; percentuais: `decimal(5,2)`; quantidade: `decimal(15,4)`.
Todos os numéricos têm default `0` e são `NOT NULL`, com CHECK constraints
(valores ≥ 0, percentuais entre 0 e 100). Nomes são únicos dentro do pai
(categoria por carteira, ativo por categoria, sem diferenciar maiúsculas) e a
exclusão é em cascata.

## Rodando

Requisitos: Ruby (ver `.ruby-version`) e PostgreSQL.

```sh
bundle install
bin/rails db:prepare   # cria o banco e roda as migrations
bin/rails db:seed      # opcional: carteira de exemplo
bin/dev
```

## Testes

```sh
bin/rails test          # models e controllers
bin/rails test:system   # fluxo completo no Chrome headless
```
