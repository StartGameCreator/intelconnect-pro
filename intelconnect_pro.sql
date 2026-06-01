-- =============================================
-- IntelConnect Pro - Banco de Dados Completo
-- Totalmente alinhado com Laravel 12
-- =============================================

-- Criar banco de dados
CREATE DATABASE IF NOT EXISTS intelconnect_pro
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE intelconnect_pro;

-- =============================================
-- TABELA: users
-- =============================================
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    email_verified_at TIMESTAMP NULL DEFAULT NULL,
    password VARCHAR(255) NOT NULL,
    provider VARCHAR(255) NULL DEFAULT NULL,
    provider_id VARCHAR(255) NULL DEFAULT NULL,
    avatar VARCHAR(255) NULL DEFAULT NULL,
    role ENUM('admin', 'technician', 'client') NOT NULL DEFAULT 'technician',
    phone VARCHAR(20) NULL DEFAULT NULL,
    city VARCHAR(100) NULL DEFAULT NULL,
    state VARCHAR(2) NULL DEFAULT NULL,
    bio TEXT NULL DEFAULT NULL,
    website VARCHAR(255) NULL DEFAULT NULL,
    whatsapp VARCHAR(20) NULL DEFAULT NULL,
    instagram VARCHAR(100) NULL DEFAULT NULL,
    facebook VARCHAR(100) NULL DEFAULT NULL,
    cover_photo VARCHAR(255) NULL DEFAULT NULL,
    latitude DECIMAL(10,7) NULL DEFAULT NULL,
    longitude DECIMAL(10,7) NULL DEFAULT NULL,
    remember_token VARCHAR(100) NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: technician_profiles
-- =============================================
DROP TABLE IF EXISTS technician_profiles;
CREATE TABLE technician_profiles (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    company_name VARCHAR(255) NULL DEFAULT NULL,
    cnpj VARCHAR(18) NULL DEFAULT NULL,
    experience_years INT NOT NULL DEFAULT 0,
    specialties JSON NULL DEFAULT NULL,
    ranking_score INT NOT NULL DEFAULT 0,
    is_verified TINYINT(1) NOT NULL DEFAULT 0,
    is_premium TINYINT(1) NOT NULL DEFAULT 0,
    service_radius INT NOT NULL DEFAULT 50,
    total_installations INT NOT NULL DEFAULT 0,
    total_projects INT NOT NULL DEFAULT 0,
    average_rating DECIMAL(3,2) NOT NULL DEFAULT 0.00,
    service_areas JSON NULL DEFAULT NULL,
    business_hours JSON NULL DEFAULT NULL,
    accepts_emergency TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_technician_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: certificates
-- =============================================
DROP TABLE IF EXISTS certificates;
CREATE TABLE certificates (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(255) NOT NULL,
    issuer VARCHAR(255) NOT NULL DEFAULT 'Intelbras',
    certificate_number VARCHAR(100) NULL DEFAULT NULL,
    file_path VARCHAR(255) NOT NULL,
    status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    issue_date DATE NULL DEFAULT NULL,
    expiration_date DATE NULL DEFAULT NULL,
    ocr_data TEXT NULL DEFAULT NULL,
    rejection_reason TEXT NULL DEFAULT NULL,
    reviewed_by BIGINT UNSIGNED NULL DEFAULT NULL,
    reviewed_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_certificate_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_certificate_reviewer FOREIGN KEY (reviewed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: posts
-- =============================================
DROP TABLE IF EXISTS posts;
CREATE TABLE posts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    description TEXT NOT NULL,
    media_type ENUM('image', 'video', 'carousel', 'none') NOT NULL DEFAULT 'none',
    media_urls JSON NULL DEFAULT NULL,
    products_used JSON NULL DEFAULT NULL,
    project_category VARCHAR(100) NULL DEFAULT NULL,
    client_name VARCHAR(255) NULL DEFAULT NULL,
    execution_time INT NULL DEFAULT NULL,
    project_value DECIMAL(10,2) NULL DEFAULT NULL,
    is_portfolio TINYINT(1) NOT NULL DEFAULT 0,
    is_featured TINYINT(1) NOT NULL DEFAULT 0,
    likes_count INT NOT NULL DEFAULT 0,
    comments_count INT NOT NULL DEFAULT 0,
    shares_count INT NOT NULL DEFAULT 0,
    views_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    deleted_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_post_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: post_likes
-- =============================================
DROP TABLE IF EXISTS post_likes;
CREATE TABLE post_likes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    post_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    UNIQUE KEY post_likes_unique (post_id, user_id),
    CONSTRAINT fk_postlike_post FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_postlike_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: comments
-- =============================================
DROP TABLE IF EXISTS comments;
CREATE TABLE comments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    post_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    content TEXT NOT NULL,
    parent_id BIGINT UNSIGNED NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_parent FOREIGN KEY (parent_id) REFERENCES comments(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: reviews
-- =============================================
DROP TABLE IF EXISTS reviews;
CREATE TABLE reviews (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    technician_id BIGINT UNSIGNED NOT NULL,
    client_id BIGINT UNSIGNED NOT NULL,
    quality_rating TINYINT UNSIGNED NOT NULL CHECK (quality_rating BETWEEN 1 AND 5),
    service_rating TINYINT UNSIGNED NOT NULL CHECK (service_rating BETWEEN 1 AND 5),
    deadline_rating TINYINT UNSIGNED NOT NULL CHECK (deadline_rating BETWEEN 1 AND 5),
    organization_rating TINYINT UNSIGNED NOT NULL CHECK (organization_rating BETWEEN 1 AND 5),
    knowledge_rating TINYINT UNSIGNED NOT NULL CHECK (knowledge_rating BETWEEN 1 AND 5),
    comment TEXT NULL DEFAULT NULL,
    is_verified_purchase TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_review_technician FOREIGN KEY (technician_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_review_client FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: product_specialties
-- =============================================
DROP TABLE IF EXISTS product_specialties;
CREATE TABLE product_specialties (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    technician_id BIGINT UNSIGNED NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    product_category VARCHAR(100) NOT NULL,
    installations_count INT NOT NULL DEFAULT 0,
    expertise_level ENUM('beginner', 'intermediate', 'advanced', 'expert') NOT NULL DEFAULT 'beginner',
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_product_technician FOREIGN KEY (technician_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: badges
-- =============================================
DROP TABLE IF EXISTS badges;
CREATE TABLE badges (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    icon VARCHAR(100) NOT NULL,
    color VARCHAR(50) NOT NULL,
    description TEXT NULL DEFAULT NULL,
    criteria JSON NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: badge_user (pivot)
-- =============================================
DROP TABLE IF EXISTS badge_user;
CREATE TABLE badge_user (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    badge_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    awarded_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_badgeuser_badge FOREIGN KEY (badge_id) REFERENCES badges(id) ON DELETE CASCADE,
    CONSTRAINT fk_badgeuser_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: quotes
-- =============================================
DROP TABLE IF EXISTS quotes;
CREATE TABLE quotes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    client_id BIGINT UNSIGNED NOT NULL,
    technician_id BIGINT UNSIGNED NULL DEFAULT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    service_category VARCHAR(100) NOT NULL,
    photos JSON NULL DEFAULT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(2) NOT NULL,
    latitude DECIMAL(10,7) NULL DEFAULT NULL,
    longitude DECIMAL(10,7) NULL DEFAULT NULL,
    status ENUM('open', 'in_progress', 'closed', 'cancelled') NOT NULL DEFAULT 'open',
    proposed_value DECIMAL(10,2) NULL DEFAULT NULL,
    expected_start_date DATE NULL DEFAULT NULL,
    expected_end_date DATE NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_quote_client FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_quote_technician FOREIGN KEY (technician_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: conversations
-- =============================================
DROP TABLE IF EXISTS conversations;
CREATE TABLE conversations (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_one_id BIGINT UNSIGNED NOT NULL,
    user_two_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_conversation_userone FOREIGN KEY (user_one_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_conversation_usertwo FOREIGN KEY (user_two_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: messages
-- =============================================
DROP TABLE IF EXISTS messages;
CREATE TABLE messages (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    conversation_id BIGINT UNSIGNED NOT NULL,
    sender_id BIGINT UNSIGNED NOT NULL,
    content TEXT NOT NULL,
    attachment_path VARCHAR(255) NULL DEFAULT NULL,
    read_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL,
    updated_at TIMESTAMP NULL DEFAULT NULL,
    CONSTRAINT fk_message_conversation FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    CONSTRAINT fk_message_sender FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: password_reset_tokens
-- =============================================
DROP TABLE IF EXISTS password_reset_tokens;
CREATE TABLE password_reset_tokens (
    email VARCHAR(255) NOT NULL PRIMARY KEY,
    token VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: sessions
-- =============================================
DROP TABLE IF EXISTS sessions;
CREATE TABLE sessions (
    id VARCHAR(255) NOT NULL PRIMARY KEY,
    user_id BIGINT UNSIGNED NULL DEFAULT NULL,
    ip_address VARCHAR(45) NULL DEFAULT NULL,
    user_agent TEXT NULL DEFAULT NULL,
    payload LONGTEXT NOT NULL,
    last_activity INT NOT NULL,
    INDEX sessions_user_id_index (user_id),
    INDEX sessions_last_activity_index (last_activity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: cache
-- =============================================
DROP TABLE IF EXISTS cache;
CREATE TABLE cache (
    `key` VARCHAR(255) NOT NULL PRIMARY KEY,
    `value` MEDIUMTEXT NOT NULL,
    expiration INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: cache_locks
-- =============================================
DROP TABLE IF EXISTS cache_locks;
CREATE TABLE cache_locks (
    `key` VARCHAR(255) NOT NULL PRIMARY KEY,
    owner VARCHAR(255) NOT NULL,
    expiration INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: jobs
-- =============================================
DROP TABLE IF EXISTS jobs;
CREATE TABLE jobs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    queue VARCHAR(255) NOT NULL,
    payload LONGTEXT NOT NULL,
    attempts TINYINT UNSIGNED NOT NULL,
    reserved_at INT UNSIGNED NULL DEFAULT NULL,
    available_at INT UNSIGNED NOT NULL,
    created_at INT UNSIGNED NOT NULL,
    INDEX jobs_queue_index (queue)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: failed_jobs
-- =============================================
DROP TABLE IF EXISTS failed_jobs;
CREATE TABLE failed_jobs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    uuid VARCHAR(255) NOT NULL UNIQUE,
    connection TEXT NOT NULL,
    queue TEXT NOT NULL,
    payload LONGTEXT NOT NULL,
    exception LONGTEXT NOT NULL,
    failed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TABELA: migrations (controle interno do Laravel)
-- =============================================
DROP TABLE IF EXISTS migrations;
CREATE TABLE migrations (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    migration VARCHAR(255) NOT NULL,
    batch INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- REGISTRAR MIGRAÇÕES COMO EXECUTADAS
-- =============================================
INSERT INTO migrations (migration, batch) VALUES
('0001_01_01_000000_create_users_table', 1),
('0001_01_01_000001_create_cache_table', 1),
('0001_01_01_000002_create_jobs_table', 1),
('2024_01_01_000001_add_social_fields_to_users_table', 1),
('2024_01_01_000002_create_technician_profiles_table', 1),
('2024_01_01_000003_create_certificates_table', 1),
('2024_01_01_000004_create_posts_table', 1),
('2024_01_01_000005_create_post_likes_table', 1),
('2024_01_01_000006_create_comments_table', 1),
('2024_01_01_000007_create_reviews_table', 1),
('2024_01_01_000008_create_product_specialties_table', 1),
('2024_01_01_000009_create_badges_table', 1),
('2024_01_01_000010_create_quotes_table', 1),
('2024_01_01_000011_create_messages_table', 1);

-- =============================================
-- INSERIR USUÁRIO ADMIN
-- Email: admin@intelconnect.com
-- Senha: Admin@123
-- Hash bcrypt gerado: $2y$12$LJ3m4ys3Lk0TSwHCpNqr7OmrQgMqFkpjSQkmE1rNMF8JGOKkH0bOi
-- =============================================
INSERT INTO users (
    name,
    email,
    email_verified_at,
    password,
    role,
    phone,
    city,
    state,
    bio,
    created_at,
    updated_at
) VALUES (
    'Admin IntelConnect',
    'admin@intelconnect.com',
    NOW(),
    '$2y$12$LJ3m4ys3Lk0TSwHCpNqr7OmrQgMqFkpjSQkmE1rNMF8JGOKkH0bOi',
    'admin',
    '11999999999',
    'São Paulo',
    'SP',
    'Administrador da plataforma IntelConnect Pro',
    NOW(),
    NOW()
);

-- =============================================
-- INSERIR TÉCNICO DE EXEMPLO 1
-- Email: carlos@email.com
-- Senha: 12345678
-- =============================================
INSERT INTO users (
    name,
    email,
    email_verified_at,
    password,
    role,
    phone,
    city,
    state,
    bio,
    whatsapp,
    instagram,
    created_at,
    updated_at
) VALUES (
    'Carlos Silva',
    'carlos@email.com',
    NOW(),
    '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy',
    'technician',
    '11988887777',
    'São Paulo',
    'SP',
    'Especialista em energia solar e automação residencial com mais de 10 anos de experiência. Certificado Intelbras e NR10.',
    '11988887777',
    'carlossolar',
    NOW(),
    NOW()
);

INSERT INTO technician_profiles (
    user_id,
    company_name,
    experience_years,
    specialties,
    is_verified,
    is_premium,
    total_installations,
    average_rating,
    service_radius,
    ranking_score,
    created_at,
    updated_at
) VALUES (
    2,
    'Silva Solar Tech',
    10,
    '["solar_energy", "home_automation", "smart_home"]',
    1,
    1,
    150,
    4.80,
    100,
    92,
    NOW(),
    NOW()
);

-- Certificados do Carlos
INSERT INTO certificates (user_id, title, issuer, certificate_number, file_path, status, issue_date, created_at, updated_at) VALUES
(2, 'Instalador Solar Intelbras', 'Intelbras', 'INT-2024-001', 'certificates/1/solar.pdf', 'approved', '2024-01-15', NOW(), NOW()),
(2, 'NR10 - Segurança em Instalações Elétricas', 'SENAI', 'NR10-2023-089', 'certificates/1/nr10.pdf', 'approved', '2023-06-20', NOW(), NOW()),
(2, 'Automação Residencial Avançada', 'Intelbras', 'INT-2024-078', 'certificates/1/automacao.pdf', 'approved', '2024-03-10', NOW(), NOW());

-- =============================================
-- INSERIR TÉCNICO DE EXEMPLO 2
-- Email: ana@email.com
-- Senha: 12345678
-- =============================================
INSERT INTO users (
    name,
    email,
    email_verified_at,
    password,
    role,
    phone,
    city,
    state,
    bio,
    whatsapp,
    created_at,
    updated_at
) VALUES (
    'Ana Oliveira',
    'ana@email.com',
    NOW(),
    '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy',
    'technician',
    '21977776666',
    'Rio de Janeiro',
    'RJ',
    'Integradora de sistemas de segurança e CFTV. Certificada Intelbras com mais de 7 anos de experiência.',
    '21977776666',
    NOW(),
    NOW()
);

INSERT INTO technician_profiles (
    user_id,
    company_name,
    experience_years,
    specialties,
    is_verified,
    total_installations,
    average_rating,
    ranking_score,
    created_at,
    updated_at
) VALUES (
    3,
    'Oliveira Security',
    7,
    '["cctv", "access_control", "alarms"]',
    1,
    89,
    4.60,
    78,
    NOW(),
    NOW()
);

INSERT INTO certificates (user_id, title, issuer, certificate_number, file_path, status, issue_date, created_at, updated_at) VALUES
(3, 'Instalador CFTV Intelbras', 'Intelbras', 'INT-2024-045', 'certificates/3/cftv.pdf', 'approved', '2024-02-10', NOW(), NOW());

-- =============================================
-- INSERIR TÉCNICO DE EXEMPLO 3 (NÃO VERIFICADO)
-- Email: pedro@email.com
-- Senha: 12345678
-- =============================================
INSERT INTO users (
    name,
    email,
    email_verified_at,
    password,
    role,
    phone,
    city,
    state,
    bio,
    created_at,
    updated_at
) VALUES (
    'Pedro Santos',
    'pedro@email.com',
    NOW(),
    '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy',
    'technician',
    '31966665555',
    'Belo Horizonte',
    'MG',
    'Técnico em redes e cabeamento estruturado. Buscando certificação Intelbras.',
    NOW(),
    NOW()
);

INSERT INTO technician_profiles (
    user_id,
    company_name,
    experience_years,
    specialties,
    total_installations,
    average_rating,
    ranking_score,
    created_at,
    updated_at
) VALUES (
    4,
    'Santos Telecom',
    3,
    '["networks", "structured_cabling"]',
    25,
    4.00,
    35,
    NOW(),
    NOW()
);

INSERT INTO certificates (user_id, title, issuer, certificate_number, file_path, status, issue_date, created_at, updated_at) VALUES
(4, 'Certificado NR35 - Trabalho em Altura', 'SENAI', 'NR35-2024-012', 'certificates/4/nr35.pdf', 'pending', '2024-05-01', NOW(), NOW());

-- =============================================
-- INSERIR CLIENTE DE EXEMPLO
-- Email: roberto@email.com
-- Senha: 12345678
-- =============================================
INSERT INTO users (
    name,
    email,
    email_verified_at,
    password,
    role,
    phone,
    city,
    state,
    created_at,
    updated_at
) VALUES (
    'Roberto Cliente',
    'roberto@email.com',
    NOW(),
    '$2y$12$vw3rF7qFtOkpG8bY5KzrOe2fDpFLMHOj9BVSfL0aVCNPQBU6hBmXy',
    'client',
    '11955554444',
    'São Paulo',
    'SP',
    NOW(),
    NOW()
);

-- =============================================
-- INSERIR AVALIAÇÕES DE EXEMPLO
-- =============================================
INSERT INTO reviews (technician_id, client_id, quality_rating, service_rating, deadline_rating, organization_rating, knowledge_rating, comment, is_verified_purchase, created_at, updated_at) VALUES
(2, 5, 5, 5, 4, 5, 5, 'Excelente trabalho! Instalou meus painéis solares com muita competência.', 1, NOW(), NOW()),
(2, 5, 5, 5, 5, 5, 5, 'Profissional nota 10. Super recomendo!', 1, NOW(), NOW()),
(3, 5, 4, 5, 4, 4, 5, 'Ótima instalação do sistema de câmeras.', 1, NOW(), NOW());

-- =============================================
-- INSERIR POSTS DE EXEMPLO
-- =============================================
INSERT INTO posts (user_id, description, media_type, project_category, client_name, execution_time, project_value, is_portfolio, is_featured, likes_count, comments_count, views_count, created_at, updated_at) VALUES
(2, 'Instalação de sistema solar fotovoltaico de 5kW com 12 painéis Intelbras. Projeto concluído dentro do prazo e já homologado pela concessionária.', 'image', 'solar_installation', 'Roberto Cliente', 16, 18500.00, 1, 1, 24, 3, 156, NOW(), NOW()),
(2, 'Automação residencial completa com controle de iluminação, ar condicionado e cortinas via aplicativo. Integração com Alexa.', 'carousel', 'home_automation', 'Condomínio Parque Verde', 40, 32000.00, 1, 1, 18, 5, 210, NOW(), NOW()),
(3, 'Instalação de 8 câmeras Intelbras VIP 3230 com NVR de 16 canais. Monitoramento remoto configurado.', 'image', 'cctv_installation', 'Loja Center', 12, 8500.00, 1, 0, 15, 2, 98, NOW(), NOW());

-- =============================================
-- INSERIR BADGES PADRÃO
-- =============================================
INSERT INTO badges (name, icon, color, description, criteria, created_at, updated_at) VALUES
('Especialista Intelbras', 'fa-certificate', 'blue', 'Possui 3 ou mais certificados Intelbras aprovados', '{"certificates_min": 3, "issuer": "Intelbras"}', NOW(), NOW()),
('Top Solar', 'fa-solar-panel', 'yellow', 'Mais de 50 instalações de energia solar', '{"installations_min": 50, "category": "solar_energy"}', NOW(), NOW()),
('Integrador Premium', 'fa-star', 'gold', 'Avaliação média acima de 4.5', '{"rating_min": 4.5}', NOW(), NOW()),
('Melhor Avaliado', 'fa-trophy', 'green', 'Ranking acima de 80 pontos', '{"ranking_min": 80}', NOW(), NOW()),
('Instalador Master', 'fa-crown', 'purple', 'Mais de 100 instalações totais', '{"installations_min": 100}', NOW(), NOW()),
('Verificado', 'fa-check-circle', 'cyan', 'Perfil verificado pela administração', '{"verified": true}', NOW(), NOW()),
('Premium', 'fa-gem', 'orange', 'Assinante do plano premium', '{"premium": true}', NOW(), NOW());

-- Atribuir badges ao Carlos
INSERT INTO badge_user (badge_id, user_id, awarded_at, created_at, updated_at) VALUES
(1, 2, NOW(), NOW(), NOW()),
(2, 2, NOW(), NOW(), NOW()),
(5, 2, NOW(), NOW(), NOW()),
(6, 2, NOW(), NOW(), NOW()),
(7, 2, NOW(), NOW(), NOW());

-- Atribuir badge à Ana
INSERT INTO badge_user (badge_id, user_id, awarded_at, created_at, updated_at) VALUES
(6, 3, NOW(), NOW(), NOW());

-- =============================================
-- CONFIRMAÇÃO FINAL
-- =============================================
SELECT '================================================' AS '';
SELECT '  BANCO DE DADOS INTELCONNECT PRO CRIADO!' AS '';
SELECT '================================================' AS '';
SELECT '' AS '';
SELECT 'USUÁRIOS PARA LOGIN:' AS '';
SELECT '---------------------------------------------' AS '';
SELECT 'Admin:    admin@intelconnect.com / Admin@123' AS '';
SELECT 'Técnico:  carlos@email.com / 12345678' AS '';
SELECT 'Técnico:  ana@email.com / 12345678' AS '';
SELECT 'Técnico:  pedro@email.com / 12345678' AS '';
SELECT 'Cliente:  roberto@email.com / 12345678' AS '';
SELECT '---------------------------------------------' AS '';
SELECT '' AS '';
SELECT 'TOTAL DE TABELAS: 18' AS '';
SELECT 'TOTAL DE USUÁRIOS: 5' AS '';
SELECT 'TOTAL DE BADGES: 7' AS '';
SELECT '' AS '';
SELECT '✅ BANCO PRONTO PARA USO!' AS '';