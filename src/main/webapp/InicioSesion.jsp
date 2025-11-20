<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="CSS/LoginC.css">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <title>Iniciar Sesion</title>
    </head>
    <body>
        <form action="Svinicio" method="GET">
        <h1 class ="title"> Iniciar Sesion </h1>
        
        <%-- Mostrar mensaje de error si existe --%>
        <% 
            String errorMessage = (String) request.getAttribute("errorMessage");
            String registro = request.getParameter("registro");
            
            if (errorMessage != null) {
        %>
            <div style="color: red; background: #ffe6e6; padding: 10px; border-radius: 5px; margin-bottom: 15px; border: 1px solid #ff9999;">
                <%= errorMessage %>
            </div>
        <% } else if ("exitoso".equals(registro)) { %>
            <div style="color: green; background: #e6ffe6; padding: 10px; border-radius: 5px; margin-bottom: 15px; border: 1px solid #99ff99;">
                ¡Registro exitoso! Ahora puedes iniciar sesión con tus credenciales.
            </div>
        <% } %>
        
        <label>
            <input placeholder="Numero de Cuenta" type="text" name="nocuenta" required>
        </label>
        <label>
            <input placeholder="Contraseña" type="password" name="password" required>
        </label>
        <a href="RegistroU.jsp" class="link">No tienes una cuenta</a>

        <button type="submit">Iniciar Sesion</button>
        </form>

    </body>
</html>
