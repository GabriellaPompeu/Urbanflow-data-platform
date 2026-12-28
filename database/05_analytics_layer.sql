CREATE OR REPLACE VIEW analytics.vw_viagens_unificadas AS

-- Aqui coloco os dados internos do schema operacional
SELECT 
	'operacional' AS origem,
	v.viagem_id::TEXT AS id_referencia,
	u.email AS usuario_email,
	t.tipo AS tipo_veiculo,
	v.inicio_em AS inicio_em,
	v.fim_em AS fim_em,
	ROUND((EXTRACT(EPOCH FROM (fim_em - inicio_em)) / 60)::NUMERIC, 2) AS duracao_min,
	p.valor AS valor,
	p.status AS status_pagamento
FROM operacional.viagens AS v
JOIN operacional.usuarios AS u ON u.usuario_id = v.usuario_id
LEFT JOIN operacional.pagamentos AS p ON p.viagem_id = v.viagem_id
JOIN operacional.veiculos AS t ON t.veiculo_id = v.veiculo_id

UNION ALL

-- Aqui coloco os dados externos já limpos no schema staging
SELECT
	'externo' AS origem,
	e.id_externo AS id_referencia,
	e.usuario_email AS usuario_email,
	e.tipo_veiculo AS tipo_veiculo,
	e.inicio_em AS inicio_em,
	e.fim_em AS fim_em,
	ROUND(e.duracao_min::NUMERIC, 2) AS duracao_min,
	e.valor AS valor,
	e.status_pagamento AS status_pagamento
FROM staging.viagens_externas e;

-- ---------------------------------------------
DROP VIEW IF EXISTS analytics.vw_kpi_receita_modalidade;
CREATE OR REPLACE VIEW analytics.vw_kpi_receita_modalidade AS
SELECT
	tipo_veiculo,
	COUNT(*) AS total_viagens,
	COALESCE(SUM(valor) FILTER (WHERE status_pagamento = 'aprovado'), 0) AS receita_aprovada,
	ROUND(AVG(duracao_min), 2) AS duracao_media_min
FROM analytics.vw_viagens_unificadas
GROUP BY tipo_veiculo;

-- ---------------------------------------------
DROP VIEW IF EXISTS analytics.vw_kpi_pagamentos_status;
CREATE OR REPLACE VIEW analytics.vw_kpi_pagamentos_status AS
SELECT
	COALESCE(status_pagamento, 'sem_pagamento') AS status_pagamento,
	COUNT(*) AS qtd_viagens,
	SUM(valor) AS valor_total,
	ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentual_viagens
FROM analytics.vw_viagens_unificadas
GROUP BY status_pagamento;
