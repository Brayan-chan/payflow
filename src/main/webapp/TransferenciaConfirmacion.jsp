<%@page import="Movimientos.DatosSesion"%>
<%@page import="Movimientos.Transferencia"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="CSS/LoginA.css">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <title>Transferencia Exitosa</title>
    </head>
    <body>
        <%
        DatosSesion datos = (DatosSesion) session.getAttribute("datosUsuario");
        Transferencia transferencia = (Transferencia) request.getAttribute("transferencia");
        Double saldoAnterior = (Double) request.getAttribute("saldoAnterior");
        Double saldoNuevo = (Double) request.getAttribute("saldoNuevo");
        
        if (datos != null && transferencia != null) {
        %>
        
        <div class="container">
            <h1 class="title">Transferencia Exitosa</h1>
            
            <div class="transfer-details">
                <h2>Detalles de la Transferencia</h2>
                <p><strong>Cantidad transferida:</strong> $<%=String.format("%.2f", transferencia.getMonto())%></p>
                <p><strong>Cuenta destino:</strong> <%=transferencia.getCuentaDestino()%></p>
                <p><strong>Tu cuenta:</strong> <%=transferencia.getCuentaOrigen()%></p>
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
                <a href="Transferencia.jsp" class="btn">Nueva Transferencia</a>
            </div>
        </div>
        
        <% 
        } else {
        %>
            <div class="error">
                <h1>Error</h1>
                <p>No se encontraron datos de la transferencia.</p>
                <a href="Menu.jsp" class="link">Regresar al Menú</a>
            </div>
        <% 
        }
        %>

    </body>
</html>
