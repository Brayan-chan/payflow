<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PayFlow - Inicio de Sesión</title>
    <link rel="stylesheet" href="css/payflow-styles.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body class="login-page">
    <div class="login-container">
        <div class="login-card">
            <div class="login-header">
                <i class="fas fa-university"></i>
                <h1>PayFlow</h1>
                <p>Sistema de Transferencias Financieras</p>
            </div>
            
            <form action="login" method="POST" class="login-form">
                <h2>Iniciar Sesión</h2>
                
                <!-- Mostrar mensajes de error -->
                <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
                <% if (errorMessage != null) { %>
                    <div class="alert alert-error">
                        <i class="fas fa-exclamation-triangle"></i>
                        <%= errorMessage %>
                    </div>
                <% } %>
                
                <!-- Mostrar mensaje de logout -->
                <% String logoutMessage = (String) request.getAttribute("logoutMessage"); %>
                <% if (logoutMessage != null) { %>
                    <div class="alert alert-success">
                        <i class="fas fa-check-circle"></i>
                        <%= logoutMessage %>
                    </div>
                <% } %>
                
                <div class="form-group">
                    <label for="accountNumber">
                        <i class="fas fa-user"></i>
                        Número de Cuenta
                    </label>
                    <input 
                        type="text" 
                        id="accountNumber" 
                        name="accountNumber" 
                        placeholder="Ingrese su número de cuenta"
                        required
                        maxlength="10">
                </div>
                
                <div class="form-group">
                    <label for="password">
                        <i class="fas fa-lock"></i>
                        Contraseña
                    </label>
                    <input 
                        type="password" 
                        id="password" 
                        name="password" 
                        placeholder="Ingrese su contraseña"
                        required
                        minlength="6">
                </div>
                
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-sign-in-alt"></i>
                    Ingresar
                </button>
                
                <div class="login-footer">
                    <p>¿No tiene una cuenta? 
                        <a href="register.jsp" class="link">Regístrese aquí</a>
                    </p>
                </div>
            </form>
        </div>
        
        <div class="login-info">
            <h3>Acceso Seguro</h3>
            <ul>
                <li><i class="fas fa-shield-alt"></i> Conexión encriptada SSL</li>
                <li><i class="fas fa-clock"></i> Sesión expira en 30 minutos</li>
                <li><i class="fas fa-mobile-alt"></i> Compatible con dispositivos móviles</li>
            </ul>
        </div>
    </div>
    
    <script src="js/payflow-main.js"></script>
</body>
</html>