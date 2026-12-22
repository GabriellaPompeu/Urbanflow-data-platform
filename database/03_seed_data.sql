-- 1. USUÁRIOS (5 registros)
INSERT INTO operacional.usuarios (nome, email, cpf)
VALUES
    ('Ana Souza', 'ana@email.com', '12345678901'),
    ('Bruno Lima', 'bruno@email.com', '23456789012'),
    ('Carla Mendes', 'carla@email.com', '34567890123'),
    ('Diego Ferreira', 'diego@email.com', '45678901234'),
    ('Eduarda Costa', 'eduarda@email.com', '56789012345')
ON CONFLICT (cpf) DO NOTHING;

-- 2. MOTORISTAS (3 registros)
INSERT INTO operacional.motoristas (nome, cnh, avaliacao_media)
VALUES
    ('Carlos Silva', '11122233344', 4.90),
    ('Mariana Rocha', '22233344455', 4.75),
    ('Rafael Alves', '33344455566', 4.30)
ON CONFLICT (cnh) DO NOTHING;

-- 3. VEÍCULOS (6 registros cobrindo as 4 modalidades)
INSERT INTO operacional.veiculos (placa_ou_codigo, tipo, modelo, ano, status)
VALUES
    ('ABC1D23', 'carro', 'Hyundai HB20', 2022, 'disponivel'),
    ('EFG4H56', 'carro', 'Chevrolet Onix', 2021, 'manutencao'),
    ('MOT7J89', 'moto', 'Honda CG 160', 2023, 'disponivel'),
    ('BIK-001', 'bicicleta', 'Caloi Urban', 2022, 'disponivel'),
    ('BIK-002', 'bicicleta', 'Caloi Electric', 2024, 'em_uso'),
    ('PAT-001', 'patinete', 'Xiaomi Scooter 4', 2023, 'manutencao')
ON CONFLICT (placa_ou_codigo) DO NOTHING;

-- 4. VIAGENS (8 registros — bike/patinete com motorista_id = NULL)
INSERT INTO operacional.viagens
    (usuario_id, motorista_id, veiculo_id, origem, destino, inicio_em, fim_em, distancia_km, status)
VALUES
    (1, 1, 1, 'Icaraí', 'Centro Niterói', '2026-12-10 08:10:00-03', '2026-12-10 08:28:00-03', 5.40, 'concluida'),
    (1, NULL, 4, 'Praia Vermelha', 'UFF Gragoatá', '2026-12-10 13:00:00-03', '2026-12-10 13:18:00-03', 2.80, 'concluida'),
    (2, 2, 2, 'Santa Rosa', 'Shopping Plaza', '2026-12-11 09:00:00-03', '2026-12-11 09:22:00-03', 6.10, 'concluida'),
    (3, 3, 3, 'São Francisco', 'Charitas', '2026-12-11 18:30:00-03', '2026-12-11 18:45:00-03', 4.20, 'concluida'),
    (4, NULL, 6, 'Ingá', 'Icaraí', '2026-12-12 10:15:00-03', '2026-12-12 10:29:00-03', 1.90, 'concluida'),
    (1, 1, 1, 'Centro Niterói', 'Fonseca', '2026-12-12 17:00:00-03', '2026-12-12 17:35:00-03', 8.70, 'concluida'),
    (5, 2, 2, 'Barreto', 'Centro Niterói', '2026-12-13 11:00:00-03', NULL, NULL, 'cancelada'),
    (2, NULL, 5, 'UFF Praia Vermelha', 'Ingá', '2026-12-13 14:20:00-03', '2026-12-13 14:32:00-03', 1.50, 'concluida');

-- 5. PAGAMENTOS (7 registros — incluindo recusado e pendente)
INSERT INTO operacional.pagamentos (viagem_id, valor, metodo, status, pago_em)
VALUES
    (1, 24.50, 'cartao', 'aprovado', '2026-12-10 08:29:00-03'),
    (2, 6.00, 'pix', 'aprovado', '2026-12-10 13:19:00-03'),
    (3, 28.90, 'cartao', 'recusado', '2026-12-11 09:23:00-03'),
    (4, 15.00, 'pix', 'aprovado', '2026-12-11 18:46:00-03'),
    (5, 8.50, 'carteira', 'aprovado', '2026-12-12 10:30:00-03'),
    (6, 36.20, 'dinheiro', 'aprovado', '2026-12-12 17:36:00-03'),
    (8, 7.00, 'pix', 'pendente', '2026-12-13 14:33:00-03');

-- 6. MANUTENÇÕES (5 registros)
INSERT INTO operacional.manutencoes (veiculo_id, tipo_manutencao, custo, data_manutencao, descricao)
VALUES
    (2, 'Troca de óleo', 220.00, '2026-11-15', 'Revisão periódica dos 40.000 km'),
    (2, 'Freios', 480.00, '2026-12-08', 'Substituição de pastilhas dianteiras'),
    (6, 'Bateria', 310.00, '2026-12-09', 'Troca de módulo da bateria'),
    (3, 'Pneu', 180.00, '2026-11-28', 'Pneu traseiro furado'),
    (2, 'Alinhamento', 140.00, '2026-12-12', 'Alinhamento e balanceamento');