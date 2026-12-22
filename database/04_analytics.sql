-- Questão 1: Ranking de usuários com mais viagens concluídas
SELECT u.nome, COUNT(v.usuario_id) as qtd
FROM operacional.viagens AS v
LEFT JOIN operacional.usuarios AS u ON v.usuario_id = u.usuario_id
WHERE v.status = 'concluida'
GROUP BY u.nome, u.usuario_id
ORDER BY qtd DESC;

-- Questão 2: Receita por modalidade (pagamentos aprovados)
SELECT v.tipo, SUM(p.valor) AS total
FROM operacional.viagens AS i
LEFT JOIN operacional.veiculos AS v ON v.veiculo_id = i.veiculo_id
LEFT JOIN operacional.pagamentos AS p ON p.viagem_id = i.viagem_id
WHERE p.status = 'aprovado'
GROUP BY v.tipo
ORDER BY total DESC;

-- Questão 3: Inadimplência (pagamentos recusados ou pendentes)
SELECT v.viagem_id, u.nome, p.valor, p.metodo, p.status
FROM operacional.viagens AS v
JOIN operacional.usuarios AS u ON u.usuario_id = v.usuario_id
JOIN operacional.pagamentos AS p ON p.viagem_id = v.viagem_id
WHERE p.status IN ('recusado', 'pendente')
ORDER BY p.valor DESC;

-- Questão 4: Custo de manutenção
SELECT v.placa_ou_codigo, v.tipo, COUNT(m.veiculo_id) AS qtd, COALESCE(SUM(m.custo), 0) AS total
FROM operacional.manutencoes AS m
RIGHT JOIN operacional.veiculos AS v ON v.veiculo_id = m.veiculo_id
GROUP BY v.veiculo_id
ORDER BY total DESC;

-- Questão 5: Duração média em minutos das viagens concluídas
SELECT ROUND(AVG(EXTRACT(EPOCH FROM (fim_em - inicio_em)) / 60), 2) AS duracao
FROM operacional.viagens AS v
WHERE v.status = 'concluida';




