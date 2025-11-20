package Servlets;

import java.io.IOException;
import DAO.MovimientoDAO;
import Movimientos.DatosSesion;
import Movimientos.Transferencia;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


@WebServlet(name = "SvTransferencia", urlPatterns = {"/SvTransferencia"})
public class SvTransferencia extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        }
    

    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            // Verificar sesión activa
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("datosUsuario") == null) {
                response.sendRedirect("InicioSesion.jsp?error=sesion_expirada");
                return;
            }
            
            // Obtener parámetros
            String montoStr = request.getParameter("cantidad");
            String cuentaStr = request.getParameter("nocuenta");
            
            // Validar que los parámetros no sean null o vacíos
            if (montoStr == null || montoStr.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Por favor ingresa el monto a transferir");
                request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                return;
            }
            
            if (cuentaStr == null || cuentaStr.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Por favor ingresa el número de cuenta destino");
                request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                return;
            }
            
            // Convertir y validar valores
            double cantidadTransferir;
            int cuentaDestino;
            
            try {
                cantidadTransferir = Double.parseDouble(montoStr.trim());
                if (cantidadTransferir <= 0) {
                    request.setAttribute("errorMessage", "El monto debe ser mayor a cero");
                    request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                    return;
                }
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "El monto debe ser un número válido");
                request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                return;
            }
            
            try {
                cuentaDestino = Integer.parseInt(cuentaStr.trim());
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "El número de cuenta debe contener solo dígitos");
                request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                return;
            }
            
            // Obtener datos del usuario de la sesión
            DatosSesion usuario = (DatosSesion) session.getAttribute("datosUsuario");
            
            // Validar que no se transfiera a la misma cuenta
            if (usuario.getNoCuenta() == cuentaDestino) {
                request.setAttribute("errorMessage", "No puedes transferir a tu propia cuenta");
                request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                return;
            }
            
            // Validar saldo suficiente
            if (cantidadTransferir > usuario.getSaldo()) {
                request.setAttribute("errorMessage", "Saldo insuficiente para realizar la transferencia");
                request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
                return;
            }
            
            // Crear objeto de transferencia
            Transferencia transferencia = new Transferencia(cantidadTransferir, usuario.getNoCuenta(), cuentaDestino);
            
            // Guardar saldo anterior antes de la transferencia
            double saldoAnterior = usuario.getSaldo();
            
            // Realizar transferencia
            MovimientoDAO dao = new MovimientoDAO();
            double saldoNuevo = dao.Transferencia(transferencia, usuario.getSaldo());
            
            // Actualizar sesión con nuevo saldo
            usuario.setSaldo(saldoNuevo);
            session.setAttribute("datosUsuario", usuario);
            
            // Redirigir a confirmación con datos de la transferencia
            request.setAttribute("transferencia", transferencia);
            request.setAttribute("saldoAnterior", saldoAnterior);
            request.setAttribute("saldoNuevo", saldoNuevo);
            request.getRequestDispatcher("TransferenciaConfirmacion.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.err.println("Error en transferencia: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "Error interno del servidor. Por favor intenta más tarde.");
            request.getRequestDispatcher("Transferencia.jsp").forward(request, response);
        }
    }

    @Override
    public String getServletInfo() {
        return "Short description";
    }

}
