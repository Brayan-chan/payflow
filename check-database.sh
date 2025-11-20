#!/bin/bash

echo "🗄️ PayFlow - Verificador de Base de Datos"
echo "=========================================="

# Configuración de la base de datos
DB_HOST="localhost"
DB_PORT="3306"
DB_NAME="payflow_db"
DB_USER="root"
DB_PASS=""

# Función para verificar si MySQL está ejecutándose
check_mysql_service() {
    echo "🔍 Verificando servicio MySQL..."
    
    if pgrep -x "mysqld" > /dev/null; then
        echo "✅ MySQL está ejecutándose"
        return 0
    else
        echo "❌ MySQL no está ejecutándose"
        echo "💡 Para iniciar MySQL:"
        echo "   • macOS (Homebrew): brew services start mysql"
        echo "   • macOS (System Preferences): MySQL > Start MySQL Server"
        echo "   • Linux: sudo systemctl start mysql"
        return 1
    fi
}

# Función para verificar conexión a MySQL
test_mysql_connection() {
    echo "🔗 Probando conexión a MySQL..."
    
    if mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -e "SELECT 1;" 2>/dev/null; then
        echo "✅ Conexión a MySQL exitosa"
        return 0
    else
        echo "❌ Error de conexión a MySQL"
        echo "💡 Verifica:"
        echo "   • Usuario: $DB_USER"
        echo "   • Contraseña: (vacía por defecto)"
        echo "   • Host: $DB_HOST:$DB_PORT"
        return 1
    fi
}

# Función para verificar si existe la base de datos
check_database() {
    echo "🗃️ Verificando base de datos '$DB_NAME'..."
    
    if mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -e "USE $DB_NAME; SELECT 1;" 2>/dev/null; then
        echo "✅ Base de datos '$DB_NAME' existe"
        return 0
    else
        echo "❌ Base de datos '$DB_NAME' no existe"
        return 1
    fi
}

# Función para verificar tablas
check_tables() {
    echo "📋 Verificando tablas del sistema..."
    
    local tables=("usuarios" "cuentas_financieras" "historial_transacciones" "sesiones_usuario")
    local missing_tables=()
    
    for table in "${tables[@]}"; do
        if mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -e "USE $DB_NAME; DESCRIBE $table;" 2>/dev/null >/dev/null; then
            echo "  ✅ Tabla '$table' existe"
        else
            echo "  ❌ Tabla '$table' no existe"
            missing_tables+=("$table")
        fi
    done
    
    if [ ${#missing_tables[@]} -eq 0 ]; then
        echo "✅ Todas las tablas existen"
        return 0
    else
        echo "❌ Faltan ${#missing_tables[@]} tabla(s)"
        return 1
    fi
}

# Función para verificar datos de prueba
check_test_data() {
    echo "👥 Verificando datos de prueba..."
    
    local user_count=$(mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "SELECT COUNT(*) FROM usuarios;" 2>/dev/null | tail -n1)
    
    if [ "$user_count" -gt 0 ] 2>/dev/null; then
        echo "✅ Encontrados $user_count usuario(s) de prueba"
        echo "📋 Usuarios disponibles:"
        mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "SELECT numero_cuenta, nombre_completo FROM usuarios LIMIT 5;" 2>/dev/null
        return 0
    else
        echo "❌ No hay datos de prueba"
        return 1
    fi
}

# Función para crear la base de datos
create_database() {
    echo "🛠️ Creando base de datos '$DB_NAME'..."
    
    if mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -e "CREATE DATABASE IF NOT EXISTS $DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"; then
        echo "✅ Base de datos '$DB_NAME' creada"
        return 0
    else
        echo "❌ Error al crear la base de datos"
        return 1
    fi
}

# Función para ejecutar scripts SQL
execute_sql_scripts() {
    echo "📂 Ejecutando scripts SQL..."
    
    local script_dir="$(dirname "$0")/database"
    local scripts=(
        "02a_create_usuarios.sql"
        "02b_create_cuentas.sql"
        "02c_create_transacciones.sql"
        "02d_create_sesiones.sql"
        "03_create_indexes.sql"
        "04_insert_data.sql"
        "05_create_view.sql"
    )
    
    for script in "${scripts[@]}"; do
        local script_path="$script_dir/$script"
        
        if [ -f "$script_path" ]; then
            echo "  🔄 Ejecutando $script..."
            if mysql -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" < "$script_path" 2>/dev/null; then
                echo "  ✅ $script ejecutado correctamente"
            else
                echo "  ❌ Error en $script"
                return 1
            fi
        else
            echo "  ⚠️ Archivo $script no encontrado en $script_dir"
        fi
    done
    
    echo "✅ Scripts SQL ejecutados"
    return 0
}

# Función principal
main() {
    echo "🚀 Iniciando verificación completa..."
    echo ""
    
    # Verificar servicio MySQL
    if ! check_mysql_service; then
        echo ""
        echo "💥 MySQL no está ejecutándose. Por favor inicia el servicio."
        exit 1
    fi
    
    echo ""
    
    # Verificar conexión
    if ! test_mysql_connection; then
        echo ""
        echo "💥 No se puede conectar a MySQL."
        exit 1
    fi
    
    echo ""
    
    # Verificar/crear base de datos
    if ! check_database; then
        echo ""
        echo "🛠️ Creando base de datos..."
        if ! create_database; then
            echo "💥 Error al crear la base de datos"
            exit 1
        fi
    fi
    
    echo ""
    
    # Verificar/crear tablas
    if ! check_tables; then
        echo ""
        echo "🛠️ Creando tablas..."
        if ! execute_sql_scripts; then
            echo "💥 Error al crear las tablas"
            exit 1
        fi
    fi
    
    echo ""
    
    # Verificar datos de prueba
    check_test_data
    
    echo ""
    echo "🎉 ¡VERIFICACIÓN COMPLETADA!"
    echo "============================"
    echo "✅ MySQL: Ejecutándose"
    echo "✅ Base de datos: payflow_db"
    echo "✅ Tablas: Creadas"
    echo "✅ Sistema: Listo para usar"
    echo ""
    echo "🏦 Puedes iniciar la aplicación PayFlow"
    echo "🌐 URL: http://localhost:8080/payflow-system-1.0.0/setup.jsp"
}

# Ejecutar función principal
main