-- Verificación final - Consultas para verificar que todo se creó correctamente

-- Ver todas las tablas creadas
SHOW TABLES;

-- Verificar usuarios creados
SELECT numero_cuenta, nombre_completo, email FROM usuarios;

-- Verificar cuentas financieras
SELECT numero_cuenta, tipo_cuenta, saldo_disponible, limite_diario FROM cuentas_financieras;

-- Verificar historial de transacciones
SELECT numero_transaccion, cuenta_origen, cuenta_destino, tipo_operacion, monto_operacion FROM historial_transacciones;

-- Verificar la vista
SELECT numero_cuenta, nombre_completo, saldo_disponible FROM vista_cuentas_completas;