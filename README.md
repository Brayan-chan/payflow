# PayFlow Financial Transfer System

![Java](https://img.shields.io/badge/Java-17+-blue)
![Jakarta EE](https://img.shields.io/badge/Jakarta%20EE-10-orange)
![MySQL](https://img.shields.io/badge/MySQL-8.0+-green)
![Apache Tomcat](https://img.shields.io/badge/Apache%20Tomcat-10+-red)
![VS Code](https://img.shields.io/badge/VS%20Code-Ready-blue)

Sistema moderno de transferencias financieras desarrollado con Java EE 10, diseñado para ser ejecutado en Apache Tomcat y desarrollado en Visual Studio Code.

## 🚀 Características

- **Autenticación segura** de usuarios
- **Transferencias instantáneas** entre cuentas
- **Retiros de efectivo** con validaciones
- **Consulta de saldo** en tiempo real
- **Historial de transacciones** detallado
- **Interfaz responsive** moderna
- **Validaciones en tiempo real**
- **Gestión de sesiones** con timeout automático
- **Base de datos MySQL** optimizada
- **Arquitectura MVC** bien estructurada

## 📋 Requisitos del Sistema

### Software Necesario

1. **Java Development Kit (JDK) 17+**
   ```bash
   # Verificar instalación
   java -version
   javac -version
   ```

2. **Apache Maven 3.8+**
   ```bash
   # Verificar instalación
   mvn -version
   ```

3. **MySQL Server 8.0+**
   ```bash
   # Verificar instalación
   mysql --version
   ```

4. **Apache Tomcat 10.1+**
   - Descargar desde: https://tomcat.apache.org/download-10.cgi

5. **Visual Studio Code**
   - Con las siguientes extensiones:
     - Extension Pack for Java
     - MySQL (por Jun Han)
     - Tomcat for Java

## 🛠️ Instalación y Configuración

### 1. Preparar el Entorno

#### Instalar Java (macOS con Homebrew)
```bash
brew install openjdk@17
echo 'export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

#### Instalar Maven
```bash
brew install maven
```

#### Instalar MySQL
```bash
brew install mysql
brew services start mysql
```

#### Configurar MySQL (Primera vez)
```bash
sudo mysql_secure_installation
```

### 2. Configurar la Base de Datos

#### Acceder a MySQL
```bash
mysql -u root -p
```

#### Ejecutar el script de creación de BD
```bash
# Desde el directorio del proyecto
mysql -u root -p < database/payflow_db.sql
```

O alternativamente, desde MySQL:
```sql
SOURCE /ruta/completa/al/proyecto/database/payflow_db.sql;
```

#### Verificar la instalación
```sql
USE payflow_db;
SHOW TABLES;
SELECT * FROM usuarios;
```

### 3. Configurar Apache Tomcat

#### Descargar e instalar Tomcat
```bash
# Descargar Tomcat 10.1.x desde el sitio oficial
cd ~/Downloads
wget https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.15/bin/apache-tomcat-10.1.15.tar.gz
tar -xzf apache-tomcat-10.1.15.tar.gz
sudo mv apache-tomcat-10.1.15 /opt/tomcat
```

#### Configurar variables de entorno
```bash
# Agregar al archivo ~/.zshrc
export CATALINA_HOME=/opt/tomcat
export CATALINA_BASE=/opt/tomcat
export PATH=$PATH:$CATALINA_HOME/bin
```

#### Aplicar cambios
```bash
source ~/.zshrc
```

### 4. Configurar Visual Studio Code

#### Instalar extensiones necesarias
1. Abrir VS Code
2. Ir a Extensions (Ctrl+Shift+X)
3. Instalar:
   - Extension Pack for Java
   - MySQL (Jun Han)
   - Tomcat for Java
   - Auto Rename Tag
   - HTML CSS Support

### 5. Compilar y Desplegar el Proyecto

#### Clonar y abrir el proyecto
```bash
cd /ruta/donde/quieres/el/proyecto
git clone [tu-repositorio]
cd tranferService
code .
```

#### Compilar el proyecto
```bash
mvn clean compile
```

#### Empaquetar la aplicación
```bash
mvn clean package
```

#### Desplegar en Tomcat (Método 1 - Manual)
```bash
# Copiar el WAR generado a Tomcat
cp target/payflow-system-1.0.0.war $CATALINA_HOME/webapps/
```

#### Desplegar en Tomcat (Método 2 - VS Code)
1. Abrir Command Palette (Cmd+Shift+P)
2. Buscar "Tomcat: Add Tomcat Server"
3. Seleccionar la carpeta de Tomcat
4. Click derecho en el servidor → "Start"
5. Click derecho en el WAR → "Run on Tomcat Server"

## 🗃️ Estructura del Proyecto

```
tranferService/
├── .vscode/                      # Configuración de VS Code
│   ├── settings.json
│   ├── launch.json
│   └── tasks.json
├── database/                     # Scripts de base de datos
│   ├── payflow_db.sql           # Script principal de creación
│   └── reset_payflow_db.sql     # Script de reset
├── src/main/
│   ├── java/
│   │   └── com/payflow/
│   │       ├── config/          # Configuraciones
│   │       │   └── DatabaseManager.java
│   │       ├── dao/             # Acceso a datos
│   │       │   ├── FinancialOperations.java
│   │       │   └── FinancialOperationsDAO.java
│   │       ├── model/           # Modelos de datos
│   │       │   ├── UserSession.java
│   │       │   ├── TransferOperation.java
│   │       │   └── WithdrawalOperation.java
│   │       └── servlet/         # Controladores
│   │           ├── LoginServlet.java
│   │           ├── RegisterServlet.java
│   │           ├── TransferServlet.java
│   │           ├── WithdrawalServlet.java
│   │           └── LogoutServlet.java
│   ├── resources/
│   │   └── META-INF/
│   │       └── persistence.xml
│   └── webapp/
│       ├── css/
│       │   └── payflow-styles.css
│       ├── js/
│       │   └── payflow-main.js
│       ├── WEB-INF/
│       │   ├── web.xml
│       │   └── beans.xml
│       ├── login.jsp
│       ├── register.jsp
│       ├── dashboard.jsp
│       ├── transfer.jsp
│       ├── withdrawal.jsp
│       └── [otras páginas JSP]
├── target/                       # Archivos compilados
├── pom.xml                      # Configuración Maven
└── README.md
```

## 🔧 Configuración de Desarrollo en VS Code

### Tareas disponibles (Ctrl+Shift+P → "Tasks: Run Task")

- **Maven Clean**: Limpia el proyecto
- **Maven Compile**: Compila el código Java
- **Maven Package**: Genera el archivo WAR
- **Deploy to Tomcat**: Despliega la aplicación

### Debugging

1. Configurar breakpoints en el código Java
2. Press F5 o ir a Run → Start Debugging
3. Seleccionar "Debug PayFlow Application"

## 🌐 Acceder a la Aplicación

Una vez desplegada, la aplicación estará disponible en:

```
http://localhost:8080/payflow-system-1.0.0/login.jsp
```

### Usuarios de Prueba

La base de datos incluye usuarios de prueba:

| Cuenta | Contraseña | Saldo Inicial |
|--------|-----------|---------------|
| 100001 | admin123  | $15,000.00    |
| 100002 | user123   | $8,500.50     |
| 100003 | pass123   | $22,000.75    |
| 100004 | test123   | $50,000.00    |

## 📱 Funcionalidades Principales

### 1. Registro de Usuarios
- Formulario con validaciones en tiempo real
- Generación automática de número de cuenta
- Validación de email único
- Políticas de contraseña segura

### 2. Inicio de Sesión
- Autenticación segura
- Gestión de sesiones con timeout
- Redirección automática tras login exitoso

### 3. Panel Principal (Dashboard)
- Vista del saldo actual
- Información de la cuenta
- Accesos rápidos a funciones principales
- Información de seguridad

### 4. Transferencias
- Transferir dinero entre cuentas
- Validaciones de saldo y límites
- Confirmación de transacciones
- Historial detallado

### 5. Retiros
- Retiro de efectivo con validaciones
- Límites diarios configurables
- Confirmación inmediata
- Actualización automática de saldo

## 🔒 Seguridad

- **Validación de sesiones** con timeout automático
- **Sanitización de entradas** para prevenir inyecciones SQL
- **Validaciones del lado del servidor** para todas las operaciones
- **Gestión segura de contraseñas**
- **Transacciones atómicas** en operaciones financieras

## 🚨 Solución de Problemas

### Error de Conexión a MySQL
```bash
# Verificar que MySQL esté ejecutándose
brew services list | grep mysql

# Iniciar MySQL si no está corriendo
brew services start mysql

# Verificar conectividad
mysql -u root -p -e "SELECT 1"
```

### Error de Compilación Java
```bash
# Verificar versión de Java
java -version

# Limpiar y recompilar
mvn clean compile
```

### Error de Despliegue en Tomcat
```bash
# Verificar que Tomcat esté ejecutándose
catalina.sh version

# Revisar logs de Tomcat
tail -f $CATALINA_HOME/logs/catalina.out

# Limpiar caché de Tomcat
rm -rf $CATALINA_HOME/work/*
```

### Problemas con VS Code
1. Reload Window: Ctrl+Shift+P → "Developer: Reload Window"
2. Limpiar caché: Ctrl+Shift+P → "Java: Reload Projects"
3. Verificar extensiones Java estén habilitadas

## 📈 Próximas Mejoras

- [ ] Autenticación de dos factores (2FA)
- [ ] API REST para móviles
- [ ] Notificaciones por email
- [ ] Reportes y gráficos
- [ ] Integración con servicios de pago externos
- [ ] Tests automatizados (JUnit)
- [ ] Dockerización completa

## 🤝 Contribuciones

1. Fork el proyecto
2. Crear una rama para tu feature (`git checkout -b feature/amazing-feature`)
3. Commit tus cambios (`git commit -m 'Add amazing feature'`)
4. Push a la rama (`git push origin feature/amazing-feature`)
5. Abrir un Pull Request

## 📞 Soporte

Para soporte técnico o reportar bugs:

1. Crear un issue en GitHub
2. Incluir logs relevantes
3. Describir pasos para reproducir el problema
4. Especificar versiones de software utilizadas

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

---

**PayFlow Financial Transfer System** - Desarrollado para demostrar mejores prácticas en desarrollo Java EE con herramientas modernas.