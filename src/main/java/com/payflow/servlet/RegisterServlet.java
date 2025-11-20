package com.payflow.servlet;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;
import com.payflow.dao.FinancialOperationsDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Servlet para manejar el registro de nuevos usuarios
 * Procesa la información del formulario de registro y crea nuevas cuentas
 */
@WebServlet(name = "RegisterServlet", urlPatterns = {"/register", "/signup"})
public class RegisterServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(RegisterServlet.class.getName());
    private FinancialOperationsDAO financialDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.financialDAO = new FinancialOperationsDAO();
        LOGGER.info("RegisterServlet inicializado correctamente");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Redirigir a la página de registro si se accede por GET
        response.sendRedirect("register.jsp");
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validar parámetros de entrada
        if (fullName == null || fullName.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            confirmPassword == null || confirmPassword.trim().isEmpty()) {
            
            request.setAttribute("errorMessage", "Por favor, complete todos los campos obligatorios");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        
        // Validar que las contraseñas coincidan
        if (!password.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "Las contraseñas no coinciden");
            request.setAttribute("fullName", fullName);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        
        // Validar longitud de contraseña
        if (password.length() < 6) {
            request.setAttribute("errorMessage", "La contraseña debe tener al menos 6 caracteres");
            request.setAttribute("fullName", fullName);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        
        // Validar formato de email básico
        if (!email.contains("@") || !email.contains(".")) {
            request.setAttribute("errorMessage", "Por favor, ingrese un email válido");
            request.setAttribute("fullName", fullName);
            request.setAttribute("phone", phone);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        
        try {
            // Intentar registrar el usuario
            int newAccountNumber = financialDAO.registerNewUser(
                fullName.trim(),
                email.trim().toLowerCase(),
                password,
                phone != null ? phone.trim() : null
            );
            
            if (newAccountNumber > 0) {
                // Registro exitoso
                request.setAttribute("successMessage", 
                    "Registro exitoso. Su número de cuenta es: " + newAccountNumber);
                request.setAttribute("accountNumber", newAccountNumber);
                request.getRequestDispatcher("register-success.jsp").forward(request, response);
                
                LOGGER.info("Usuario registrado exitosamente con cuenta: " + newAccountNumber);
                
            } else {
                // Error en el registro
                request.setAttribute("errorMessage", 
                    "Error al crear la cuenta. Es posible que el email ya esté registrado");
                request.setAttribute("fullName", fullName);
                request.setAttribute("phone", phone);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                
                LOGGER.warning("Fallo en registro para email: " + email);
            }
            
        } catch (Exception e) {
            request.setAttribute("errorMessage", 
                "Error interno del sistema. Intente más tarde");
            request.setAttribute("fullName", fullName);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            
            LOGGER.log(Level.SEVERE, "Error inesperado en registro", e);
        }
    }
    
    @Override
    public String getServletInfo() {
        return "Servlet para registro de nuevos usuarios en PayFlow System";
    }
}