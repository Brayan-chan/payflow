#!/bin/bash

echo "🚀 PayFlow - Script de Despliegue Automático"
echo "============================================="

# Configuración
PROJECT_DIR="/Users/brayanchan/Documents/tranferService"
TOMCAT_DIR="$HOME/apache-tomcat"
WEBAPPS_DIR="$TOMCAT_DIR/webapps"
WAR_FILE="payflow-system-1.0.0.war"

# Función para verificar si Tomcat está instalado
check_tomcat() {
    echo "🔍 Verificando instalación de Tomcat..."
    if [ ! -d "$TOMCAT_DIR" ]; then
        echo "❌ Tomcat no encontrado en $TOMCAT_DIR"
        echo "📥 Descargando e instalando Tomcat..."
        
        cd "$HOME"
        curl -O https://downloads.apache.org/tomcat/tomcat-10/v10.1.16/bin/apache-tomcat-10.1.16.tar.gz
        tar -xzf apache-tomcat-10.1.16.tar.gz
        mv apache-tomcat-10.1.16 apache-tomcat
        chmod +x "$TOMCAT_DIR/bin/*.sh"
        rm apache-tomcat-10.1.16.tar.gz
        
        echo "✅ Tomcat instalado correctamente"
    else
        echo "✅ Tomcat encontrado en $TOMCAT_DIR"
    fi
}

# Función para verificar MySQL
check_mysql() {
    echo "🔍 Verificando MySQL..."
    if ! command -v mysql &> /dev/null; then
        echo "⚠️ MySQL no está instalado o no está en PATH"
        echo "📋 Para instalar MySQL:"
        echo "   1. Descargar desde: https://dev.mysql.com/downloads/mysql/"
        echo "   2. O usar Homebrew: brew install mysql"
        echo "   3. Iniciar servicio: brew services start mysql"
        return 1
    else
        echo "✅ MySQL está disponible"
        return 0
    fi
}

# Función para compilar el proyecto
compile_project() {
    echo "🔧 Compilando proyecto..."
    cd "$PROJECT_DIR"
    
    if mvn clean package; then
        echo "✅ Compilación exitosa"
        return 0
    else
        echo "❌ Error en la compilación"
        return 1
    fi
}

# Función para desplegar en Tomcat
deploy_to_tomcat() {
    echo "🚚 Desplegando en Tomcat..."
    
    # Detener Tomcat si está ejecutándose
    if pgrep -f "apache-tomcat" > /dev/null; then
        echo "🛑 Deteniendo Tomcat..."
        "$TOMCAT_DIR/bin/shutdown.sh"
        sleep 5
    fi
    
    # Limpiar despliegue anterior
    if [ -f "$WEBAPPS_DIR/$WAR_FILE" ]; then
        rm "$WEBAPPS_DIR/$WAR_FILE"
    fi
    if [ -d "$WEBAPPS_DIR/payflow-system-1.0.0" ]; then
        rm -rf "$WEBAPPS_DIR/payflow-system-1.0.0"
    fi
    
    # Copiar nuevo WAR
    cp "$PROJECT_DIR/target/$WAR_FILE" "$WEBAPPS_DIR/"
    
    # Iniciar Tomcat
    echo "🚀 Iniciando Tomcat..."
    "$TOMCAT_DIR/bin/startup.sh"
    
    echo "✅ Despliegue completado"
}

# Función para verificar el despliegue
verify_deployment() {
    echo "🔍 Verificando despliegue..."
    sleep 10  # Esperar a que Tomcat termine de cargar
    
    for i in {1..12}; do
        if curl -f -s "http://localhost:8080/payflow-system-1.0.0/setup.jsp" > /dev/null; then
            echo "✅ Aplicación desplegada correctamente"
            echo "🌐 URL de configuración: http://localhost:8080/payflow-system-1.0.0/setup.jsp"
            echo "🌐 URL de la aplicación: http://localhost:8080/payflow-system-1.0.0/InicioSesion.jsp"
            return 0
        fi
        echo "⏳ Esperando que la aplicación esté lista... (intento $i/12)"
        sleep 5
    done
    
    echo "⚠️ La aplicación no responde en el puerto esperado"
    echo "📋 Verifica los logs de Tomcat: $TOMCAT_DIR/logs/catalina.out"
    return 1
}

# Función principal
main() {
    echo "📋 Iniciando proceso de despliegue..."
    
    # Verificar dependencias
    check_tomcat
    check_mysql
    mysql_available=$?
    
    # Compilar proyecto
    if ! compile_project; then
        echo "💥 Error: No se pudo compilar el proyecto"
        exit 1
    fi
    
    # Desplegar
    deploy_to_tomcat
    
    # Verificar despliegue
    if verify_deployment; then
        echo ""
        echo "🎉 ¡DESPLIEGUE EXITOSO!"
        echo "======================"
        echo "✅ Aplicación: PayFlow Financial Transfer System"
        echo "📍 Configuración: http://localhost:8080/payflow-system-1.0.0/setup.jsp"
        echo "🏦 Aplicación: http://localhost:8080/payflow-system-1.0.0/InicioSesion.jsp"
        echo ""
        
        if [ $mysql_available -eq 0 ]; then
            echo "💡 Siguiente paso: Configurar la base de datos"
            echo "   1. Abrir la URL de configuración"
            echo "   2. Seguir las instrucciones para crear las tablas"
            echo "   3. ¡Comenzar a usar PayFlow!"
        else
            echo "⚠️ Recuerda instalar y configurar MySQL antes de usar la aplicación"
        fi
        
        # Abrir automáticamente en el navegador (opcional)
        if command -v open &> /dev/null; then
            echo "🌐 Abriendo configuración en el navegador..."
            open "http://localhost:8080/payflow-system-1.0.0/setup.jsp"
        fi
    else
        echo "💥 Error en el despliegue"
        exit 1
    fi
}

# Ejecutar función principal
main