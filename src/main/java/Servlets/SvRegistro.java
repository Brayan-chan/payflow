package Servlets;

import java.io.IOException;
import DAO.MovimientoDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;


@WebServlet(name = "SvResgistro", urlPatterns = {"/SvRegistro"})
public class SvRegistro extends HttpServlet {


    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
    }

   
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
       /* String nombre_1 = request.getParameter("nombr");
        String password_1 = request.getParameter("contra");
        
        if (nombre_1 == "" || password_1 == ""){
            response.sendRedirect("RegistroU.jsp");
            
        }else{
            response.sendRedirect("InicioSesion.jsp");
        }*/
    }


    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String nombre = request.getParameter("nombr");
            String password = request.getParameter("contra");
            String cuentaStr = request.getParameter("cuenta");
            
            // Validar campos vacíos
            if (nombre == null || nombre.trim().isEmpty()) {
                response.sendRedirect("RegistroU.jsp?error=nombre_vacio");
                return;
            }
            
            if (password == null || password.trim().isEmpty()) {
                response.sendRedirect("RegistroU.jsp?error=password_vacio");
                return;
            }
            
            if (cuentaStr == null || cuentaStr.trim().isEmpty()) {
                response.sendRedirect("RegistroU.jsp?error=cuenta_vacia");
                return;
            }
            
            // Validar número de cuenta
            int cuenta;
            try {
                cuenta = Integer.parseInt(cuentaStr.trim());
            } catch (NumberFormatException e) {
                response.sendRedirect("RegistroU.jsp?error=cuenta_invalida");
                return;
            }
            
            // Crear usuario
            MovimientoDAO.crear(nombre.trim(), password, cuenta);
            
            // Redirigir a login con mensaje de éxito
            response.sendRedirect("InicioSesion.jsp?registro=exitoso");
            
        } catch (Exception e) {
            System.err.println("Error en registro: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("RegistroU.jsp?error=interno");
        }
    }
    
    @Override
    public String getServletInfo() {
        return "Short description";
    }

}
