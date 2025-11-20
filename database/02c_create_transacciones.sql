-- Paso 2c: Crear tabla de historial de transacciones
-- EJECUTAR DESPUÉS de crear las tablas usuarios y cuentas_financieras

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
    FOREIGN KEY (cuenta_destino) REFERENCES usuarios(numero_cuenta)
);