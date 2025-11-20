<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PayFlow - Registro de Usuario</title>
    <link rel="stylesheet" href="css/payflow-styles.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body class="register-page">
    <div class="register-container">
        <div class="register-card">
            <div class="register-header">
                <i class="fas fa-university"></i>
                <h1>PayFlow</h1>
                <p>Registro de Nueva Cuenta</p>
            </div>
            
            <form action="register" method="POST" class="register-form" id="registerForm">
                <h2>Crear Cuenta</h2>
                
                <!-- Mostrar mensajes de error -->
                <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
                <% if (errorMessage != null) { %>
                    <div class="alert alert-error">
                        <i class="fas fa-exclamation-triangle"></i>
                        <%= errorMessage %>
                    </div>
                <% } %>
                
                <div class="form-group">
                    <label for="fullName">
                        <i class="fas fa-user"></i>
                        Nombre Completo *
                    </label>
                    <input 
                        type="text" 
                        id="fullName" 
                        name="fullName" 
                        placeholder="Ingrese su nombre completo"
                        value="<%= request.getAttribute("fullName") != null ? request.getAttribute("fullName") : "" %>"
                        required
                        maxlength="100">
                </div>
                
                <div class="form-group">
                    <label for="email">
                        <i class="fas fa-envelope"></i>
                        Correo Electrónico *
                    </label>
                    <input 
                        type="email" 
                        id="email" 
                        name="email" 
                        placeholder="ejemplo@correo.com"
                        value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>"
                        required
                        maxlength="150">
                </div>
                
                <div class="form-group">
                    <label for="phone">
                        <i class="fas fa-phone"></i>
                        Teléfono
                    </label>
                    <input 
                        type="tel" 
                        id="phone" 
                        name="phone" 
                        placeholder="+1-555-0000"
                        value="<%= request.getAttribute("phone") != null ? request.getAttribute("phone") : "" %>"
                        maxlength="20">
                </div>
                
                <div class="form-group">
                    <label for="password">
                        <i class="fas fa-lock"></i>
                        Contraseña *
                    </label>
                    <input 
                        type="password" 
                        id="password" 
                        name="password" 
                        placeholder="Mínimo 6 caracteres"
                        required
                        minlength="6">
                    <div class="password-strength" id="passwordStrength"></div>
                </div>
                
                <div class="form-group">
                    <label for="confirmPassword">
                        <i class="fas fa-lock"></i>
                        Confirmar Contraseña *
                    </label>
                    <input 
                        type="password" 
                        id="confirmPassword" 
                        name="confirmPassword" 
                        placeholder="Repita su contraseña"
                        required
                        minlength="6">
                    <div class="password-match" id="passwordMatch"></div>
                </div>
                
                <div class="form-group checkbox-group">
                    <label for="termsAccepted" class="checkbox-label">
                        <input type="checkbox" id="termsAccepted" name="termsAccepted" required>
                        <span class="checkmark"></span>
                        Acepto los <a href="#" class="link">términos y condiciones</a> del servicio
                    </label>
                </div>
                
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-user-plus"></i>
                    Crear Cuenta
                </button>
                
                <div class="register-footer">
                    <p>¿Ya tiene una cuenta? 
                        <a href="login.jsp" class="link">Inicie sesión aquí</a>
                    </p>
                </div>
            </form>
        </div>
        
        <div class="register-info">
            <h3>Beneficios de PayFlow</h3>
            <ul>
                <li><i class="fas fa-lightning-bolt"></i> Transferencias instantáneas</li>
                <li><i class="fas fa-shield-alt"></i> Máxima seguridad</li>
                <li><i class="fas fa-mobile-alt"></i> Acceso desde cualquier dispositivo</li>
                <li><i class="fas fa-clock"></i> Disponible 24/7</li>
                <li><i class="fas fa-chart-line"></i> Control total de sus finanzas</li>
            </ul>
        </div>
    </div>
    
    <script src="js/payflow-main.js"></script>
    <script>
        // Validación en tiempo real de contraseñas
        document.addEventListener('DOMContentLoaded', function() {
            const password = document.getElementById('password');
            const confirmPassword = document.getElementById('confirmPassword');
            const passwordStrength = document.getElementById('passwordStrength');
            const passwordMatch = document.getElementById('passwordMatch');
            
            password.addEventListener('input', function() {
                const value = this.value;
                let strength = '';
                let className = '';
                
                if (value.length < 6) {
                    strength = 'Demasiado corta';
                    className = 'weak';
                } else if (value.length < 8) {
                    strength = 'Débil';
                    className = 'medium';
                } else if (/(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/.test(value)) {
                    strength = 'Fuerte';
                    className = 'strong';
                } else {
                    strength = 'Media';
                    className = 'medium';
                }
                
                passwordStrength.textContent = strength;
                passwordStrength.className = 'password-strength ' + className;
            });
            
            confirmPassword.addEventListener('input', function() {
                if (this.value && password.value) {
                    if (this.value === password.value) {
                        passwordMatch.textContent = 'Las contraseñas coinciden';
                        passwordMatch.className = 'password-match match';
                    } else {
                        passwordMatch.textContent = 'Las contraseñas no coinciden';
                        passwordMatch.className = 'password-match no-match';
                    }
                } else {
                    passwordMatch.textContent = '';
                }
            });
        });
    </script>
</body>
</html>