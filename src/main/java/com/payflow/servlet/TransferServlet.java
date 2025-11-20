package com.payflow.servlet;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;
import com.payflow.dao.FinancialOperationsDAO;
import com.payflow.model.TransferOperation;
import com.payflow.model.UserSession;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Servlet para manejar las transferencias entre cuentas
 * Procesa las operaciones de transferencia de dinero
 */
@WebServlet(name = "TransferServlet", urlPatterns = {"/transfer", "/transferencia"})
public class TransferServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(TransferServlet.class.getName());
    private FinancialOperationsDAO financialDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        this.financialDAO = new FinancialOperationsDAO();
        LOGGER.info("TransferServlet inicializado correctamente");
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
        
        // Mostrar formulario de transferencia
        request.getRequestDispatcher("transfer.jsp").forward(request, response);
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
        
        String destinationAccountStr = request.getParameter("destinationAccount");
        String amountStr = request.getParameter("amount");
        String description = request.getParameter("description");
        
        // Validar parámetros de entrada
        if (destinationAccountStr == null || destinationAccountStr.trim().isEmpty() ||
            amountStr == null || amountStr.trim().isEmpty()) {
            
            request.setAttribute("errorMessage", "Por favor, complete todos los campos obligatorios");
            request.getRequestDispatcher("transfer.jsp").forward(request, response);
            return;
        }
        
        try {
            int destinationAccount = Integer.parseInt(destinationAccountStr.trim());
            double amount = Double.parseDouble(amountStr.trim());
            
            // Validaciones de negocio
            if (amount <= 0) {
                request.setAttribute("errorMessage", "El monto debe ser mayor a cero");
                request.getRequestDispatcher("transfer.jsp").forward(request, response);
                return;
            }
            
            if (destinationAccount == userSession.getAccountNumber()) {
                request.setAttribute("errorMessage", "No puede transferir a su propia cuenta");
                request.getRequestDispatcher("transfer.jsp").forward(request, response);
                return;
            }
            
            if (!userSession.hasSufficientBalance(amount)) {
                request.setAttribute("errorMessage", "Saldo insuficiente para realizar la transferencia");
                request.getRequestDispatcher("transfer.jsp").forward(request, response);
                return;
            }
            
            if (!userSession.isWithinDailyLimit(amount)) {
                request.setAttribute("errorMessage", 
                    "El monto excede su límite diario de $" + userSession.getDailyLimit());
                request.getRequestDispatcher("transfer.jsp").forward(request, response);
                return;
            }
            
            // Verificar que la cuenta destino existe
            if (!financialDAO.accountExists(destinationAccount)) {
                request.setAttribute("errorMessage", "La cuenta destino no existe");
                request.getRequestDispatcher("transfer.jsp").forward(request, response);
                return;
            }
            
            // Crear operación de transferencia
            TransferOperation transfer = new TransferOperation(
                userSession.getAccountNumber(),
                destinationAccount,
                amount,
                description != null && !description.trim().isEmpty() ? 
                    description.trim() : "Transferencia entre cuentas"
            );
            
            // Ejecutar transferencia
            double newBalance = financialDAO.executeTransfer(transfer, userSession.getAvailableBalance());
            
            if (newBalance != userSession.getAvailableBalance()) {
                // Transferencia exitosa
                userSession.updateBalance(newBalance);
                session.setAttribute("userSession", userSession);
                
                // Pasar información para mostrar en la confirmación
                request.setAttribute("transferResult", "success");
                request.setAttribute("destinationAccount", destinationAccount);
                request.setAttribute("transferAmount", amount);
                request.setAttribute("newBalance", newBalance);
                request.setAttribute("transactionNumber", transfer.getTransactionNumber());
                
                request.getRequestDispatcher("transfer-confirmation.jsp").forward(request, response);
                
                LOGGER.info("Transferencia exitosa desde cuenta " + userSession.getAccountNumber() + 
                           " hacia cuenta " + destinationAccount + " por $" + amount);
                
            } else {
                // Error en la transferencia
                request.setAttribute("errorMessage", "Error al procesar la transferencia. Intente más tarde");
                request.getRequestDispatcher("transfer.jsp").forward(request, response);
                
                LOGGER.warning("Fallo en transferencia desde cuenta " + userSession.getAccountNumber());
            }
            
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Por favor, ingrese valores numéricos válidos");
            request.getRequestDispatcher("transfer.jsp").forward(request, response);
            
            LOGGER.log(Level.WARNING, "Valores numéricos inválidos en transferencia", e);
            
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Error interno del sistema. Intente más tarde");
            request.getRequestDispatcher("transfer.jsp").forward(request, response);
            
            LOGGER.log(Level.SEVERE, "Error inesperado en transferencia", e);
        }
    }
    
    @Override
    public String getServletInfo() {
        return "Servlet para manejo de transferencias en PayFlow System";
    }
}