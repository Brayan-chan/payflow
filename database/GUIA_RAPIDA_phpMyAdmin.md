# 🚀 Guía Rápida: Crear Base de Datos en phpMyAdmin

## 📋 **Orden EXACTO de Ejecución**

### **Paso 1: Crear Base de Datos**
```sql
-- Archivo: 01_create_database.sql
CREATE DATABASE IF NOT EXISTS payflow_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;
```

### **Paso 2: Seleccionar Base de Datos**
⚠️ **IMPORTANTE:** En phpMyAdmin, hacer clic en **"payflow_db"** en el panel izquierdo

### **Paso 3: Crear Tablas (UNA POR UNA)**

#### **3a. Tabla Usuarios**
```sql
-- Archivo: 02a_create_usuarios.sql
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
```

#### **3b. Tabla Cuentas Financieras**
```sql
-- Archivo: 02b_create_cuentas.sql
-- ⚠️ EJECUTAR DESPUÉS del paso 3a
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
```

#### **3c. Tabla Historial de Transacciones**
```sql
-- Archivo: 02c_create_transacciones.sql
-- ⚠️ EJECUTAR DESPUÉS de los pasos 3a y 3b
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
```

#### **3d. Tabla Sesiones de Usuario**
```sql
-- Archivo: 02d_create_sesiones.sql
-- ⚠️ EJECUTAR DESPUÉS del paso 3a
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
```

### **Paso 4: Continuar con los Demás Archivos**
- `03_create_indexes.sql`
- `04_insert_data.sql`
- `05_create_view.sql`
- `07_verify_setup.sql`

## ✅ **Verificación Rápida**

Después de cada tabla, ejecutar:
```sql
SHOW TABLES;
```

Deberías ver:
1. Después del 3a: `usuarios`
2. Después del 3b: `usuarios`, `cuentas_financieras`
3. Después del 3c: `usuarios`, `cuentas_financieras`, `historial_transacciones`
4. Después del 3d: `usuarios`, `cuentas_financieras`, `historial_transacciones`, `sesiones_usuario`

## 🚨 **Si Hay Errores**

### Error de Foreign Key
```sql
-- Verificar que la tabla padre existe
SHOW TABLES LIKE 'usuarios';

-- Si no existe, crear primero la tabla usuarios
```

### Error de ENUM
```sql
-- Algunos servidores no soportan ENUM
-- Si falla, reemplazar ENUM con VARCHAR(20)
```

### Error de TIMESTAMP
```sql
-- Si falla el TIMESTAMP, usar:
fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
```

¡Con estos archivos separados no deberías tener problemas en phpMyAdmin!