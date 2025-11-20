# PayFlow System - Configuración de VS Code

Este proyecto incluye configuraciones optimizadas para Visual Studio Code.

## Extensiones Recomendadas

Instale las siguientes extensiones para una mejor experiencia de desarrollo:

### Esenciales
- **Extension Pack for Java** (vscjava.vscode-java-pack)
- **MySQL** (formulahendry.vscode-mysql)
- **Tomcat for Java** (adashen.vscode-tomcat)

### Adicionales Recomendadas
- **Auto Rename Tag** (formulahendry.auto-rename-tag)
- **HTML CSS Support** (ecmel.vscode-html-css)
- **JavaScript and TypeScript Nightly** (ms-vscode.vscode-typescript-next)
- **GitLens** (eamodio.gitlens)
- **Thunder Client** (rangav.vscode-thunder-client) - Para probar APIs
- **Maven for Java** (vscjava.vscode-maven)

## Tareas Disponibles (Ctrl+Shift+P → "Tasks: Run Task")

- **Maven Clean**: Limpia el proyecto
- **Maven Compile**: Compila el código Java
- **Maven Package**: Genera el archivo WAR para despliegue
- **Start Tomcat Server**: Inicia el servidor Tomcat
- **Deploy to Tomcat**: Despliega la aplicación

## Configuraciones de Debug

El proyecto incluye configuraciones preestablecidas para debugging:

1. **Launch PayFlow Application**: Ejecutar en modo debug
2. **Debug PayFlow Application**: Debug con puerto 5005

## Estructura de Carpetas

```
.vscode/
├── settings.json     # Configuraciones del workspace
├── launch.json       # Configuraciones de debug
└── tasks.json        # Tareas automatizadas
```

## Atajos de Teclado Útiles

- `Cmd+Shift+P`: Command Palette
- `F5`: Iniciar debugging
- `Ctrl+Shift+\``: Abrir terminal
- `Cmd+P`: Buscar archivos
- `Cmd+Shift+F`: Buscar en todo el proyecto
- `F12`: Ir a definición
- `Shift+F12`: Buscar referencias

## Configuración de MySQL en VS Code

1. Abrir Command Palette (`Cmd+Shift+P`)
2. Buscar "MySQL: Connect"
3. Configurar conexión:
   - Host: localhost
   - Port: 3306
   - Username: root
   - Password: [su contraseña]
   - Database: payflow_db

## Tips para Desarrollo

### Java
- Use `Cmd+.` para quick fixes
- `F2` para renombrar símbolos
- `Cmd+Shift+O` para ir a símbolo

### JSP/HTML
- Emmet está habilitado para JSP
- Auto-completado para HTML/CSS incluido

### Debugging
- Coloque breakpoints haciendo clic en el margen izquierdo
- Use el panel de variables para inspeccionar valores
- El console log aparecerá en el terminal de debug

## Solución de Problemas

### Java Language Server Issues
```bash
# Reload window
Cmd+Shift+P → "Developer: Reload Window"

# Reload projects
Cmd+Shift+P → "Java: Reload Projects"
```

### Maven Issues
```bash
# Limpiar caché de Maven
mvn dependency:purge-local-repository
```

### Tomcat Issues
```bash
# Ver logs en tiempo real
tail -f /opt/tomcat/logs/catalina.out

# Limpiar deployments
rm -rf /opt/tomcat/webapps/payflow-system-1.0.0*
```