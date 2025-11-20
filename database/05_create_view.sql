-- Paso 5: Crear vista para consultas frecuentes
-- Vista optimizada para el sistema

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