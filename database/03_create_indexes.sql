-- Paso 3: Crear índices para optimización
-- Ejecutar después de crear las tablas

CREATE INDEX idx_usuarios_email ON usuarios(email);
CREATE INDEX idx_usuarios_estado ON usuarios(estado);
CREATE INDEX idx_cuentas_estado ON cuentas_financieras(estado_cuenta);
CREATE INDEX idx_sesiones_token ON sesiones_usuario(token_sesion);
CREATE INDEX idx_cuenta_origen ON historial_transacciones(cuenta_origen);
CREATE INDEX idx_fecha ON historial_transacciones(fecha_transaccion);
CREATE INDEX idx_tipo ON historial_transacciones(tipo_operacion);