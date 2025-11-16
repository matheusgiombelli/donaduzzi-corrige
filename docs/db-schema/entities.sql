-- Tabela de usuários (professores, coordenadores)
CREATE TABLE usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha VARCHAR(60) NOT NULL,
    tipo_usuario ENUM('professor', 'coordenador') NOT NULL,
    ativo BOOLEAN DEFAULT TRUE
);

-- Tabela de disciplinas
CREATE TABLE disciplinas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    usuario_id INT NOT NULL,
    ativo BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);

-- Tabela de turmas
CREATE TABLE turmas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(20) NOT NULL,
    ano INT NOT NULL DEFAULT (YEAR(CURRENT_DATE)),
    semestre TINYINT DEFAULT 1 CHECK (semestre IN (1, 2)),
    disciplina_id INT NOT NULL,
    ativo BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (disciplina_id) REFERENCES disciplinas(id) ON DELETE CASCADE
);

-- Tabela de provas
CREATE TABLE provas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    valor_total DECIMAL(4,2) NOT NULL DEFAULT 10.00,           -- valor total da prova (ex: 10.0 pontos)
    peso_multipla_escolha DECIMAL(3,2) NOT NULL DEFAULT 0.40,  -- 40% para múltipla escolha
    peso_dissertativa DECIMAL(3,2) NOT NULL DEFAULT 0.60,      -- 60% para dissertativa
    data_aplicacao DATE,
    grupo_prova_id VARCHAR(36),                                -- UUID para agrupar variações da mesma prova
    variacao_numero INT NOT NULL DEFAULT 1,                    -- número da variação (1, 2, 3...)

    -- Validação melhorada para pesos (considerando precisão decimal)
    CHECK (ABS(peso_multipla_escolha + peso_dissertativa - 1.000) < 0.001),
    CHECK (peso_multipla_escolha >= 0 AND peso_multipla_escolha <= 1),
    CHECK (peso_dissertativa >= 0 AND peso_dissertativa <= 1)
);

-- Tabela de questões
CREATE TABLE questao (
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo TEXT NOT NULL,
    enunciado TEXT NOT NULL,
    imagem_url VARCHAR(500),
    disciplina_id INT NOT NULL,
    tipo_questao ENUM('multipla_escolha', 'dissertativa') NOT NULL DEFAULT 'multipla_escolha',
    nivel_peso ENUM('baixo', 'medio', 'alto') NOT NULL DEFAULT 'baixo',

    FOREIGN KEY (disciplina_id) REFERENCES disciplinas(id) ON DELETE CASCADE
);

-- Tabela de alternativas para questões de múltipla escolha
CREATE TABLE alternativa (
    id INT PRIMARY KEY AUTO_INCREMENT,
    texto TEXT NOT NULL
);

-- Tabela para relacionar provas com turmas
CREATE TABLE provas_turma (
    id INT PRIMARY KEY AUTO_INCREMENT,
    prova_id INT NOT NULL,
    turma_id INT NOT NULL,

    FOREIGN KEY (prova_id) REFERENCES provas(id) ON DELETE CASCADE,
    FOREIGN KEY (turma_id) REFERENCES turmas(id) ON DELETE CASCADE,

    UNIQUE KEY unique_prova_turma (prova_id, turma_id)
);

-- Tabela para questões de prova
CREATE TABLE questoes_prova (
    id INT PRIMARY KEY AUTO_INCREMENT,
    prova_id INT NOT NULL,
    questao_id INT NOT NULL,
    ordem_questao TINYINT NOT NULL,
    nivel_peso_personalizado ENUM('baixo', 'medio', 'alto') DEFAULT NULL, -- permite sobrescrever o nível da questão original

    FOREIGN KEY (prova_id) REFERENCES provas(id) ON DELETE CASCADE,
    FOREIGN KEY (questao_id) REFERENCES questao(id) ON DELETE RESTRICT,

    UNIQUE KEY unique_questao_ordem (prova_id, ordem_questao),
    UNIQUE KEY unique_questao_prova (prova_id, questao_id)

    CHECK ('ordem_questao > 0' IS NULL)
);

-- Tabela para alternativas de questão objetiva
-- Vincula alternativas diretamente às questões
CREATE TABLE alternativas_questao (
    id INT PRIMARY KEY AUTO_INCREMENT,
    questao_id INT NOT NULL,
    alternativa_id INT NOT NULL,
    ordem SMALLINT NOT NULL,                                   -- ordem padrão da alternativa (A=1, B=2, C=3, D=4, E=5)
    correta BOOLEAN DEFAULT FALSE,

    FOREIGN KEY (questao_id) REFERENCES questao(id) ON DELETE CASCADE,
    FOREIGN KEY (alternativa_id) REFERENCES alternativa(id) ON DELETE CASCADE,

    UNIQUE KEY unique_questao_alternativa (questao_id, alternativa_id),
    UNIQUE KEY unique_questao_alternativa_ordem (questao_id, ordem),

    CHECK (ordem >= 1 AND ordem <= 5)
);

-- Tabela para ordem embaralhada de alternativas por prova
-- Permite que cada variação de prova tenha suas próprias alternativas embaralhadas
-- mantendo a referência de qual alternativa é a correta
CREATE TABLE alternativas_prova (
    id INT PRIMARY KEY AUTO_INCREMENT,
    prova_id INT NOT NULL,
    questao_id INT NOT NULL,
    alternativa_id INT NOT NULL,
    ordem_embaralhada SMALLINT NOT NULL,                       -- ordem específica desta alternativa nesta prova

    FOREIGN KEY (prova_id) REFERENCES provas(id) ON DELETE CASCADE,
    FOREIGN KEY (questao_id) REFERENCES questao(id) ON DELETE CASCADE,
    FOREIGN KEY (alternativa_id) REFERENCES alternativa(id) ON DELETE CASCADE,

    UNIQUE KEY unique_prova_questao_alternativa (prova_id, questao_id, alternativa_id),
    UNIQUE KEY unique_prova_questao_ordem (prova_id, questao_id, ordem_embaralhada),

    CHECK (ordem_embaralhada >= 1 AND ordem_embaralhada <= 5)
);

-- Tabela para respostas
CREATE TABLE respostas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    matricula_aluno VARCHAR(8), -- tirar talvez
    prova_id INT NOT NULL,
    questoes_prova_id INT NOT NULL,
    alternativa_escolhida_id INT NULL,
    nota_questao DECIMAL(4,2) DEFAULT 0,
    acertou BOOLEAN DEFAULT FALSE,

    FOREIGN KEY (prova_id) REFERENCES provas(id),
    FOREIGN KEY (questoes_prova_id) REFERENCES questoes_prova(id) ON DELETE RESTRICT,
    FOREIGN KEY (alternativa_escolhida_id) REFERENCES alternativa(id) ON DELETE SET NULL,

    UNIQUE KEY unique_resposta_aluno_questao (matricula_aluno, questoes_prova_id),

    CHECK (nota_questao >= 0)
);