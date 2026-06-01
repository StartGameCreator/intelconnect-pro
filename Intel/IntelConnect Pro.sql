-- =============================================
-- IntelConnect Pro - Banco de Dados Completo v2
-- =============================================

CREATE DATABASE IF NOT EXISTS intelconnect_pro
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE intelconnect_pro;

-- Tabela de usuários
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    email_verified_at TIMESTAMP NULL DEFAULT NULL,
    password VARCHAR(255) NOT NULL,
    provider VARCHAR(255) NULL,
    provider_id VARCHAR(255) NULL,
    avatar VARCHAR(255) NULL,
    role ENUM('admin','technician','client') DEFAULT 'technician',
    phone VARCHAR(20) NULL,
    city VARCHAR(100) NULL,
    state VARCHAR(2) NULL,
    bio TEXT NULL,
    website VARCHAR(255) NULL,
    whatsapp VARCHAR(20) NULL,
    instagram VARCHAR(100) NULL,
    facebook VARCHAR(100) NULL,
    cover_photo VARCHAR(255) NULL,
    latitude DECIMAL(10,7) NULL,
    longitude DECIMAL(10,7) NULL,
    remember_token VARCHAR(100) NULL,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Perfil do técnico
DROP TABLE IF EXISTS technician_profiles;
CREATE TABLE technician_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    company_name VARCHAR(255) NULL,
    cnpj VARCHAR(18) NULL,
    experience_years INT DEFAULT 0,
    specialties JSON NULL,
    ranking_score INT DEFAULT 0,
    is_verified TINYINT(1) DEFAULT 0,
    is_premium TINYINT(1) DEFAULT 0,
    service_radius INT DEFAULT 50,
    total_installations INT DEFAULT 0,
    total_projects INT DEFAULT 0,
    average_rating DECIMAL(3,2) DEFAULT 0.00,
    service_areas JSON NULL,
    business_hours JSON NULL,
    accepts_emergency TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Certificados
DROP TABLE IF EXISTS certificates;
CREATE TABLE certificates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    issuer VARCHAR(255) DEFAULT 'Intelbras',
    certificate_number VARCHAR(100) NULL,
    file_path VARCHAR(255) NOT NULL,
    status ENUM('pending','approved','rejected') DEFAULT 'pending',
    issue_date DATE NULL,
    expiration_date DATE NULL,
    ocr_data TEXT NULL,
    rejection_reason TEXT NULL,
    reviewed_by INT NULL,
    reviewed_at TIMESTAMP NULL,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (reviewed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Demandas / Ordens de Serviço
DROP TABLE IF EXISTS demandas;
CREATE TABLE demandas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    tecnico_id INT NULL,
    titulo VARCHAR(200) NOT NULL,
    descricao TEXT,
    categoria VARCHAR(100),
    endereco VARCHAR(300),
    cidade VARCHAR(100),
    estado VARCHAR(2),
    valor_oferecido DECIMAL(10,2),
    valor_contraproposta DECIMAL(10,2) NULL,
    status ENUM('pendente','encaminhada','checkin','em_andamento','concluida','cancelada') DEFAULT 'pendente',
    data_solicitacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_checkin DATETIME NULL,
    data_conclusao DATETIME NULL,
    FOREIGN KEY (cliente_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (tecnico_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Mídias do serviço
DROP TABLE IF EXISTS midias_servico;
CREATE TABLE midias_servico (
    id INT AUTO_INCREMENT PRIMARY KEY,
    demanda_id INT NOT NULL,
    tipo ENUM('foto','video') NOT NULL,
    arquivo VARCHAR(300) NOT NULL,
    legenda VARCHAR(200) NULL,
    data_upload DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (demanda_id) REFERENCES demandas(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Relatório de Atendimento Técnico
DROP TABLE IF EXISTS relatorios;
CREATE TABLE relatorios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    demanda_id INT NOT NULL,
    tecnico_id INT NOT NULL,
    descricao_servico TEXT NOT NULL,
    materiais_utilizados TEXT,
    observacoes TEXT,
    assinatura_cliente VARCHAR(300) NOT NULL,
    data_finalizacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (demanda_id) REFERENCES demandas(id) ON DELETE CASCADE,
    FOREIGN KEY (tecnico_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Histórico de status
DROP TABLE IF EXISTS historico_status;
CREATE TABLE historico_status (
    id INT AUTO_INCREMENT PRIMARY KEY,
    demanda_id INT NOT NULL,
    status VARCHAR(50),
    data_registro DATETIME DEFAULT CURRENT_TIMESTAMP,
    usuario_id INT,
    FOREIGN KEY (demanda_id) REFERENCES demandas(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Contrapropostas
DROP TABLE IF EXISTS contrapropostas;
CREATE TABLE contrapropostas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    demanda_id INT NOT NULL,
    tecnico_id INT NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    justificativa TEXT,
    aceita TINYINT(1) DEFAULT 0,
    data_envio DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (demanda_id) REFERENCES demandas(id) ON DELETE CASCADE,
    FOREIGN KEY (tecnico_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Avaliações
DROP TABLE IF EXISTS reviews;
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    technician_id INT NOT NULL,
    client_id INT NOT NULL,
    quality_rating TINYINT NOT NULL,
    service_rating TINYINT NOT NULL,
    deadline_rating TINYINT NOT NULL,
    organization_rating TINYINT NOT NULL,
    knowledge_rating TINYINT NOT NULL,
    comment TEXT NULL,
    is_verified_purchase TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (technician_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- DADOS DE TESTE
INSERT INTO users (name, email, password, role, city, state, created_at, updated_at) VALUES
('Admin IntelConnect', 'admin@intelconnect.com', '$2y$12$LJ3m4ys3Lk0TSwHCpNqr7OmrQgMqFkpjSQkmE1rNMF8JGOKkH0bOi', 'admin', 'São Paulo', 'SP', NOW(), NOW()),
('Carlos Silva', 'carlos@email.com', '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy', 'technician', 'São Paulo', 'SP', NOW(), NOW()),
('Ana Oliveira', 'ana@email.com', '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy', 'technician', 'Rio de Janeiro', 'RJ', NOW(), NOW()),
('Pedro Santos', 'pedro@email.com', '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy', 'technician', 'Belo Horizonte', 'MG', NOW(), NOW()),
('Roberto Cliente', 'roberto@email.com', '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy', 'client', 'São Paulo', 'SP', NOW(), NOW());

INSERT INTO technician_profiles (user_id, company_name, experience_years, specialties, is_verified, is_premium, total_installations, average_rating, ranking_score) VALUES
(2, 'Silva Solar Tech', 10, '["solar_energy","home_automation","smart_home"]', 1, 1, 150, 4.80, 92),
(3, 'Oliveira Security', 7, '["cctv","access_control","alarms"]', 1, 0, 89, 4.60, 78),
(4, 'Santos Telecom', 3, '["networks","structured_cabling"]', 0, 0, 25, 4.00, 35);