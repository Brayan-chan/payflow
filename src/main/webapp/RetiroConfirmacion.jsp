<%@page import="Movimientos.DatosSesion"%>
<%@page import="Movimientos.Retiro"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="CSS/LoginA.css">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <title>Retiro Exitoso</title>
    </head>
    <body>
        <%
        DatosSesion datos = (DatosSesion) session.getAttribute("datosUsuario");
        Retiro retiro = (Retiro) request.getAttribute("retiro");
        Double saldoAnterior = (Double) request.getAttribute("saldoAnterior");
        Double saldoNuevo = (Double) request.getAttribute("saldoNuevo");
        
        if (datos != null && retiro != null) {
        %>
        
        <div class="container">
            <h1 class="title">Retiro Exitoso</h1>
            
            <div class="withdrawal-details">
                <h2>Detalles del Retiro</h2>
                <p><strong>Cantidad retirada:</strong> $<%=String.format("%.2f", retiro.getCantidad())%></p>
                <p><strong>De la cuenta:</strong> <%=retiro.getNoCuenta()%></p>
            </div>
            
            <div class="balance-info">
                <h2>Información de Saldos</h2>
                <% if (saldoAnterior != null && saldoNuevo != null) { %>
                    <p><strong>Saldo anterior:</strong> $<%=String.format("%.2f", saldoAnterior)%></p>
                    <p><strong>Saldo actual:</strong> $<%=String.format("%.2f", saldoNuevo)%></p>
                <% } else { %>
                    <p><strong>Tu saldo actual:</strong> $<%=String.format("%.2f", datos.getSaldo())%></p>
                <% } %>
            </div>
            
            <div class="actions">
                <a href="Menu.jsp" class="btn">Regresar al Menú</a>
                <a href="Retiro.jsp" class="btn">Nuevo Retiro</a>
            </div>
        </div>
        
        <% 
        } else {
        %>
            <div class="error">
                <h1>Error</h1>
                <p>No se encontraron datos del retiro.</p>
                <a href="Menu.jsp" class="link">Regresar al Menú</a>
            </div>
        <% 
        }
        %>

    </body>
</html>
