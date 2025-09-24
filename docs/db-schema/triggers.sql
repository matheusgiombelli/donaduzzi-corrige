DELIMITER //

-- Trigger para validar pesos das questões
CREATE TRIGGER tr_validar_pesos_questoes
AFTER INSERT ON questoes_prova
FOR EACH ROW
BEGIN
    DECLARE peso_obj_atual DECIMAL(5,3) DEFAULT 0;
    DECLARE peso_diss_atual DECIMAL(5,3) DEFAULT 0;
    DECLARE peso_obj_prova DECIMAL(3,2);
    DECLARE peso_diss_prova DECIMAL(3,2);

    -- Buscar pesos definidos na prova
    SELECT peso_multipla_escolha, peso_dissertativa
    INTO peso_obj_prova, peso_diss_prova
    FROM provas
    WHERE id = NEW.prova_id;

    -- Calcular peso atual das questões objetivas
    SELECT COALESCE(SUM(COALESCE(qp.peso_personalizado, q.peso_individual)), 0)
    INTO peso_obj_atual
    FROM questoes_prova qp
    JOIN questao q ON q.id = qp.questao_id
    WHERE qp.prova_id = NEW.prova_id
    AND q.tipo_questao = 'multipla_escolha';

    -- Calcular peso atual das questões dissertativas
    SELECT COALESCE(SUM(COALESCE(qp.peso_personalizado, q.peso_individual)), 0)
    INTO peso_diss_atual
    FROM questoes_prova qp
    JOIN questao q ON q.id = qp.questao_id
    WHERE qp.prova_id = NEW.prova_id
    AND q.tipo_questao = 'dissertativa';

    -- Validar se os pesos não excedem o permitido
    IF peso_obj_atual > 0 AND peso_obj_prova = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Prova não permite questões objetivas (peso = 0)';
    END IF;

    IF peso_diss_atual > 0 AND peso_diss_prova = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Prova não permite questões dissertativas (peso = 0)';
    END IF;

END //

-- Trigger para validar respostas (múltipla escolha deve ter alternativa)
CREATE TRIGGER tr_validar_respostas
BEFORE INSERT ON respostas
FOR EACH ROW
BEGIN
    DECLARE tipo_questao_var ENUM('multipla_escolha', 'dissertativa');

    -- Buscar o tipo da questão
    SELECT q.tipo_questao
    INTO tipo_questao_var
    FROM questoes_prova qp
    JOIN questao q ON q.id = qp.questao_id
    WHERE qp.id = NEW.questoes_prova_id;

    -- Validar múltipla escolha: deve ter alternativa escolhida
    IF tipo_questao_var = 'multipla_escolha' AND NEW.alternativa_escolhida_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Questões de múltipla escolha devem ter uma alternativa escolhida';
    END IF;

    -- Validar dissertativa: não deve ter alternativa escolhida
    IF tipo_questao_var = 'dissertativa' AND NEW.alternativa_escolhida_id IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Questões dissertativas não devem ter alternativa escolhida';
    END IF;

END //

-- Trigger para validar respostas em UPDATE também
CREATE TRIGGER tr_validar_respostas_update
BEFORE UPDATE ON respostas
FOR EACH ROW
BEGIN
    DECLARE tipo_questao_var ENUM('multipla_escolha', 'dissertativa');

    -- Buscar o tipo da questão
    SELECT q.tipo_questao
    INTO tipo_questao_var
    FROM questoes_prova qp
    JOIN questao q ON q.id = qp.questao_id
    WHERE qp.id = NEW.questoes_prova_id;

    -- Validar múltipla escolha: deve ter alternativa escolhida
    IF tipo_questao_var = 'multipla_escolha' AND NEW.alternativa_escolhida_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Questões de múltipla escolha devem ter uma alternativa escolhida';
    END IF;

    -- Validar dissertativa: não deve ter alternativa escolhida
    IF tipo_questao_var = 'dissertativa' AND NEW.alternativa_escolhida_id IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Questões dissertativas não devem ter alternativa escolhida';
    END IF;

END //

DELIMITER ;
