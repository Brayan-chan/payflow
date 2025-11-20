<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ page import="com.payflow.model.UserSession" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PayFlow - Panel Principal</title>
    <link rel="stylesheet" href="css/payflow-styles.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body class="dashboard-page">
    <%
        UserSession userSession = (UserSession) session.getAttribute("userSession");
        if (userSession == null) {
            response.sendRedirect("login.jsp");
            return;
        }
    %>
    
    <header class="app-header">
        <div class="header-content">
            <div class="logo">
                <i class="fas fa-university"></i>
                <span>PayFlow</span>
            </div>
            <div class="user-info">
                <span>Bienvenido, <%= userSession.getFullName() %></span>
                <a href="logout" class="btn btn-outline">
                    <i class="fas fa-sign-out-alt"></i>
                    Cerrar Sesión
                </a>
            </div>
        </div>
    </header>
    
    <div class="dashboard-container">
        <aside class="sidebar">
            <nav class="sidebar-nav">
                <ul>
                    <li><a href="dashboard.jsp" class="active"><i class="fas fa-home"></i> Inicio</a></li>
                    <li><a href="transfer.jsp"><i class="fas fa-exchange-alt"></i> Transferir</a></li>
                    <li><a href="withdrawal.jsp"><i class="fas fa-money-bill-wave"></i> Retirar</a></li>
                    <li><a href="balance.jsp"><i class="fas fa-wallet"></i> Consultar Saldo</a></li>
                    <li><a href="history.jsp"><i class="fas fa-history"></i> Historial</a></li>
                </ul>
            </nav>
        </aside>
        
        <main class="main-content">
            <div class="dashboard-welcome">
                <h1>Panel Principal</h1>
                <p>Gestione sus transacciones financieras de forma segura</p>
            </div>
            
            <!-- Tarjeta de saldo -->
            <div class="balance-card">
                <div class="balance-header">
                    <h3>Saldo Disponible</h3>
                    <div class="account-info">
                        Cuenta: <%= userSession.getAccountNumber() %>
                    </div>
                </div>
                <div class="balance-amount">
                    $<%= String.format("%.2f", userSession.getAvailableBalance()) %>
                </div>
                <div class="balance-footer">
                    <div class="account-type">
                        <i class="fas fa-credit-card"></i>
                        Tipo: <%= userSession.getAccountType() != null ? userSession.getAccountType().toUpperCase() : "AHORRO" %>
                    </div>
                    <div class="daily-limit">
                        <i class="fas fa-shield-alt"></i>
                        Límite diario: $<%= String.format("%.2f", userSession.getDailyLimit()) %>
                    </div>
                </div>
            </div>
            
            <!-- Acciones rápidas -->
            <div class="quick-actions">
                <h3>Acciones Rápidas</h3>
                <div class="action-grid">
                    <a href="transfer.jsp" class="action-card transfer">
                        <div class="action-icon">
                            <i class="fas fa-exchange-alt"></i>
                        </div>
                        <div class="action-content">
                            <h4>Transferir Dinero</h4>
                            <p>Envíe dinero a otra cuenta</p>
                        </div>
                    </a>
                    
                    <a href="withdrawal.jsp" class="action-card withdrawal">
                        <div class="action-icon">
                            <i class="fas fa-money-bill-wave"></i>
                        </div>
                        <div class="action-content">
                            <h4>Retirar Efectivo</h4>
                            <p>Retire dinero de su cuenta</p>
                        </div>
                    </a>
                    
                    <a href="balance.jsp" class="action-card balance">
                        <div class="action-icon">
                            <i class="fas fa-wallet"></i>
                        </div>
                        <div class="action-content">
                            <h4>Consultar Saldo</h4>
                            <p>Vea el estado de su cuenta</p>
                        </div>
                    </a>
                    
                    <a href="history.jsp" class="action-card history">
                        <div class="action-icon">
                            <i class="fas fa-history"></i>
                        </div>
                        <div class="action-content">
                            <h4>Ver Historial</h4>
                            <p>Consulte sus transacciones</p>
                        </div>
                    </a>
                </div>
            </div>
            
            <!-- Información de seguridad -->
            <div class="security-info">
                <h3><i class="fas fa-shield-alt"></i> Información de Seguridad</h3>
                <div class="security-tips">
                    <div class="tip">
                        <i class="fas fa-lock"></i>
                        <p>Su sesión expirará automáticamente por seguridad</p>
                    </div>
                    <div class="tip">
                        <i class="fas fa-eye-slash"></i>
                        <p>Nunca comparta sus credenciales de acceso</p>
                    </div>
                    <div class="tip">
                        <i class="fas fa-mobile-alt"></i>
                        <p>Verifique siempre la URL en su navegador</p>
                    </div>
                </div>
            </div>
        </main>
    </div>
    
    <script src="js/payflow-main.js"></script>
</body>
</html>