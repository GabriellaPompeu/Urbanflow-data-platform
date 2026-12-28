# UrbanFlow Data Platform

Plataforma de dados de ponta a ponta simulando uma operação de mobilidade urbana integrada (carros, motos, bicicletas e patinetes). O projeto foi construído com foco em **Engenharia de Dados**, saindo da modelagem relacional normalizada no PostgreSQL até um pipeline ETL modular em Python e camada analítica pronta para KPIs.

---

## 🎯 Proposta do Projeto

O objetivo é centralizar e transformar dados operacionais de corridas, usuários, motoristas, frota, pagamentos e manutenções em informações confiáveis para tomada de decisão, respondendo perguntas reais de negócio como:

- Quais usuários mais utilizam a plataforma?
- Qual modalidade de transporte gera mais receita aprovada?
- Onde estão os maiores gargalos de inadimplência (pagamentos recusados/pendentes)?
- Quais veículos concentram o maior custo e volume de manutenção?
- Qual é a duração média das viagens concluídas?

---

## 🏗️ Arquitetura de Dados (3 Camadas)

O banco PostgreSQL (`urbanflow`) está organizado em três schemas com responsabilidades separadas:

1. **`operacional` (concluído):** dados transacionais normalizados (3FN), com integridade referencial e validações estritas diretamente no banco.
2. **`staging` (concluído):** área intermediária para ingestão e tratamento de dados via Python/Pandas.
3. **`analytics` (concluído):** views unificadas e agregadas otimizadas para análise e visualização de KPIs.

```text
urbanflow-data-platform/
├── database/
│   ├── 01_schemas.sql          # Criação idempotente dos schemas (operacional, staging, analytics)
│   ├── 02_tables.sql           # DDL das 6 tabelas operacionais e constraints
│   ├── 03_seed_data.sql        # Carga inicial de dados fictícios realistas
│   ├── 04_analytics.sql        # Consultas SQL de negócio
│   └── 05_analytics_layer.sql  # Views da camada analytics (unificação e KPIs)negócio
├── data/
│   ├── raw/                  # Dados brutos (viagens_externas.csv)
│   └── processed/            # Dados tratados pelo ETL (viagens_externas_limpas.csv)
├── pipeline/                 # Módulos ETL em Python
│   ├── db.py                 # Conexão reutilizável com PostgreSQL
│   ├── extract.py            # Extração do CSV bruto e tabelas operacionais
│   ├── transform.py          # Limpeza e padronização com Pandas
│   └── load.py               # Carga em CSV/staging e configuração de logs
├── analysis/                 # Análises e visualizações finais (Dia 3)
├── logs/                     # Logs de execução do pipeline (pipeline.log)
├── .env.example              # Modelo de variáveis de ambiente (sem credenciais)
├── analysis/
│   ├── gerar_graficos.py       # Geração de gráficos a partir das views analíticas
│   └── graficos/               # PNGs gerados (receita_modalidade.png, pagamentos_por_status.png)
├── .gitignore
└── requirements.txt          # Dependências Python
```

---

## 🛠️ Tecnologias Utilizadas

- **Banco de Dados:** PostgreSQL + pgAdmin 4
- **Linguagens:** SQL e Python
- **ETL, Dados e Visualização:** Pandas, SQLAlchemy, Psycopg, python-dotenv, logging e Matplotlib
- **Versionamento e Ambiente:** Git, GitHub, VS Code e ambiente virtual (`venv`)

---

## ✅ O que já foi feito

### Dia 1 — Camada Operacional e SQL
- **Schemas idempotentes:** criação de `operacional`, `staging` e `analytics`.
- **Modelagem relacional (3FN)** com 6 entidades em `operacional`:
  - `usuarios`
  - `motoristas`
  - `veiculos` (carros, motos, bicicletas e patinetes)
  - `viagens` (com `motorista_id` opcional para bikes e patinetes)
  - `pagamentos`
  - `manutencoes`
- **Integridade e regras de negócio no banco:** chaves primárias `GENERATED ALWAYS AS IDENTITY`, chaves estrangeiras, `NOT NULL`, `UNIQUE`, uso de `TIMESTAMPTZ` e constraints `CHECK` (incluindo validação de formato via regex para CPF e CNH, valores positivos e consistência temporal de viagens).
- **Carga inicial (`seed`):** script idempotente (`ON CONFLICT DO NOTHING`) com cenários reais — viagens canceladas, pagamentos aprovados/recusados/pendentes, corridas sem motorista e múltiplos registros de manutenção.
- **Consultas SQL de negócio (`database/04_analytics.sql`):**
  1. Ranking de usuários com mais viagens concluídas.
  2. Receita total aprovada por modalidade de veículo.
  3. Mapeamento de inadimplência (pagamentos recusados e pendentes).
  4. Custo total e volume de manutenção por veículo (incluindo frota sem ocorrência via `COALESCE` e `RIGHT/LEFT JOIN`).
  5. Duração média em minutos das viagens concluídas (`EXTRACT(EPOCH ...)`).

### Dia 2 — Ambiente Python e Pipeline ETL
- **Ambiente e configuração:** criação do ambiente virtual (`.venv`), ``requirements.txt``, ``.gitignore``, ``.env`` (local) e ``.env.example``.
- **Conexão segura (``pipeline/db.py``):** módulo reutilizável com SQLAlchemy, psycopg e variáveis de ambiente (com ``quote_plus`` para caracteres especiais na senha e ``pool_pre_ping``).
- **Extração (``pipeline/extract.py``):** leitura do CSV bruto ``data/raw/viagens_externas.csv`` com ``dtype=str`` e extração das tabelas do schema ``operacional``.
- **Transformação (pipeline/transform.py):** limpeza com Pandas removendo duplicatas por ``id_externo``, padronizando textos (``strip``/``lower``), convertendo vírgula decimal para ponto, tipando valores e datas com ``errors="coerce"``, calculando a coluna derivada ``duracao_min`` e descartando registros sem ``usuario_email``.
- **Carga e observabilidade (pipeline/load.py):** salvamento do CSV tratado em ``data/processed/viagens_externas_limpas.csv``, carga na tabela ``staging.viagens_externas`` (``if_exists="replace"``) e registro de execução/erros em ``logs/pipeline.log`` via logging com ``try/except``.

### Dia 3 — Camada Analítica e Visualizações
- **Views em `analytics` (`database/05_analytics_layer.sql`):**
  - `analytics.vw_viagens_unificadas`: unificação das viagens de `operacional` e `staging` via `UNION ALL` e `LEFT JOIN` com `pagamentos`.
  - `analytics.vw_kpi_receita_modalidade`: total de viagens, receita aprovada (`FILTER (WHERE ...)`) e duração média por tipo de veículo.
  - `analytics.vw_kpi_pagamentos_status`: volume, valor total e participação percentual por status de pagamento (*window function* `SUM(COUNT(*)) OVER ()`).
- **Gráficos automatizados (`analysis/gerar_graficos.py`):** leitura direta das views via `pd.read_sql` e geração dos gráficos em `analysis/graficos/` com Matplotlib.

---

## 📊 Visualizações Geradas

![Receita aprovada por modalidade](analysis/graficos/receita_modalidade.png)

![Viagens por status de pagamento](analysis/graficos/pagamentos_por_status.png)
---

## 🚀 Roadmap
- [x] **Dia 1 — Camada Operacional e SQL**
- [x] **Dia 2 — Ambiente Python e Pipeline ETL**
- [x] **Dia 3 — Camada Analítica e Entrega Final**
  - Consolidação das views de KPIs no schema `analytics`.
  - Geração de indicadores e gráficos em `analysis/`.
  - Documentação final com instruções completas de reprodução e prints dos resultados.
---

## ▶️ Como executar a parte atual (SQL)

1. Crie um banco chamado `urbanflow` no PostgreSQL.
2. Execute os scripts da pasta `database/` **na ordem**:
   1. `01_schemas.sql`
   2. `02_tables.sql`
   3. `03_seed_data.sql`
   4. `04_analytics.sql` (para rodar as consultas de negócio)
3. Crie e ative o ambiente virtual e instale as dependências:
```PowerShell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```
4. Copie .env.example para .env e preencha DB_PASSWORD com a senha do seu PostgreSQL.
5. Execute o pipeline completo com ``python pipeline/load.py`` no PowerShell
6. Confira os arquivos gerados em ``data/processed/viagens_externas_limpas.csv`` e ``logs/pipeline.log``, além da tabela ``staging.viagens_externas`` no PostgreSQL.
7. Execute `database/05_analytics_layer.sql` no PostgreSQL (após a carga de `staging`).
8. Gere os gráficos com `python analysis/gerar_graficos.py` no PowerShell e confira os PNGs em `analysis/graficos/`.