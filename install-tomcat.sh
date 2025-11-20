#!/bin/bash

echo "🚀 PayFlow - Instalación Manual de Tomcat"
echo "==========================================="

# Configuración
PROJECT_DIR="/Users/brayanchan/Documents/tranferService"
TOMCAT_VERSION="10.1.49"
TOMCAT_DIR="$HOME/apache-tomcat-${TOMCAT_VERSION}"
TOMCAT_LINK="$HOME/apache-tomcat"

# Función para instalar Tomcat
install_tomcat() {
    echo "📥 Descargando Apache Tomcat ${TOMCAT_VERSION}..."
    
    cd "$HOME"
    
    # Descargar Tomcat
    TOMCAT_URL="https://downloads.apache.org/tomcat/tomcat-10/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz"
    
    if curl -L -O "$TOMCAT_URL"; then
        echo "✅ Descarga completada"
    else
        echo "❌ Error en la descarga"
        return 1
    fi
    
    # Extraer archivo
    echo "📦 Extrayendo archivo..."
    if tar -xzf "apache-tomcat-${TOMCAT_VERSION}.tar.gz"; then
        echo "✅ Extracción completada"
    else
        echo "❌ Error en la extracción"
        return 1
    fi
    
    # Crear enlace simbólico
    if [ -L "$TOMCAT_LINK" ]; then
        rm "$TOMCAT_LINK"
    fi
    
    ln -s "$TOMCAT_DIR" "$TOMCAT_LINK"
    
    # Dar permisos de ejecución
    chmod +x "$TOMCAT_DIR/bin/"*.sh
    
    # Limpiar archivo descargado
    rm "apache-tomcat-${TOMCAT_VERSION}.tar.gz"
    
    echo "✅ Apache Tomcat instalado en $TOMCAT_DIR"
    echo "🔗 Enlace creado en $TOMCAT_LINK"
    
    return 0
}

# Función para verificar instalación
verify_tomcat() {
    if [ -f "$TOMCAT_LINK/bin/startup.sh" ]; then
        echo "✅ Tomcat instalado correctamente"
        echo "📍 Ubicación: $TOMCAT_LINK"
        return 0
    else
        echo "❌ Tomcat no está instalado correctamente"
        return 1
    fi
}

# Función para configurar Tomcat
configure_tomcat() {
    echo "🔧 Configurando Tomcat..."
    
    # Configurar usuarios de administración
    cat > "$TOMCAT_LINK/conf/tomcat-users.xml" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<tomcat-users xmlns="http://tomcat.apache.org/xml"
              xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
              xsi:schemaLocation="http://tomcat.apache.org/xml tomcat-users.xsd"
              version="1.0">
  <role rolename="admin-gui"/>
  <role rolename="manager-gui"/>
  <role rolename="manager-script"/>
  <user username="admin" password="admin123" roles="admin-gui,manager-gui,manager-script"/>
</tomcat-users>
EOF

    echo "✅ Configuración de usuarios completada"
    echo "👤 Usuario admin: admin / admin123"
}

# Función para iniciar Tomcat
start_tomcat() {
    echo "🚀 Iniciando Tomcat..."
    
    # Establecer JAVA_HOME si no está configurado
    if [ -z "$JAVA_HOME" ]; then
        if [ -f "/usr/libexec/java_home" ]; then
            export JAVA_HOME=$(/usr/libexec/java_home)
            echo "📍 JAVA_HOME configurado: $JAVA_HOME"
        fi
    fi
    
    # Iniciar Tomcat
    "$TOMCAT_LINK/bin/startup.sh"
    
    echo "⏳ Esperando que Tomcat inicie..."
    sleep 10
    
    # Verificar que Tomcat esté ejecutándose
    if curl -f -s "http://localhost:8080" > /dev/null; then
        echo "✅ Tomcat iniciado correctamente"
        echo "🌐 URL: http://localhost:8080"
        return 0
    else
        echo "❌ Error al iniciar Tomcat"
        echo "📋 Revisa los logs: $TOMCAT_LINK/logs/catalina.out"
        return 1
    fi
}

# Función para desplegar PayFlow
deploy_payflow() {
    echo "🚚 Desplegando PayFlow..."
    
    # Compilar proyecto
    cd "$PROJECT_DIR"
    if mvn clean package -q; then
        echo "✅ Proyecto compilado"
    else
        echo "❌ Error al compilar proyecto"
        return 1
    fi
    
    # Copiar WAR a Tomcat
    WAR_FILE="target/payflow-system-1.0.0.war"
    if [ -f "$WAR_FILE" ]; then
        cp "$WAR_FILE" "$TOMCAT_LINK/webapps/"
        echo "✅ WAR copiado a webapps"
        
        # Esperar despliegue
        echo "⏳ Esperando despliegue automático..."
        sleep 15
        
        # Verificar despliegue
        if [ -d "$TOMCAT_LINK/webapps/payflow-system-1.0.0" ]; then
            echo "✅ Aplicación desplegada"
            return 0
        else
            echo "❌ Error en despliegue"
            return 1
        fi
    else
        echo "❌ Archivo WAR no encontrado"
        return 1
    fi
}

# Función principal
main() {
    echo "🎯 Comenzando instalación de Tomcat y despliegue de PayFlow..."
    echo ""
    
    # Verificar si Tomcat ya está instalado
    if verify_tomcat; then
        echo "ℹ️ Tomcat ya está instalado, omitiendo instalación..."
    else
        # Instalar Tomcat
        if ! install_tomcat; then
            echo "💥 Error en la instalación de Tomcat"
            exit 1
        fi
        
        # Configurar Tomcat
        configure_tomcat
    fi
    
    echo ""
    
    # Iniciar Tomcat
    if ! start_tomcat; then
        echo "💥 Error al iniciar Tomcat"
        exit 1
    fi
    
    echo ""
    
    # Desplegar PayFlow
    if ! deploy_payflow; then
        echo "💥 Error al desplegar PayFlow"
        exit 1
    fi
    
    echo ""
    echo "🎉 ¡INSTALACIÓN COMPLETADA!"
    echo "=========================="
    echo "✅ Apache Tomcat: Instalado e iniciado"
    echo "✅ PayFlow: Desplegado correctamente"
    echo ""
    echo "🌐 URLs disponibles:"
    echo "   • Tomcat Manager: http://localhost:8080/manager"
    echo "   • PayFlow Setup: http://localhost:8080/payflow-system-1.0.0/setup.jsp"
    echo "   • PayFlow Login: http://localhost:8080/payflow-system-1.0.0/InicioSesion.jsp"
    echo ""
    echo "👤 Credenciales de Tomcat Manager:"
    echo "   Usuario: admin"
    echo "   Contraseña: admin123"
    echo ""
    echo "💡 Próximo paso: Configurar MySQL y crear la base de datos"
    echo "   Ejecuta: ./check-database.sh"
    
    # Abrir en navegador (solo en macOS)
    if command -v open &> /dev/null; then
        echo ""
        echo "🌐 Abriendo PayFlow Setup en el navegador..."
        open "http://localhost:8080/payflow-system-1.0.0/setup.jsp"
    fi
}

# Ejecutar función principal
main