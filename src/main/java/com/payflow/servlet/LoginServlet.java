package com.payflow.servlet;

import java.io.IOException;
import java.util.logging.Level;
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
 * Servlet para manejar el inicio de sesión de usuarios
 * Procesa las credenciales y establece la sesión del usuario
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login", "/signin"})
public class LoginServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(LoginServlet.class.getName());
    private FinancialOperationsDAO financialDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.financialDAO = new FinancialOperationsDAO();
        LOGGER.info("LoginServlet inicializado correctamente");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Redirigir a la página de login si se accede por GET
        response.sendRedirect("login.jsp");
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String accountNumberStr = request.getParameter("accountNumber");
        String password = request.getParameter("password");
        
        // Validar parámetros de entrada
        if (accountNumberStr == null || accountNumberStr.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            
            request.setAttribute("errorMessage", "Por favor, complete todos los campos");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        
        try {
            int accountNumber = Integer.parseInt(accountNumberStr.trim());
            
            // Intentar autenticar al usuario
            UserSession userSession = financialDAO.authenticateUser(accountNumber, password);
            
            if (userSession != null) {
                // Crear sesión HTTP
                HttpSession session = request.getSession(true);
                session.setAttribute("userSession", userSession);
                session.setAttribute("loginTime", System.currentTimeMillis());
                session.setMaxInactiveInterval(30 * 60); // 30 minutos
                
                LOGGER.info("Inicio de sesión exitoso para cuenta: " + accountNumber);
                
                // Redirigir al dashboard principal
                response.sendRedirect("dashboard.jsp");
                
            } else {
                // Credenciales inválidas
                request.setAttribute("errorMessage", "Número de cuenta o contraseña incorrectos");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                
                LOGGER.warning("Intento de inicio de sesión fallido para cuenta: " + accountNumber);
            }
            
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "El número de cuenta debe ser numérico");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            
            LOGGER.log(Level.WARNING, "Número de cuenta inválido: " + accountNumberStr, e);
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Error interno del sistema. Intente más tarde");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            
            LOGGER.log(Level.SEVERE, "Error inesperado en login", e);
        }
    }
    
    @Override
    public String getServletInfo() {
        return "Servlet para autenticación de usuarios en PayFlow System";
    }
}