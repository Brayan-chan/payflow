-- Paso 2d: Crear tabla de sesiones de usuario
-- EJECUTAR DESPUÉS de crear la tabla usuarios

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