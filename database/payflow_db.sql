-- PayFlow System Database Schema
-- Sistema de Transferencias Financieras
-- Creación de base de datos y tablas

-- Eliminar base de datos si existe
DROP DATABASE IF EXISTS payflow_db;

-- Crear base de datos
CREATE DATABASE payflow_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- Usar la base de datos
USE payflow_db;

-- Tabla de usuarios (información personal y credenciales)
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_cuenta INT UNIQUE NOT NULL,
    nombre_completo VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    telefono VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('activo', 'inactivo', 'bloqueado') DEFAULT 'activo',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Tabla de cuentas financieras
CREATE TABLE cuentas_financieras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_cuenta INT UNIQUE NOT NULL,
    tipo_cuenta ENUM('ahorro', 'corriente', 'empresarial') DEFAULT 'ahorro',
    saldo_disponible DECIMAL(15,2) DEFAULT 0.00,
    limite_diario DECIMAL(15,2) DEFAULT 5000.00,
    estado_cuenta ENUM('activa', 'suspendida', 'cerrada') DEFAULT 'activa',
    fecha_apertura TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (numero_cuenta) REFERENCES usuarios(numero_cuenta) ON DELETE CASCADE
);

-- Tabla de historial de transacciones
CREATE TABLE historial_transacciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_transaccion VARCHAR(50) UNIQUE NOT NULL,
    cuenta_origen INT NOT NULL,
    cuenta_destino INT,
    tipo_operacion ENUM('transferencia', 'retiro', 'deposito', 'consulta') NOT NULL,
    monto_operacion DECIMAL(15,2) NOT NULL,
    saldo_anterior DECIMAL(15,2) NOT NULL,
    saldo_posterior DECIMAL(15,2) NOT NULL,
    descripcion TEXT,
    estado_transaccion ENUM('completada', 'pendiente', 'fallida', 'cancelada') DEFAULT 'completada',
    fecha_transaccion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_origen VARCHAR(45),
    FOREIGN KEY (cuenta_origen) REFERENCES usuarios(numero_cuenta),
    FOREIGN KEY (cuenta_destino) REFERENCES usuarios(numero_cuenta),
    INDEX idx_cuenta_origen (cuenta_origen),
    INDEX idx_fecha (fecha_transaccion),
    INDEX idx_tipo (tipo_operacion)
);

-- Tabla de sesiones de usuario (para seguridad y auditoría)
CREATE TABLE sesiones_usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_cuenta INT NOT NULL,
    token_sesion VARCHAR(255) UNIQUE NOT NULL,
    ip_acceso VARCHAR(45),
    user_agent TEXT,
    fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_ultimo_acceso TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    fecha_expiracion TIMESTAMP,
    estado_sesion ENUM('activa', 'expirada', 'cerrada') DEFAULT 'activa',
    FOREIGN KEY (numero_cuenta) REFERENCES usuarios(numero_cuenta) ON DELETE CASCADE
);

-- Insertar datos de prueba
INSERT INTO usuarios (numero_cuenta, nombre_completo, email, telefono, password_hash) VALUES
(100001, 'María Elena González', 'maria.gonzalez@email.com', '+1-555-0101', 'admin123'),
(100002, 'Carlos Roberto Martínez', 'carlos.martinez@email.com', '+1-555-0102', 'user123'),
(100003, 'Ana Sofia Rodríguez', 'ana.rodriguez@email.com', '+1-555-0103', 'pass123'),
(100004, 'Diego Fernando López', 'diego.lopez@email.com', '+1-555-0104', 'test123');

INSERT INTO cuentas_financieras (numero_cuenta, tipo_cuenta, saldo_disponible, limite_diario) VALUES
(100001, 'ahorro', 15000.00, 10000.00),
(100002, 'corriente', 8500.50, 5000.00),
(100003, 'ahorro', 22000.75, 15000.00),
(100004, 'empresarial', 50000.00, 25000.00);

-- Insertar algunas transacciones de ejemplo
INSERT INTO historial_transacciones 
(numero_transaccion, cuenta_origen, cuenta_destino, tipo_operacion, monto_operacion, saldo_anterior, saldo_posterior, descripcion) 
VALUES
('TXN001', 100001, 100002, 'transferencia', 500.00, 15500.00, 15000.00, 'Transferencia inicial de prueba'),
('TXN002', 100002, NULL, 'retiro', 200.00, 8700.50, 8500.50, 'Retiro en cajero automático'),
('TXN003', 100003, 100001, 'transferencia', 1000.00, 23000.75, 22000.75, 'Pago de servicios');

-- Crear índices adicionales para optimización
CREATE INDEX idx_usuarios_email ON usuarios(email);
CREATE INDEX idx_usuarios_estado ON usuarios(estado);
CREATE INDEX idx_cuentas_estado ON cuentas_financieras(estado_cuenta);
CREATE INDEX idx_sesiones_token ON sesiones_usuario(token_sesion);

-- Crear vista para consultas frecuentes
CREATE VIEW vista_cuentas_completas AS
SELECT 
    u.id as usuario_id,
    u.numero_cuenta,
    u.nombre_completo,
    u.email,
    u.telefono,
    u.estado as estado_usuario,
    cf.tipo_cuenta,
    cf.saldo_disponible,
    cf.limite_diario,
    cf.estado_cuenta,
    cf.fecha_apertura
FROM usuarios u
JOIN cuentas_financieras cf ON u.numero_cuenta = cf.numero_cuenta
WHERE u.estado = 'activo' AND cf.estado_cuenta = 'activa';

-- Procedimiento almacenado para transferencias seguras
DELIMITER //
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
END //
DELIMITER ;

SHOW TABLES;