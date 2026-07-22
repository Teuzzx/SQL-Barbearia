-- ============================================================
-- BARBEARIA DO BRAZ - Script de criação do banco de dados
-- ============================================================

CREATE DATABASE barbearia;

\c barbearia;

-- ============================================================
-- TABELA: CLIENTE
-- ============================================================
CREATE TABLE Cliente (
    id_cliente SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    data_cadastro DATE NOT NULL DEFAULT CURRENT_DATE
);

ALTER TABLE Cliente ADD CONSTRAINT uk_cliente_telefone UNIQUE (telefone);
ALTER TABLE Cliente ADD CONSTRAINT uk_cliente_email UNIQUE (email);

-- ============================================================
-- TABELA: BARBEIRO
-- ============================================================
CREATE TABLE Barbeiro (
    id_barbeiro SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    especialidade VARCHAR(100) NOT NULL,
    data_contratacao DATE NOT NULL DEFAULT CURRENT_DATE
);

ALTER TABLE Barbeiro ADD CONSTRAINT uk_barbeiro_telefone UNIQUE (telefone);
ALTER TABLE Barbeiro ADD CONSTRAINT uk_barbeiro_email UNIQUE (email);

-- ============================================================
-- TABELA: SERVICO
-- ============================================================
CREATE TABLE Servico (
    id_servico SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(255),
    preco DECIMAL(10, 2) NOT NULL,
    duracao_minutos INTEGER NOT NULL,
    CONSTRAINT ck_servico_preco CHECK (preco > 0),
    CONSTRAINT ck_servico_duracao CHECK (duracao_minutos > 0)
);

ALTER TABLE Servico ADD CONSTRAINT uk_servico_nome UNIQUE (nome);

-- ============================================================
-- TABELA: AGENDAMENTO
-- ============================================================
CREATE TABLE Agendamento (
    id_agendamento SERIAL PRIMARY KEY,
    id_cliente INTEGER NOT NULL,
    id_barbeiro INTEGER NOT NULL,
    id_servico INTEGER NOT NULL,
    data_hora TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'AGENDADO',
    observacoes VARCHAR(255),
    CONSTRAINT fk_agendamento_cliente FOREIGN KEY (id_cliente)
        REFERENCES Cliente (id_cliente) ON DELETE CASCADE,
    CONSTRAINT fk_agendamento_barbeiro FOREIGN KEY (id_barbeiro)
        REFERENCES Barbeiro (id_barbeiro) ON DELETE CASCADE,
    CONSTRAINT fk_agendamento_servico FOREIGN KEY (id_servico)
        REFERENCES Servico (id_servico) ON DELETE CASCADE,
    CONSTRAINT ck_agendamento_status CHECK (
        status IN ('AGENDADO', 'CONFIRMADO', 'CANCELADO', 'REALIZADO')
    )
);

-- ============================================================
-- TABELA: PAGAMENTO
-- ============================================================
CREATE TABLE Pagamento (
    id_pagamento SERIAL PRIMARY KEY,
    id_agendamento INTEGER NOT NULL,
    valor DECIMAL(10, 2) NOT NULL,
    data_pagamento DATE NOT NULL DEFAULT CURRENT_DATE,
    forma_pagamento VARCHAR(30) NOT NULL,
    status_pagamento VARCHAR(20) NOT NULL DEFAULT 'PENDENTE',
    CONSTRAINT fk_pagamento_agendamento FOREIGN KEY (id_agendamento)
        REFERENCES Agendamento (id_agendamento) ON DELETE CASCADE,
    CONSTRAINT ck_pagamento_valor CHECK (valor > 0),
    CONSTRAINT ck_pagamento_forma CHECK (
        forma_pagamento IN ('DINHEIRO', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'PIX')
    ),
    CONSTRAINT ck_pagamento_status CHECK (
        status_pagamento IN ('PENDENTE', 'PAGO', 'ESTORNADO')
    )
);

ALTER TABLE Pagamento ADD CONSTRAINT uk_pagamento_agendamento UNIQUE (id_agendamento);

-- ============================================================
-- TABELA: AVALIACAO
-- ============================================================
CREATE TABLE Avaliacao (
    id_avaliacao SERIAL PRIMARY KEY,
    id_agendamento INTEGER NOT NULL,
    id_cliente INTEGER NOT NULL,
    id_barbeiro INTEGER NOT NULL,
    nota INTEGER NOT NULL,
    comentario VARCHAR(500),
    data_avaliacao DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_avaliacao_agendamento FOREIGN KEY (id_agendamento)
        REFERENCES Agendamento (id_agendamento) ON DELETE CASCADE,
    CONSTRAINT fk_avaliacao_cliente FOREIGN KEY (id_cliente)
        REFERENCES Cliente (id_cliente) ON DELETE CASCADE,
    CONSTRAINT fk_avaliacao_barbeiro FOREIGN KEY (id_barbeiro)
        REFERENCES Barbeiro (id_barbeiro) ON DELETE CASCADE,
    CONSTRAINT ck_avaliacao_nota CHECK (nota >= 1 AND nota <= 5)
);

ALTER TABLE Avaliacao ADD CONSTRAINT uk_avaliacao_agendamento UNIQUE (id_agendamento);

-- ============================================================
-- INDICES PARA PERFORMANCE
-- ============================================================
CREATE INDEX idx_agendamento_data_hora ON Agendamento (data_hora);
CREATE INDEX idx_agendamento_id_cliente ON Agendamento (id_cliente);
CREATE INDEX idx_agendamento_id_barbeiro ON Agendamento (id_barbeiro);
CREATE INDEX idx_agendamento_status ON Agendamento (status);
CREATE INDEX idx_pagamento_id_agendamento ON Pagamento (id_agendamento);
CREATE INDEX idx_avaliacao_id_barbeiro ON Avaliacao (id_barbeiro);

-- ============================================================
-- INSERTS - BARBEIROS
-- ============================================================
INSERT INTO Barbeiro (nome, telefone, email, especialidade, data_contratacao) VALUES
('Mateus', '(86) 99999-1001', 'mateus@barbeariadobraz.com', 'Corte Degradê e Barba', '2024-01-15'),
('Deyvid', '(86) 99999-1002', 'deyvid@barbeariadobraz.com', 'Corte Clássico e Social', '2024-03-20'),
('Weslley', '(86) 99999-1003', 'weslley@barbeariadobraz.com', 'Design Capilar e Hidratação', '2024-06-01');

-- ============================================================
-- INSERTS - SERVICOS
-- ============================================================
INSERT INTO Servico (nome, descricao, preco, duracao_minutos) VALUES
('Corte Simples', 'Corte de cabelo tradicional com tesoura e máquina', 30.00, 30),
('Corte Degradê', 'Corte com efeito degradê dos lados e parte de cima', 45.00, 45),
('Barba Completa', 'Aparação e modelagem completa da barba', 25.00, 20),
('Corte + Barba', 'Combo corte de cabelo com barba completa', 50.00, 50),
('Hidratação Capilar', 'Tratamento de hidratação para cabelos', 40.00, 40),
('Corte Infantil', 'Corte de cabelo para crianças até 12 anos', 25.00, 25),
('Corte Social', 'Corte social clássico para ocasiões formais', 35.00, 35),
('Design Capilar', 'Desenho e design personalizado no cabelo', 55.00, 60),
('Barba Desenhada', 'Barba com desenho e linhas definidas', 30.00, 25),
('Corte + Hidratação', 'Combo corte de cabelo com hidratação', 60.00, 60),
('Sobrancelha', 'Design de sobrancelha masculina', 15.00, 15),
('Combo Completo', 'Corte, barba e hidratação', 70.00, 75);

-- ============================================================
-- INSERTS - CLIENTES (para teste)
-- ============================================================
INSERT INTO Cliente (nome, telefone, email, data_cadastro) VALUES
('João Silva', '(86) 99999-0001', 'joao@email.com', '2025-01-10'),
('Maria Oliveira', '(86) 99999-0002', 'maria@email.com', '2025-01-15'),
('Carlos Santos', '(86) 99999-0003', 'carlos@email.com', '2025-02-01'),
('Ana Costa', '(86) 99999-0004', 'ana@email.com', '2025-02-10'),
('Pedro Almeida', '(86) 99999-0005', 'pedro@email.com', '2025-03-05'),
('Lucas Pereira', '(86) 99999-0006', 'lucas@email.com', '2025-03-10');
