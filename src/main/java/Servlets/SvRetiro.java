package Servlets;

import java.io.IOException;
import DAO.MovimientoDAO;
import Movimientos.DatosSesion;
import Movimientos.Retiro;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


@WebServlet(name = "SvRetiro", urlPatterns = {"/SvRetiro"})
public class SvRetiro extends HttpServlet {

   
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
    }

   
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
       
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
            
            // Validar que el parámetro no sea null o vacío
            if (montoStr == null || montoStr.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Por favor ingresa el monto a retirar");
                request.getRequestDispatcher("Retiro.jsp").forward(request, response);
                return;
            }
            
            // Convertir y validar monto
            double cantidadRetirar;
            try {
                cantidadRetirar = Double.parseDouble(montoStr.trim());
                if (cantidadRetirar <= 0) {
                    request.setAttribute("errorMessage", "El monto debe ser mayor a cero");
                    request.getRequestDispatcher("Retiro.jsp").forward(request, response);
                    return;
                }
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "El monto debe ser un número válido");
                request.getRequestDispatcher("Retiro.jsp").forward(request, response);
                return;
            }
            
            // Obtener datos del usuario de la sesión
            DatosSesion usuario = (DatosSesion) session.getAttribute("datosUsuario");
            
            // Validar saldo suficiente
            if (cantidadRetirar > usuario.getSaldo()) {
                request.setAttribute("errorMessage", "Saldo insuficiente para realizar el retiro");
                request.getRequestDispatcher("Retiro.jsp").forward(request, response);
                return;
            }
            
            // Crear objeto de retiro
            Retiro retiro = new Retiro(usuario.getNoCuenta(), cantidadRetirar);
            
            // Realizar retiro
            MovimientoDAO dao = new MovimientoDAO();
            double saldoNuevo = dao.Retiro(retiro, usuario.getSaldo());
            
            // Actualizar sesión con nuevo saldo
            usuario.setSaldo(saldoNuevo);
            session.setAttribute("datosUsuario", usuario);
            
            // Redirigir a confirmación
            request.setAttribute("retiro", retiro);
            request.setAttribute("saldoAnterior", usuario.getSaldo() + cantidadRetirar);
            request.setAttribute("saldoNuevo", saldoNuevo);
            request.getRequestDispatcher("RetiroConfirmacion.jsp").forward(request, response);
            
        } catch (Exception e) {
            System.err.println("Error en retiro: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "Error interno del servidor. Por favor intenta más tarde.");
            request.getRequestDispatcher("Retiro.jsp").forward(request, response);
        }
    }

    @Override
    public String getServletInfo() {
        return "Short description";
    }

}
