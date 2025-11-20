#!/bin/bash

# PayFlow System - Script de instalación para macOS
# Este script automatiza la instalación y configuración del sistema

set -e

echo "🚀 Iniciando instalación de PayFlow System..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para imprimir mensajes
print_step() {
    echo -e "${BLUE}📋 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Verificar que estamos en macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_error "Este script está diseñado para macOS"
    exit 1
fi

# 1. Verificar Homebrew
print_step "Verificando Homebrew..."
if ! command -v brew &> /dev/null; then
    print_warning "Homebrew no está instalado. Instalando..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    print_success "Homebrew instalado"
else
    print_success "Homebrew ya está instalado"
fi

# 2. Instalar Java
print_step "Verificando Java..."
if ! command -v java &> /dev/null || java -version 2>&1 | grep -q "version \"1[0-6]"; then
    print_warning "Instalando Java 17..."
    brew install openjdk@17
    echo 'export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"' >> ~/.zshrc
    export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"
    print_success "Java 17 instalado"
else
    print_success "Java ya está instalado"
fi

# 3. Instalar Maven
print_step "Verificando Maven..."
if ! command -v mvn &> /dev/null; then
    print_warning "Instalando Maven..."
    brew install maven
    print_success "Maven instalado"
else
    print_success "Maven ya está instalado"
fi

# 4. Instalar MySQL
print_step "Verificando MySQL..."
if ! command -v mysql &> /dev/null; then
    print_warning "Instalando MySQL..."
    brew install mysql
    brew services start mysql
    print_success "MySQL instalado y iniciado"
    
    print_warning "IMPORTANTE: Configure la contraseña de root para MySQL:"
    sudo mysql_secure_installation
else
    print_success "MySQL ya está instalado"
    
    # Verificar si MySQL está corriendo
    if ! brew services list | grep mysql | grep -q started; then
        print_warning "Iniciando MySQL..."
        brew services start mysql
        print_success "MySQL iniciado"
    fi
fi

# 5. Verificar/Crear base de datos
print_step "Configurando base de datos..."
if mysql -u root -p -e "USE payflow_db;" 2>/dev/null; then
    print_success "Base de datos payflow_db ya existe"
else
    print_warning "Creando base de datos..."
    echo "Por favor, ingrese la contraseña de root de MySQL:"
    mysql -u root -p < database/payflow_db.sql
    print_success "Base de datos creada exitosamente"
fi

# 6. Verificar Apache Tomcat
print_step "Verificando Apache Tomcat..."
if [[ ! -d "/opt/tomcat" ]]; then
    print_warning "Descargando e instalando Apache Tomcat..."
    
    # Crear directorio temporal
    TEMP_DIR=$(mktemp -d)
    cd "$TEMP_DIR"
    
    # Descargar Tomcat
    curl -O https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.15/bin/apache-tomcat-10.1.15.tar.gz
    tar -xzf apache-tomcat-10.1.15.tar.gz
    
    # Instalar Tomcat
    sudo mv apache-tomcat-10.1.15 /opt/tomcat
    sudo chown -R $USER:staff /opt/tomcat
    chmod +x /opt/tomcat/bin/*.sh
    
    # Configurar variables de entorno
    if ! grep -q "CATALINA_HOME" ~/.zshrc; then
        echo 'export CATALINA_HOME=/opt/tomcat' >> ~/.zshrc
        echo 'export CATALINA_BASE=/opt/tomcat' >> ~/.zshrc
        echo 'export PATH=$PATH:$CATALINA_HOME/bin' >> ~/.zshrc
    fi
    
    export CATALINA_HOME=/opt/tomcat
    export CATALINA_BASE=/opt/tomcat
    export PATH=$PATH:$CATALINA_HOME/bin
    
    cd - > /dev/null
    rm -rf "$TEMP_DIR"
    
    print_success "Apache Tomcat instalado en /opt/tomcat"
else
    print_success "Apache Tomcat ya está instalado"
fi

# 7. Compilar proyecto
print_step "Compilando proyecto PayFlow..."
mvn clean package
print_success "Proyecto compilado exitosamente"

# 8. Desplegar aplicación
print_step "Desplegando aplicación en Tomcat..."
if [[ -f "target/payflow-system-1.0.0.war" ]]; then
    cp target/payflow-system-1.0.0.war /opt/tomcat/webapps/
    print_success "Aplicación desplegada"
else
    print_error "No se encontró el archivo WAR"
    exit 1
fi

# 9. Iniciar Tomcat
print_step "Iniciando Apache Tomcat..."
if pgrep -f "catalina" > /dev/null; then
    print_warning "Tomcat ya está ejecutándose, reiniciando..."
    /opt/tomcat/bin/shutdown.sh || true
    sleep 5
fi

/opt/tomcat/bin/startup.sh
sleep 10

print_success "Tomcat iniciado"

# 10. Verificar despliegue
print_step "Verificando despliegue..."
if curl -s http://localhost:8080/payflow-system-1.0.0/login.jsp > /dev/null; then
    print_success "Aplicación desplegada correctamente"
else
    print_warning "La aplicación puede necesitar más tiempo para desplegarse"
fi

# Mostrar información final
echo ""
echo "🎉 ¡Instalación completada exitosamente!"
echo ""
echo "📋 Información del sistema:"
echo "   • URL de la aplicación: http://localhost:8080/payflow-system-1.0.0/login.jsp"
echo "   • Base de datos: payflow_db"
echo "   • Servidor Tomcat: /opt/tomcat"
echo ""
echo "👥 Usuarios de prueba:"
echo "   • Cuenta: 100001, Contraseña: admin123"
echo "   • Cuenta: 100002, Contraseña: user123"
echo "   • Cuenta: 100003, Contraseña: pass123"
echo "   • Cuenta: 100004, Contraseña: test123"
echo ""
echo "🔧 Comandos útiles:"
echo "   • Iniciar Tomcat: /opt/tomcat/bin/startup.sh"
echo "   • Detener Tomcat: /opt/tomcat/bin/shutdown.sh"
echo "   • Ver logs: tail -f /opt/tomcat/logs/catalina.out"
echo "   • Recompilar: mvn clean package"
echo ""
print_success "¡Disfrute usando PayFlow System!"