<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="CSS/LoginC.css">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <title>Transferir Dinero</title>
    </head>
    <body>
        <form action="SvTransferencia" method="POST">
        <h1 class="title">Transferir a una Cuenta</h1>
        
        <%-- Mostrar mensaje de error si existe --%>
        <% 
            String errorMessage = (String) request.getAttribute("errorMessage");
            if (errorMessage != null) {
        %>
            <div style="color: red; background: #ffe6e6; padding: 10px; border-radius: 5px; margin-bottom: 15px; border: 1px solid #ff9999;">
                <%= errorMessage %>
            </div>
        <% } %>
        
        <br>
        <p>
        <label>Ingrese la cuenta a transferir: 
            <input placeholder="Cuenta del receptor (6 dígitos)" type="text" name="nocuenta" required pattern="[0-9]{6}"> 
        </label> 
        </p>
        <br>
        <p>
        <label>Ingrese la cantidad a transferir: 
            <input placeholder="Cantidad" type="number" name="cantidad" min="0.01" step="0.01" required> 
        </label> 
        </p>
        <br>
        <button type="submit">Transferir Dinero</button>
        <br><br>
        <a href="Menu.jsp" class="link">Volver al menú</a>
        </form>
    </body>
</html>
    
</html>
