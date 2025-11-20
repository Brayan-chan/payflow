<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PayFlow - Configuración de Base de Datos</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .config-container {
            background: white;
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.1);
            max-width: 600px;
            width: 90%;
        }
        
        .header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .header h1 {
            color: #2c3e50;
            margin: 0;
            font-size: 2.5rem;
            font-weight: 300;
        }
        
        .header p {
            color: #7f8c8d;
            margin: 10px 0 0 0;
            font-size: 1.1rem;
        }
        
        .status-check {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
        }
        
        .check-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px solid #e9ecef;
        }
        
        .check-item:last-child {
            border-bottom: none;
        }
        
        .check-label {
            font-weight: 600;
            color: #495057;
        }
        
        .status {
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 0.9rem;
            font-weight: 600;
        }
        
        .status.success {
            background: #d1edff;
            color: #0066cc;
        }
        
        .status.error {
            background: #ffeaa7;
            color: #d63031;
        }
        
        .status.warning {
            background: #fd79a8;
            color: #2d3436;
        }
        
        .actions {
            margin-top: 30px;
            text-align: center;
        }
        
        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 1rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-block;
            margin: 5px;
            transition: all 0.3s ease;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
        }
        
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        
        .btn-secondary:hover {
            background: #545b62;
        }
        
        .instructions {
            background: #e3f2fd;
            border-left: 4px solid #2196f3;
            padding: 20px;
            margin: 20px 0;
            border-radius: 5px;
        }
        
        .instructions h3 {
            margin-top: 0;
            color: #1976d2;
        }
        
        .code-block {
            background: #f5f5f5;
            border: 1px solid #ddd;
            border-radius: 4px;
            padding: 15px;
            margin: 10px 0;
            font-family: 'Monaco', 'Menlo', 'Ubuntu Mono', monospace;
            font-size: 0.9rem;
            overflow-x: auto;
        }
    </style>
</head>
<body>
<%
    // Verificar conexión a base de datos
    boolean dbConnected = false;
    boolean tablesExist = false;
    String errorMessage = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        java.sql.Connection testConn = java.sql.DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/payflow_db?useSSL=false&serverTimezone=UTC", 
            "root", 
            ""
        );
        
        if (testConn != null) {
            dbConnected = true;
            
            // Verificar si las tablas existen
            java.sql.DatabaseMetaData metaData = testConn.getMetaData();
            java.sql.ResultSet rs = metaData.getTables("payflow_db", null, "usuarios", null);
            if (rs.next()) {
                tablesExist = true;
            }
            
            testConn.close();
        }
    } catch (Exception e) {
        errorMessage = e.getMessage();
    }
%>

<div class="config-container">
    <div class="header">
        <h1>🏦 PayFlow</h1>
        <p>Configuración del Sistema de Transferencias</p>
    </div>
    
    <div class="status-check">
        <h3 style="margin-top: 0; color: #2c3e50;">Estado del Sistema</h3>
        
        <div class="check-item">
            <span class="check-label">📊 Base de Datos MySQL</span>
            <span class="status <%= dbConnected ? "success" : "error" %>">
                <%= dbConnected ? "✅ CONECTADO" : "❌ NO CONECTADO" %>
            </span>
        </div>
        
        <div class="check-item">
            <span class="check-label">🗃️ Tablas del Sistema</span>
            <span class="status <%= tablesExist ? "success" : "warning" %>">
                <%= tablesExist ? "✅ CREADAS" : "⚠️ FALTANTES" %>
            </span>
        </div>
        
        <div class="check-item">
            <span class="check-label">🚀 Servidor de Aplicación</span>
            <span class="status success">✅ TOMCAT ACTIVO</span>
        </div>
    </div>
    
    <% if (!dbConnected) { %>
    <div class="instructions">
        <h3>🔧 Configurar Base de Datos</h3>
        <p><strong>Error:</strong> <%= errorMessage %></p>
        <p>Para configurar la base de datos, sigue estos pasos:</p>
        
        <ol>
            <li><strong>Iniciar MySQL:</strong> Asegúrate de que MySQL esté ejecutándose</li>
            <li><strong>Crear Base de Datos:</strong> Ejecuta en phpMyAdmin o MySQL CLI:</li>
        </ol>
        
        <div class="code-block">
CREATE DATABASE payflow_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
        </div>
        
        <p><strong>Ubicación de scripts SQL:</strong> <code>database/</code> en el directorio del proyecto</p>
    </div>
    <% } else if (!tablesExist) { %>
    <div class="instructions">
        <h3>📋 Crear Tablas</h3>
        <p>La conexión a la base de datos es exitosa, pero faltan las tablas del sistema.</p>
        <p>Ejecuta los siguientes archivos SQL en orden:</p>
        
        <div class="code-block">
1. 02a_create_usuarios.sql
2. 02b_create_cuentas.sql  
3. 02c_create_transacciones.sql
4. 02d_create_sesiones.sql
5. 03_create_indexes.sql
6. 04_insert_data.sql
        </div>
    </div>
    <% } else { %>
    <div class="instructions" style="background: #e8f5e8; border-left-color: #4caf50;">
        <h3 style="color: #2e7d32;">🎉 ¡Sistema Listo!</h3>
        <p>Todas las configuraciones están correctas. Puedes comenzar a usar PayFlow.</p>
        
        <h4>Usuarios de Prueba:</h4>
        <div class="code-block">
Usuario 1: 123456 / password: test123
Usuario 2: 789012 / password: test456
Usuario 3: 345678 / password: test789
        </div>
    </div>
    <% } %>
    
    <div class="actions">
        <% if (dbConnected && tablesExist) { %>
            <a href="InicioSesion.jsp" class="btn btn-primary">🚀 Iniciar PayFlow</a>
        <% } else { %>
            <a href="javascript:location.reload()" class="btn btn-secondary">🔄 Verificar Nuevamente</a>
        <% } %>
        
        <a href="https://github.com/mysql/mysql-installer-community/releases" target="_blank" class="btn btn-secondary">📥 Descargar MySQL</a>
    </div>
</div>

</body>
</html>