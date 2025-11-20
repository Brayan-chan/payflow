# PayFlow Database Setup para phpMyAdmin

## 📋 Instrucciones Paso a Paso

### 🔧 Preparación
1. Abrir **phpMyAdmin** en tu navegador
2. Hacer login con tus credenciales de MySQL
3. Verificar que tengas permisos de administrador

### 📁 Orden de Ejecución

Ejecutar los archivos SQL en **ESTE ORDEN EXACTO**:

#### **1. Crear Base de Datos**
```sql
-- Ejecutar: 01_create_database.sql
CREATE DATABASE IF NOT EXISTS payflow_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;
```

#### **2. Seleccionar Base de Datos**
- En phpMyAdmin, hacer clic en **"payflow_db"** en el panel izquierdo
- Verificar que aparezca en la parte superior de la página

#### **3. Crear Tablas**
```sql
-- Ejecutar: 02_create_tables.sql
-- Crea todas las tablas principales del sistema
```

#### **4. Crear Índices**
```sql
-- Ejecutar: 03_create_indexes.sql
-- Optimiza el rendimiento de las consultas
```

#### **5. Insertar Datos**
```sql
-- Ejecutar: 04_insert_data.sql
-- Agrega usuarios y datos de prueba
```

#### **6. Crear Vista**
```sql
-- Ejecutar: 05_create_view.sql
-- Vista optimizada para consultas frecuentes
```

#### **7. Procedimiento Almacenado (OPCIONAL)**
```sql
-- Ejecutar: 06_create_procedure.sql
-- SOLO si tu versión de MySQL/MariaDB lo soporta
-- Si da error, OMITIR este paso
```

#### **8. Verificar Instalación**
```sql
-- Ejecutar: 07_verify_setup.sql
-- Confirma que todo se creó correctamente
```

## 🎯 Usuarios de Prueba Creados

| Número de Cuenta | Contraseña | Nombre | Saldo |
|-----------------|------------|---------|--------|
| 100001 | admin123 | María Elena González | $15,000.00 |
| 100002 | user123 | Carlos Roberto Martínez | $8,500.50 |
| 100003 | pass123 | Ana Sofia Rodríguez | $22,000.75 |
| 100004 | test123 | Diego Fernando López | $50,000.00 |

## 🚨 Solución de Errores Comunes

### Error: "Column count of mysql.proc is wrong"
**Solución:** Omitir el archivo `06_create_procedure.sql`
- El sistema funciona perfectamente sin procedimientos almacenados
- Este error es común en servidores compartidos

### Error: "Access denied"
**Solución:** Verificar permisos
- Asegúrate de tener permisos de CREATE DATABASE
- Contacta a tu proveedor de hosting si es necesario

### Error: "Table already exists"
**Solución:** Limpiar base de datos
```sql
DROP DATABASE payflow_db;
-- Luego ejecutar nuevamente desde el paso 1
```

### Error de codificación de caracteres
**Solución:** Verificar UTF-8
- En phpMyAdmin: Configuración → Juego de caracteres: utf8mb4

## ✅ Verificación Final

Al terminar deberías ver:

### Tablas creadas:
- ✅ usuarios
- ✅ cuentas_financieras  
- ✅ historial_transacciones
- ✅ sesiones_usuario

### Datos insertados:
- ✅ 4 usuarios de prueba
- ✅ 4 cuentas financieras
- ✅ 3 transacciones de ejemplo

### Vista creada:
- ✅ vista_cuentas_completas

## 🔍 Comandos de Verificación

```sql
-- Verificar tablas
SHOW TABLES;

-- Contar registros
SELECT COUNT(*) FROM usuarios;
SELECT COUNT(*) FROM cuentas_financieras;
SELECT COUNT(*) FROM historial_transacciones;

-- Probar la vista
SELECT * FROM vista_cuentas_completas;
```

## 📞 Soporte

Si encuentras problemas:
1. Revisa el log de errores de phpMyAdmin
2. Verifica la versión de MySQL/MariaDB
3. Confirma los permisos de usuario
4. Prueba ejecutar cada archivo por separado

## 🎉 ¡Listo!

Una vez completados todos los pasos, tu base de datos estará lista para usar con el sistema PayFlow.

**Siguiente paso:** Configurar la conexión en el archivo `DatabaseManager.java`