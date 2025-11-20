#!/bin/bash

echo "🔍 PayFlow - Script de Verificación Completa"
echo "============================================="

# Configuración
BASE_URL="http://localhost:8080/payflow-system-1.0.0"

echo "📋 Verificando estado del sistema..."
echo ""

# 1. Verificar que Tomcat esté ejecutándose
echo "🚀 Verificando Tomcat..."
if curl -f -s "$BASE_URL" > /dev/null; then
    echo "✅ Tomcat está ejecutándose correctamente"
else
    echo "❌ Tomcat no está ejecutándose o no responde"
    echo "💡 Ejecuta: /Users/brayanchan/apache-tomcat/bin/startup.sh"
    exit 1
fi

# 2. Verificar páginas principales
echo ""
echo "📄 Verificando páginas principales..."

# Página de setup
if curl -f -s "$BASE_URL/setup.jsp" | grep -q "PayFlow"; then
    echo "✅ Página de configuración (setup.jsp) - OK"
else
    echo "❌ Página de configuración no funciona"
fi

# Página de login
if curl -f -s "$BASE_URL/InicioSesion.jsp" | grep -q "Iniciar Sesion"; then
    echo "✅ Página de login (InicioSesion.jsp) - OK"
else
    echo "❌ Página de login no funciona"
fi

# Página de registro
if curl -f -s "$BASE_URL/RegistroU.jsp" | grep -q "Registrate"; then
    echo "✅ Página de registro (RegistroU.jsp) - OK"
else
    echo "❌ Página de registro no funciona"
fi

# 3. Verificar CSS
echo ""
echo "🎨 Verificando recursos CSS..."
if curl -f -s "$BASE_URL/CSS/LoginC.css" > /dev/null 2>&1; then
    echo "✅ CSS de login disponible"
else
    echo "⚠️ CSS de login no encontrado"
fi

# 4. Verificar conexión a base de datos
echo ""
echo "🗄️ Verificando base de datos..."
if command -v mysql &> /dev/null; then
    echo "✅ MySQL está instalado"
    
    # Verificar si MySQL está ejecutándose
    if pgrep -x "mysqld" > /dev/null; then
        echo "✅ MySQL está ejecutándose"
        
        # Verificar base de datos payflow_db
        if mysql -u root -p -e "USE payflow_db; SELECT COUNT(*) FROM usuarios;" 2>/dev/null | grep -q "[0-9]"; then
            echo "✅ Base de datos payflow_db disponible con datos"
        else
            echo "⚠️ Base de datos payflow_db no configurada o sin datos"
            echo "💡 Ejecuta los scripts SQL de la carpeta database/"
        fi
    else
        echo "⚠️ MySQL no está ejecutándose"
        echo "💡 Ejecuta: brew services start mysql"
    fi
else
    echo "⚠️ MySQL no está instalado"
    echo "💡 Instala MySQL: brew install mysql"
fi

# 5. Verificar logs
echo ""
echo "📊 Verificando logs de Tomcat..."
if [ -f "/Users/brayanchan/apache-tomcat/logs/catalina.out" ]; then
    error_count=$(grep -c "ERROR\|SEVERE" /Users/brayanchan/apache-tomcat/logs/catalina.out | head -1)
    if [ "$error_count" -eq 0 ] 2>/dev/null; then
        echo "✅ Sin errores críticos en los logs"
    else
        echo "⚠️ Se encontraron $error_count errores en los logs"
        echo "💡 Revisa: tail -f /Users/brayanchan/apache-tomcat/logs/catalina.out"
    fi
else
    echo "⚠️ Archivo de logs no encontrado"
fi

echo ""
echo "🎯 RESUMEN DEL SISTEMA"
echo "======================"
echo "🌐 URLs disponibles:"
echo "   • Configuración: $BASE_URL/setup.jsp"
echo "   • Login: $BASE_URL/InicioSesion.jsp"
echo "   • Registro: $BASE_URL/RegistroU.jsp"
echo ""
echo "📝 Próximos pasos:"
echo "   1. Configurar MySQL y crear base de datos"
echo "   2. Ejecutar scripts SQL de database/"
echo "   3. Registrar un usuario nuevo"
echo "   4. Probar login y funcionalidades"
echo ""
echo "🆘 Si hay problemas:"
echo "   • Logs de Tomcat: tail -f /Users/brayanchan/apache-tomcat/logs/catalina.out"
echo "   • Reiniciar Tomcat: /Users/brayanchan/apache-tomcat/bin/shutdown.sh && /Users/brayanchan/apache-tomcat/bin/startup.sh"
echo "   • Verificar MySQL: brew services list | grep mysql"
echo ""

# Abrir en navegador si todo está bien
if curl -f -s "$BASE_URL/setup.jsp" > /dev/null; then
    echo "🌐 Abriendo PayFlow en el navegador..."
    if command -v open &> /dev/null; then
        open "$BASE_URL/setup.jsp"
    fi
fi

echo "✅ Verificación completa"