-- Paso 6: Procedimiento almacenado (OPCIONAL - Solo si tu versión de MySQL lo soporta)
-- Si obtienes errores, omite este paso - el sistema funciona sin procedimientos almacenados

DROP PROCEDURE IF EXISTS realizar_transferencia;

DELIMITER $$

CREATE PROCEDURE realizar_transferencia(
    IN p_cuenta_origen INT,
    IN p_cuenta_destino INT,
    IN p_monto DECIMAL(15,2),
    IN p_descripcion TEXT,
    OUT p_resultado VARCHAR(100),
    OUT p_nuevo_saldo DECIMAL(15,2)
)
BEGIN
    DECLARE v_saldo_origen DECIMAL(15,2);
    DECLARE v_limite_diario DECIMAL(15,2);
    DECLARE v_numero_transaccion VARCHAR(50);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'ERROR_TRANSACCION';
        SET p_nuevo_saldo = 0;
    END;
    
    START TRANSACTION;
    
    -- Verificar saldo suficiente
    SELECT saldo_disponible, limite_diario 
    INTO v_saldo_origen, v_limite_diario
    FROM cuentas_financieras 
    WHERE numero_cuenta = p_cuenta_origen;
    
    IF v_saldo_origen < p_monto THEN
        SET p_resultado = 'SALDO_INSUFICIENTE';
        SET p_nuevo_saldo = v_saldo_origen;
        ROLLBACK;
    ELSEIF p_monto > v_limite_diario THEN
        SET p_resultado = 'EXCEDE_LIMITE_DIARIO';
        SET p_nuevo_saldo = v_saldo_origen;
        ROLLBACK;
    ELSE
        -- Generar número de transacción único
        SET v_numero_transaccion = CONCAT('TXN', UNIX_TIMESTAMP(), FLOOR(RAND() * 1000));
        
        -- Actualizar saldo origen
        UPDATE cuentas_financieras 
        SET saldo_disponible = saldo_disponible - p_monto
        WHERE numero_cuenta = p_cuenta_origen;
        
        -- Actualizar saldo destino
        UPDATE cuentas_financieras 
        SET saldo_disponible = saldo_disponible + p_monto
        WHERE numero_cuenta = p_cuenta_destino;
        
        -- Registrar transacción
        INSERT INTO historial_transacciones 
        (numero_transaccion, cuenta_origen, cuenta_destino, tipo_operacion, monto_operacion, 
         saldo_anterior, saldo_posterior, descripcion)
        VALUES 
        (v_numero_transaccion, p_cuenta_origen, p_cuenta_destino, 'transferencia', p_monto,
         v_saldo_origen, v_saldo_origen - p_monto, p_descripcion);
        
        SET p_nuevo_saldo = v_saldo_origen - p_monto;
        SET p_resultado = 'TRANSFERENCIA_EXITOSA';
        COMMIT;
    END IF;
END$$

DELIMITER ;