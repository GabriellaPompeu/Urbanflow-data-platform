CREATE TABLE operacional.usuarios(
	usuario_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	email VARCHAR(150) UNIQUE NOT NULL,
	cpf CHAR(11) UNIQUE NOT NULL CHECK (cpf ~ '^[0-9]{11}$'),
	data_cadastro TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE operacional.motoristas(
	motorista_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nome VARCHAR(100) NOT NULL,
	cnh CHAR(11) UNIQUE NOT NULL CHECK (cnh ~ '^[0-9]{11}$'),
	avaliacao_media NUMERIC(3, 2) NOT NULL DEFAULT 5.00 CHECK (avaliacao_media BETWEEN 0 AND 5),
	ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE operacional.veiculos(
	veiculo_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	placa_ou_codigo VARCHAR(20) UNIQUE NOT NULL,
	tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('carro', 'moto', 'bicicleta', 'patinete')),
	modelo VARCHAR(80) NOT NULL,
	ano INT NOT NULL CHECK (ano >= 2010),
	status VARCHAR(20) NOT NULL DEFAULT 'disponivel' CHECK (status IN ('disponivel', 'em_uso', 'manutencao', 'inativo'))
);

CREATE TABLE operacional.viagens(
	viagem_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	usuario_id INT NOT NULL,
	motorista_id INT,
	veiculo_id INT NOT NULL,
	origem VARCHAR(150) NOT NULL,
	destino VARCHAR(150) NOT NULL,
	inicio_em TIMESTAMPTZ NOT NULL,
	fim_em TIMESTAMPTZ CHECK (fim_em IS NULL OR fim_em >= inicio_em),
	distancia_km NUMERIC (8, 2) CHECK (distancia_km >= 0),
	status VARCHAR(20) NOT NULL DEFAULT 'concluida' CHECK (status IN ('em_andamento', 'concluida', 'cancelada')), 
	FOREIGN KEY (usuario_id) REFERENCES operacional.usuarios(usuario_id),
	FOREIGN KEY (motorista_id) REFERENCES operacional.motoristas(motorista_id),
	FOREIGN KEY (veiculo_id) REFERENCES operacional.veiculos(veiculo_id)
);

CREATE TABLE operacional.pagamentos(
	pagamento_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	viagem_id INT NOT NULL,
	valor NUMERIC(10, 2) NOT NULL CHECK (valor > 0),
	metodo VARCHAR(20) NOT NULL CHECK (metodo IN ('cartao', 'pix', 'dinheiro', 'carteira')),
	status VARCHAR(20) NOT NULL CHECK (status IN ('aprovado', 'recusado', 'pendente')),
	pago_em TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	FOREIGN KEY (viagem_id) REFERENCES operacional.viagens(viagem_id)
);

CREATE TABLE operacional.manutencoes(
	manutencao_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	veiculo_id INT NOT NULL,
	tipo_manutencao VARCHAR(50) NOT NULL,
	custo NUMERIC(10, 2) NOT NULL CHECK(custo >= 0),
	data_manutencao DATE NOT NULL,
	descricao TEXT,
	FOREIGN KEY (veiculo_id) REFERENCES operacional.veiculos(veiculo_id)
);