package com.payflow.servlet;

import java.io.IOException;
import java.util.logging.Logger;
import com.payflow.dao.FinancialOperationsDAO;
import com.payflow.model.UserSession;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Servlet para manejar el cierre de sesión de usuarios
 * Limpia la sesión y actualiza los registros de auditoría
 */
@WebServlet(name = "LogoutServlet", urlPatterns = {"/logout", "/cerrar-sesion"})
public class LogoutServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(LogoutServlet.class.getName());
    private FinancialOperationsDAO financialDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.financialDAO = new FinancialOperationsDAO();
        LOGGER.info("LogoutServlet inicializado correctamente");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processLogout(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processLogout(request, response);
    }
    
    /**
     * Procesa el cierre de sesión del usuario
     */
    private void processLogout(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        
        if (session != null) {
            UserSession userSession = (UserSession) session.getAttribute("userSession");
            
            if (userSession != null) {
                try {
                    // Actualizar registro de sesión en la base de datos
                    financialDAO.updateSessionOnLogout(userSession);
                    
                    LOGGER.info("Sesión cerrada para cuenta: " + userSession.getAccountNumber());
                    
                } catch (Exception e) {
                    LOGGER.warning("Error al actualizar sesión en logout: " + e.getMessage());
                    // No bloqueamos el logout por este error
                }
            }
            
            // Invalidar la sesión HTTP
            session.invalidate();
        }
        
        // Redirigir a la página de login con mensaje de confirmación
        request.setAttribute("logoutMessage", "Su sesión ha sido cerrada exitosamente");
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
    
    @Override
    public String getServletInfo() {
        return "Servlet para cierre de sesión en PayFlow System";
    }
}