# Carteira

Aplicação Rails para planejar e acompanhar carteiras de investimento. Cada carteira é
dividida em **categorias** (ex.: Ações, Renda Fixa), e cada categoria reúne seus **ativos**.
Você define as metas (valor a investir, aporte mensal, % ideal de cada categoria e ativo)
e registra quanto já foi investido e o saldo atual. A aplicação mostra o resultado, o
progresso e onde a carteira está fora do planejado.

```
Portfolio (carteira) 1 ──< N Category (categoria) 1 ──< N Asset (ativo)
```

Todos os valores são preenchidos manualmente. A aplicação não consulta cotações.

## Funcionalidades

- **Lista de carteiras** (`/`): mostra as carteiras e permite criar uma nova ali mesmo.
- **Editor da carteira** (`/portfolios/:id`): nome, descrição, valor a investir, aporte
  mensal, categorias e ativos ficam num único formulário (nested attributes).
  - Categorias e ativos novos são adicionados sem recarregar a página.
  - Para reordenar, arraste pela alça ou use as setas ↑/↓ com a alça em foco.
  - Excluir só marca o item. Ele é removido ao salvar, e dá para desfazer antes.
  - Os totais (investido, saldo, resultado, falta investir, soma dos %) são recalculados
    enquanto você digita. O valor "Alocado" da categoria é sugerido a partir do % ideal.
  - Um aviso aparece quando há alterações não salvas.
- **Estatísticas** (janela sobre o editor):
  - progresso até a meta e meses de aporte que faltam;
  - % atual × % ideal de cada categoria;
  - maiores posições e os melhores e piores resultados;
  - alertas de inconsistência. Por exemplo: os % das categorias não somam 100%, ou a
    soma dos valores alocados difere do valor a investir.
- **Ativos da carteira** (janela): os ativos agrupados por categoria, com o % de cada
  um, quanto já foi investido e quanto falta investir. Mostra os valores já salvos.

## Stack

- Ruby 3.2.2 e Rails 8.0
- PostgreSQL
- Hotwire (Turbo + Stimulus) com Importmap, sem build de JavaScript
- Propshaft e CSS puro
- Interface em português (`pt-BR`), fuso horário de Brasília
- Testes com Minitest, mais Capybara/Selenium (Chrome headless) nos testes de sistema

## Modelo de dados

| Tabela       | Colunas principais |
|--------------|--------------------|
| `portfolios` | `name`, `description`, `total_value`, `monthly_contribution` |
| `categories` | `portfolio_id`, `position`, `name`, `target_percentage`, `allocated_value`, `monthly_contribution` |
| `assets`     | `category_id`, `position`, `name`, `invested_amount`, `balance`, `monthly_contribution`, `target_price`, `quantity`, `target_percentage` |

- Valores monetários são `decimal(15,2)`, percentuais `decimal(5,2)` e quantidade
  `decimal(15,4)`.
- Todos os campos numéricos são `NOT NULL`, com default `0` e CHECK constraints: valores
  ≥ 0 e percentuais entre 0 e 100.
- Os nomes são únicos dentro do pai, sem diferenciar maiúsculas: uma categoria por nome
  em cada carteira, um ativo por nome em cada categoria. O banco garante isso com um
  índice único, e os models validam também quando os registros chegam juntos pelo
  formulário.
- Excluir uma carteira apaga suas categorias e ativos (cascata no banco e no Rails).

## Organização do código

| Caminho | O que contém |
|---------|--------------|
| `app/controllers/portfolios_controller.rb` | `index`, `show` (é o editor), `create`, `update`, `destroy` |
| `app/models/portfolio/stats.rb` | Cálculos de estatísticas e alertas da carteira |
| `app/models/concerns/positioned.rb` | Ordenação por `position` dentro do pai |
| `app/models/concerns/unique_name_among_siblings.rb` | Validação de nome único entre irmãos |
| `app/form_builders/application_form_builder.rb` | Form builder padrão da aplicação |
| `app/helpers/` | Helpers de ícones (`icons_helper`) e de formatação de estatísticas (`stats_helper`) |
| `app/views/portfolios/` | Lista, editor, partials de categoria/ativo e janelas de estatísticas e ativos |
| `app/javascript/controllers/` | Controllers Stimulus (lista abaixo) |

Controllers Stimulus:

- `nested-rows`: adiciona linhas novas a partir de um `<template>`.
- `removable`: marca ou desmarca um item para exclusão.
- `sortable` / `category-sortable`: reordenam arrastando ou pelo teclado.
- `category`: recalcula os totais de uma categoria.
- `portfolio`: recalcula os destaques do topo e avisa sobre alterações não salvas.
- `overlay`: abre e fecha as janelas `<dialog>`.

## Como rodar

Requisitos: Ruby 3.2.2 (ver `.ruby-version`) e PostgreSQL rodando localmente. A
configuração de conexão fica em `config/database.yml`, e pode ser sobrescrita com a
variável `DATABASE_URL`.

```sh
bundle install
bin/rails db:prepare   # cria o banco e roda as migrations
bin/rails db:seed      # opcional: cria a "Carteira Exemplo"
bin/dev                # sobe o servidor
```

O servidor sobe em <http://localhost:8080>. Para usar outra porta, defina a variável
`PORT`.

## Testes

```sh
bin/rails test          # models (inclui Portfolio::Stats) e controllers
bin/rails test:system   # fluxo completo no navegador (precisa do Google Chrome)
```

Análise estática:

```sh
bin/rubocop
bin/brakeman
```

## Deploy

O projeto já tem `Dockerfile` e configuração do Kamal (`config/deploy.yml`), gerados
pelo Rails 8. Ajuste servidor, registry e segredos (`.kamal/secrets`) antes de usar:

```sh
bin/kamal setup
bin/kamal deploy
```
