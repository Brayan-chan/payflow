package com.payflow.servlet;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;
import com.payflow.dao.FinancialOperationsDAO;
import com.payflow.model.UserSession;
import com.payflow.model.WithdrawalOperation;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Servlet para manejar las operaciones de retiro de efectivo
 * Procesa las solicitudes de retiro de dinero de las cuentas
 */
@WebServlet(name = "WithdrawalServlet", urlPatterns = {"/withdrawal", "/retiro"})
public class WithdrawalServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(WithdrawalServlet.class.getName());
    private FinancialOperationsDAO financialDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.financialDAO = new FinancialOperationsDAO();
        LOGGER.info("WithdrawalServlet inicializado correctamente");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Verificar que el usuario esté autenticado
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userSession") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        // Mostrar formulario de retiro
        request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Verificar autenticación
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userSession") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        UserSession userSession = (UserSession) session.getAttribute("userSession");
        
        String amountStr = request.getParameter("amount");
        String description = request.getParameter("description");
        
        // Validar parámetros de entrada
        if (amountStr == null || amountStr.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Por favor, ingrese el monto a retirar");
            request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
            return;
        }
        
        try {
            double amount = Double.parseDouble(amountStr.trim());
            
            // Validaciones de negocio
            if (amount <= 0) {
                request.setAttribute("errorMessage", "El monto debe ser mayor a cero");
                request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
                return;
            }
            
            if (!userSession.hasSufficientBalance(amount)) {
                request.setAttribute("errorMessage", "Saldo insuficiente para realizar el retiro");
                request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
                return;
            }
            
            if (!userSession.isWithinDailyLimit(amount)) {
                request.setAttribute("errorMessage", 
                    "El monto excede su límite diario de $" + userSession.getDailyLimit());
                request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
                return;
            }
            
            // Validar límites adicionales para retiros (ejemplo: máximo $2000 por operación)
            final double MAX_WITHDRAWAL_AMOUNT = 2000.0;
            if (amount > MAX_WITHDRAWAL_AMOUNT) {
                request.setAttribute("errorMessage", 
                    "El monto máximo por retiro es $" + MAX_WITHDRAWAL_AMOUNT);
                request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
                return;
            }
            
            // Crear operación de retiro
            WithdrawalOperation withdrawal = new WithdrawalOperation(
                userSession.getAccountNumber(),
                amount,
                description != null && !description.trim().isEmpty() ? 
                    description.trim() : "Retiro de efectivo",
                "Cajero Web" // Ubicación del retiro
            );
            
            // Ejecutar retiro
            double newBalance = financialDAO.executeWithdrawal(withdrawal, userSession.getAvailableBalance());
            
            if (newBalance != userSession.getAvailableBalance()) {
                // Retiro exitoso
                userSession.updateBalance(newBalance);
                session.setAttribute("userSession", userSession);
                
                // Pasar información para mostrar en la confirmación
                request.setAttribute("withdrawalResult", "success");
                request.setAttribute("withdrawalAmount", amount);
                request.setAttribute("newBalance", newBalance);
                request.setAttribute("transactionNumber", withdrawal.getTransactionNumber());
                
                request.getRequestDispatcher("withdrawal-confirmation.jsp").forward(request, response);
                
                LOGGER.info("Retiro exitoso desde cuenta " + userSession.getAccountNumber() + 
                           " por $" + amount);
                
            } else {
                // Error en el retiro
                request.setAttribute("errorMessage", "Error al procesar el retiro. Intente más tarde");
                request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
                
                LOGGER.warning("Fallo en retiro desde cuenta " + userSession.getAccountNumber());
            }
            
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Por favor, ingrese un monto numérico válido");
            request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
            
            LOGGER.log(Level.WARNING, "Monto inválido en retiro: " + amountStr, e);
            
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Error interno del sistema. Intente más tarde");
            request.getRequestDispatcher("withdrawal.jsp").forward(request, response);
            
            LOGGER.log(Level.SEVERE, "Error inesperado en retiro", e);
        }
    }
    
    @Override
    public String getServletInfo() {
        return "Servlet para manejo de retiros en PayFlow System";
    }
}