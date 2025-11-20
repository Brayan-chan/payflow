-- Paso 2: Crear tablas principales
-- IMPORTANTE: Seleccionar la base de datos payflow_db en phpMyAdmin antes de ejecutar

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
    FOREIGN KEY (cuenta_destino) REFERENCES usuarios(numero_cuenta)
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