<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="CSS/LoginA.css">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <title>Registro</title>
    </head>
    <body>
        <form action="SvRegistro" method="POST">
        <h1 class ="title"> Registrate </h1>
        
        <%-- Mostrar mensaje de error si existe --%>
        <% 
            String error = request.getParameter("error");
            if (error != null) {
                String mensaje = "";
                switch(error) {
                    case "nombre_vacio": mensaje = "Por favor ingresa tu nombre"; break;
                    case "password_vacio": mensaje = "Por favor crea una contraseña"; break;
                    case "cuenta_vacia": mensaje = "Por favor ingresa tu número de cuenta"; break;
                    case "cuenta_invalida": mensaje = "El número de cuenta debe contener solo dígitos"; break;
                    case "interno": mensaje = "Error interno del servidor. Inténtalo más tarde."; break;
                    default: mensaje = "Error desconocido";
                }
        %>
            <div style="color: red; background: #ffe6e6; padding: 10px; border-radius: 5px; margin-bottom: 15px; border: 1px solid #ff9999;">
                <%= mensaje %>
            </div>
        <% } %>
        
        <label>
            <input placeholder="Ingresa tu nombre" type="text" name="nombr" required>
        </label>
        <label>
            <input placeholder="Número de cuenta (6 dígitos)" type="text" name="cuenta" pattern="[0-9]{6}" required>
        </label>
        <label>
            <input placeholder="Crea una contraseña" type="password" name="contra" required>
        </label>
        
        <a href="InicioSesion.jsp" class="link">¿Ya tienes una cuenta?</a>

        <button type="submit">Registrarse</button>
        </form>

    </body>
</html>