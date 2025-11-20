package Servlets;

import java.io.IOException;
import DAO.MovimientoDAO;
import Movimientos.DatosSesion;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


@WebServlet(name = "Svinicio", urlPatterns = {"/Svinicio"})
public class Svinicio extends HttpServlet {
    
    //private static final String URL = "jdbc:mysql://localhost:3306/banco_db?useSSL=false&serverTimezone=UTC";
    //private static final String USER = "root";
    //private static final String PASS = "";
    

    
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try{
            String nocuentaStr = request.getParameter("nocuenta");
            String contraseña = request.getParameter("password");
            
            // Validar que los campos no estén vacíos
            if (nocuentaStr == null || nocuentaStr.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Por favor ingresa tu número de cuenta");
                RequestDispatcher rd = request.getRequestDispatcher("InicioSesion.jsp");
                rd.forward(request, response);
                return;
            }
            
            if (contraseña == null || contraseña.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Por favor ingresa tu contraseña");
                RequestDispatcher rd = request.getRequestDispatcher("InicioSesion.jsp");
                rd.forward(request, response);
                return;
            }

            int Nocuenta = Integer.parseInt(nocuentaStr.trim());
            
            MovimientoDAO DAO = new MovimientoDAO();
            DatosSesion datos = DAO.Consulta(Nocuenta, contraseña);
            
            if (datos != null) {
                // Login exitoso
                HttpSession session = request.getSession(true);
                session.setAttribute("datosUsuario", datos);
                RequestDispatcher rd = request.getRequestDispatcher("Menu.jsp");
                rd.forward(request, response);
            } else {
                // Credenciales inválidas
                request.setAttribute("errorMessage", "Número de cuenta o contraseña incorrectos");
                RequestDispatcher rd = request.getRequestDispatcher("InicioSesion.jsp");
                rd.forward(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "El número de cuenta debe contener solo dígitos");
            RequestDispatcher rd = request.getRequestDispatcher("InicioSesion.jsp");
            rd.forward(request, response);
        } catch (Exception e) {
            System.err.println("Error en login: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "Error interno del servidor. Por favor intenta más tarde.");
            RequestDispatcher rd = request.getRequestDispatcher("InicioSesion.jsp");
            rd.forward(request, response);
        }
    }
    

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        //String Usuario = request.getParameter("Usua");
        //String Contrasena = request.getParameter("Contra");
        
        //System.out.println("Usario: "+Usuario);
        //System.out.println("Contrasena: "+Contrasena);
    }


    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
