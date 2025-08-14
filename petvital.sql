CREATE DATABASE petvital_db;
USE petvital_db;

-- ========================
-- TABELAS PRINCIPAIS
-- ========================

-- Clientes
CREATE TABLE pv_clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL,
    celular CHAR(11),
    email VARCHAR(100),
    endereco VARCHAR(80)
);



-- Animais
CREATE TABLE pv_animais (
    id_animal INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    nome VARCHAR(25) NOT NULL,
    especie VARCHAR(25),
    raca VARCHAR(30),
    nascimento date,
    sexo ENUM('M', 'F'),
    FOREIGN KEY (id_cliente) REFERENCES pv_clientes(id_cliente)
);

-- Veterinários
CREATE TABLE pv_veterinarios (
    id_vet INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL,
    crmv CHAR(6) NOT NULL,
    especialidade VARCHAR(20),
    celular CHAR(11)
);

-- Serviços
CREATE TABLE pv_servicos (
    id_servico INT AUTO_INCREMENT PRIMARY KEY,
    nome_servico VARCHAR(25) NOT NULL,
    tipo ENUM('Banho', 'Tosa', 'Consulta', 'Vacina', 'Outro'),
    valor DECIMAL(7,2) NOT NULL
);

-- Agenda (disponibilidade)
CREATE TABLE pv_agenda (
    id_agenda INT AUTO_INCREMENT PRIMARY KEY,
    id_vet INT NOT NULL,
    data_agendamento DATE NOT NULL,
    hora TIME NOT NULL,
    status ENUM('Disponível', 'Reservado', 'Indisponível') DEFAULT 'Disponível',
    FOREIGN KEY (id_vet) REFERENCES pv_veterinarios(id_vet)
);

-- Agendamentos
CREATE TABLE pv_agendamentos (
    id_agendamento INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_animal INT NOT NULL,
    id_servico INT NOT NULL,
    id_agenda INT NOT NULL,
    observacoes TEXT,
    status ENUM('Agendado', 'Concluído', 'Cancelado') DEFAULT 'Agendado',
    FOREIGN KEY (id_cliente) REFERENCES pv_clientes(id_cliente),
    FOREIGN KEY (id_animal) REFERENCES pv_animais(id_animal),
    FOREIGN KEY (id_servico) REFERENCES pv_servicos(id_servico),
    FOREIGN KEY (id_agenda) REFERENCES pv_agenda(id_agenda)
);

-- Prontuários
CREATE TABLE pv_prontuarios (
    id_prontuario INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL,
    id_vet INT NOT NULL,
    data_prontuario DATE NOT NULL,
    descricao varchar(100),
    FOREIGN KEY (id_animal) REFERENCES pv_animais(id_animal),
    FOREIGN KEY (id_vet) REFERENCES pv_veterinarios(id_vet)
);

-- Produtos
CREATE TABLE pv_produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    categoria VARCHAR(50),
    valor DECIMAL(7,2) NOT NULL,
    quant_estoque int NOT NULL
);

-- Vendas
CREATE TABLE pv_vendas (
    id_venda INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    data_venda DATE NOT NULL,
    total DECIMAL(7,2) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES pv_clientes(id_cliente)
);

-- Itens de Venda
CREATE TABLE pv_itens_venda (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_venda INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    valor_unitario DECIMAL(7,2) NOT NULL,
    FOREIGN KEY (id_venda) REFERENCES pv_vendas(id_venda),
    FOREIGN KEY (id_produto) REFERENCES pv_produtos(id_produto)
);

-- ========================
-- TELAS ESPECÍFICAS DO APP
-- ========================

-- Chamados (Suporte)
CREATE TABLE pv_chamados (
    id_chamado INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    assunto VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    data_abertura DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Aberto', 'Em Andamento', 'Concluído') DEFAULT 'Aberto',
    FOREIGN KEY (id_cliente) REFERENCES pv_clientes(id_cliente)
);

-- Chat (Mensagens por chamado)
CREATE TABLE pv_chat (
    id_mensagem INT AUTO_INCREMENT PRIMARY KEY,
    id_chamado INT NOT NULL,
    id_remetente INT NOT NULL, -- ID do cliente ou funcionário
    tipo_remetente ENUM('Cliente', 'Veterinario', 'Atendente') NOT NULL,
    mensagem TEXT NOT NULL,
    data_envio DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_chamado) REFERENCES pv_chamados(id_chamado)
);

-- ========================
-- VIEW PARA HISTÓRICO
-- ========================
CREATE VIEW pv_historico AS
SELECT 
    agd.id_agendamento,
    c.nome AS cliente,
    an.nome AS animal,
    s.nome_servico,
    ag.data_agendamento,
    ag.hora,
    agd.status
FROM pv_agendamentos agd
JOIN pv_clientes c ON agd.id_cliente = c.id_cliente
JOIN pv_animais an ON agd.id_animal = an.id_animal
JOIN pv_servicos s ON agd.id_servico = s.id_servico
JOIN pv_agenda ag ON agd.id_agenda = ag.id_agenda
WHERE agd.status = 'Concluído';
