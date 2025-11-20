-- Paso 2b: Crear tabla de cuentas financieras
-- EJECUTAR DESPUÉS de crear la tabla usuarios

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