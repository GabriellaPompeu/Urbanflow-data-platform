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
2. **`staging` (em construção):** área intermediária para ingestão e tratamento de dados via Python/Pandas.
3. **`analytics` (em construção):** tabelas e views agregadas otimizadas para análise e visualização de KPIs.

```text
urbanflow-data-platform/
├── database/
│   ├── 01_schemas.sql        # Criação idempotente dos schemas (operacional, staging, analytics)
│   ├── 02_tables.sql         # DDL das 6 tabelas operacionais e constraints
│   ├── 03_seed_data.sql      # Carga inicial de dados fictícios realistas
│   └── 04_analytics.sql      # Consultas SQL de negócio
├── data/
│   ├── raw/                  # Dados brutos para ingestão no pipeline (Dia 2)
│   └── processed/            # Dados tratados pelo ETL (Dia 2)
├── pipeline/                 # Módulos ETL em Python (extract, transform, load) (Dia 2)
├── analysis/                 # Análises e visualizações finais (Dia 3)
├── logs/                     # Logs de execução do pipeline
├── .env.example              # Modelo de variáveis de ambiente (sem credenciais)
├── .gitignore
└── requirements.txt          # Dependências Python
```

---

## 🛠️ Tecnologias Utilizadas

- **Banco de Dados:** PostgreSQL + pgAdmin 4
- **Linguagens:** SQL e Python
- **ETL e Dados *(em implementação)*:** Pandas, SQLAlchemy, Psycopg, python-dotenv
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

---

## 🚀 Próximos Passos (Roadmap)

- [ ] **Dia 2 — Ambiente Python e Pipeline ETL**
  - Configuração de `.venv`, `requirements.txt` e `.env`.
  - Conexão segura Python ↔ PostgreSQL.
  - Scripts modulares de extração (`extract.py`), limpeza/transformação com Pandas (`transform.py`) e carga (`load.py`) para `staging` e `analytics`, com logs de execução.
- [ ] **Dia 3 — Camada Analítica e Entrega Final**
  - Consolidação das tabelas/views de KPIs no schema `analytics`.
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

---

## 🔐 Boas práticas de segurança

Credenciais de banco de dados e arquivos de ambiente local (`.env`, `.venv/` e logs) não são versionados no repositório, sendo ignorados via `.gitignore`.