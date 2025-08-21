CREATE DATABASE petvital_db;
USE petvital_db;

CREATE TABLE pv_enderecos (
    id_endereco INT AUTO_INCREMENT PRIMARY KEY,
    rua VARCHAR(60),
    numero VARCHAR(10),
    complemento VARCHAR(30),
    bairro VARCHAR(40),
    cidade VARCHAR(40),
    estado CHAR(2),
    cep CHAR(8)
);


CREATE TABLE pv_clientes (
    cpf CHAR(11) PRIMARY KEY,
    nome VARCHAR(60) NOT NULL,
    celular CHAR(11),
    email VARCHAR(80),
    login VARCHAR(30) NOT NULL UNIQUE,
    senha VARCHAR(100) NOT NULL,
    id_endereco INT,
    FOREIGN KEY (id_endereco) REFERENCES pv_enderecos(id_endereco)
);

CREATE INDEX idx_login_cliente ON pv_clientes (login);


CREATE TABLE pv_animais (
    id_animal INT AUTO_INCREMENT PRIMARY KEY,
    cpf_cliente CHAR(11) NOT NULL,
    nome VARCHAR(25) NOT NULL,
    especie VARCHAR(20),
    raca VARCHAR(25),
    nascimento DATE,
    sexo ENUM('M', 'F'),
    FOREIGN KEY (cpf_cliente) REFERENCES pv_clientes(cpf)
);

CREATE TABLE pv_veterinarios (
    id_vet INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL,
    crmv CHAR(6) NOT NULL,
    especialidade VARCHAR(30),
    celular CHAR(11),
    login VARCHAR(30) NOT NULL UNIQUE,
    senha VARCHAR(100) NOT NULL
);


CREATE TABLE pv_servicos (
    id_servico INT AUTO_INCREMENT PRIMARY KEY,
    nome_servico VARCHAR(40) NOT NULL,
    tipo ENUM('Banho', 'Tosa', 'Consulta', 'Vacina', 'Outro'),
    valor DECIMAL(7,2) NOT NULL
);


CREATE TABLE pv_agenda (
    id_agenda INT AUTO_INCREMENT PRIMARY KEY,
    id_vet INT NOT NULL,
    data_agendamento DATE NOT NULL,
    hora TIME NOT NULL,
    status ENUM('Disponível', 'Reservado', 'Indisponível') DEFAULT 'Disponível',
    FOREIGN KEY (id_vet) REFERENCES pv_veterinarios(id_vet)
);


CREATE TABLE pv_agendamentos (
    id_agendamento INT AUTO_INCREMENT PRIMARY KEY,
    cpf_cliente CHAR(11) NOT NULL,
    id_animal INT NOT NULL,
    id_servico INT NOT NULL,
    id_agenda INT NOT NULL,
    observacoes TEXT,
    status ENUM('Agendado', 'Concluído', 'Cancelado') DEFAULT 'Agendado',
    FOREIGN KEY (cpf_cliente) REFERENCES pv_clientes(cpf),
    FOREIGN KEY (id_animal) REFERENCES pv_animais(id_animal),
    FOREIGN KEY (id_servico) REFERENCES pv_servicos(id_servico),
    FOREIGN KEY (id_agenda) REFERENCES pv_agenda(id_agenda)
);


CREATE TABLE pv_prontuarios (
    id_prontuario INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL,
    id_vet INT NOT NULL,
    data_prontuario DATE NOT NULL,
    descricao VARCHAR(200),
    FOREIGN KEY (id_animal) REFERENCES pv_animais(id_animal),
    FOREIGN KEY (id_vet) REFERENCES pv_veterinarios(id_vet)
);


CREATE TABLE pv_chamados (
    id_chamado INT AUTO_INCREMENT PRIMARY KEY,
    cpf_cliente CHAR(11) NOT NULL,
    assunto VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    data_abertura DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Aberto', 'Em Andamento', 'Concluído') DEFAULT 'Aberto',
    FOREIGN KEY (cpf_cliente) REFERENCES pv_clientes(cpf)
);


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
JOIN pv_clientes c ON agd.cpf_cliente = c.cpf
JOIN pv_animais an ON agd.id_animal = an.id_animal
JOIN pv_servicos s ON agd.id_servico = s.id_servico
JOIN pv_agenda ag ON agd.id_agenda = ag.id_agenda
WHERE agd.status = 'Concluído';




-- Endereço
INSERT INTO pv_enderecos (rua, numero, bairro, cidade, estado, cep)
VALUES ('Rua das Palmeiras', '45', 'Jardim Bela Vista', 'Campinas', 'SP', '13015020');

-- Cliente
INSERT INTO pv_clientes (cpf, nome, celular, email, login, senha, id_endereco)
VALUES ('12345678901', 'Maria Oliveira', '11988887777', 'maria@email.com', 'mariaoliveira', 'senha_hash_aqui', 1);

-- Serviço
INSERT INTO pv_servicos (nome_servico, tipo, valor)
VALUES ('Tosa Higiênica', 'Tosa', 45.00);


-- Veterinário
INSERT INTO pv_veterinarios (nome, crmv, especialidade, celular, login, senha)
VALUES ('Dr. Pedro Souza', '123456', 'Clínico Geral', '11999998888', 'drpedro', 'senha_hash_aqui');

