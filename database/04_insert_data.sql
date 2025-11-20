-- Paso 4: Insertar datos de prueba
-- Usuarios de prueba para el sistema

INSERT INTO usuarios (numero_cuenta, nombre_completo, email, telefono, password_hash) VALUES
(100001, 'María Elena González', 'maria.gonzalez@email.com', '+1-555-0101', 'admin123'),
(100002, 'Carlos Roberto Martínez', 'carlos.martinez@email.com', '+1-555-0102', 'user123'),
(100003, 'Ana Sofia Rodríguez', 'ana.rodriguez@email.com', '+1-555-0103', 'pass123'),
(100004, 'Diego Fernando López', 'diego.lopez@email.com', '+1-555-0104', 'test123');

-- Cuentas financieras correspondientes
INSERT INTO cuentas_financieras (numero_cuenta, tipo_cuenta, saldo_disponible, limite_diario) VALUES
(100001, 'ahorro', 15000.00, 10000.00),
(100002, 'corriente', 8500.50, 5000.00),
(100003, 'ahorro', 22000.75, 15000.00),
(100004, 'empresarial', 50000.00, 25000.00);

-- Historial de transacciones de ejemplo
INSERT INTO historial_transacciones 
(numero_transaccion, cuenta_origen, cuenta_destino, tipo_operacion, monto_operacion, saldo_anterior, saldo_posterior, descripcion) 
VALUES
('TXN001', 100001, 100002, 'transferencia', 500.00, 15500.00, 15000.00, 'Transferencia inicial de prueba'),
('TXN002', 100002, NULL, 'retiro', 200.00, 8700.50, 8500.50, 'Retiro en cajero automático'),
('TXN003', 100003, 100001, 'transferencia', 1000.00, 23000.75, 22000.75, 'Pago de servicios');