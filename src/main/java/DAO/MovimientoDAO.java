package DAO;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import Movimientos.DatosSesion;

/**
 *
 * @author octav
 */
public class MovimientoDAO implements Movimiento {
    
    private static final String URL = "jdbc:mysql://localhost:3306/payflow_db";
    private static final String USER = "root";
    private static final String PASS = "";
    
    
    public static void crear(String Nombre, String Contrasena, int NoCuenta){
        PreparedStatement PT = null;
        String sql = "INSERT INTO usuarios (nombre_completo, numero_cuenta, password_hash) VALUES (?, ?, ?)";
        Connection con = null;
        try{
            con = DBconnect.conectar();
       
            PT = con.prepareStatement(sql);
            PT.setString(1, Nombre);
            PT.setInt(2, NoCuenta);
            PT.setString(3, Contrasena);    
            PT.executeUpdate();
            
            // Crear cuenta financiera asociada
            String sqlCuenta = "INSERT INTO cuentas_financieras (numero_cuenta, saldo_disponible) VALUES (?, ?)";
            PT = con.prepareStatement(sqlCuenta);
            PT.setInt(1, NoCuenta);
            PT.setDouble(2, 0.0);
            PT.executeUpdate();
            
        }catch(Exception e){
            System.err.println("Error al crear usuario: " + e.getMessage());
        }
    }
    
    
    
    
    public static void actualizarFinalizar(String Nombre, String Contrasena, int NoCuenta, Double Saldo){
        //Aquí va el codigo para actualizar en la db los datos de la sesion antes de destruirlo
    }
    
    
    
    

    @Override
    public double Transferencia(Movimientos.Transferencia transferencia, double saldo) {
        try {
            // Intentar conexión
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException ex) {

        }

        try (Connection con = DriverManager.getConnection(URL, USER, PASS)) {
            if (transferencia.getSaldo() <= saldo) {
                double SaldoOrigen = this.RestarSaldo(saldo, transferencia.getSaldo());
                String sql = "SELECT saldo_disponible FROM cuentas_financieras WHERE numero_cuenta = ?";
                PreparedStatement pstmt = con.prepareStatement(sql);
                pstmt.setInt(1, transferencia.getNocuentaDestino());
                ResultSet rs = pstmt.executeQuery();
                if (rs.next()) {
                    double SaldoOriginalDestino = rs.getDouble("saldo_disponible");
                    double SaldoNuevoDestino = this.SumarSaldo(SaldoOriginalDestino, transferencia.getSaldo());

                    sql = "UPDATE cuentas_financieras SET saldo_disponible = ? WHERE numero_cuenta = ?";

                    // Preparar la sentencia
                    pstmt = con.prepareStatement(sql);
                    pstmt.setDouble(1, SaldoOrigen); // primer parámetro: nuevo saldo
                    pstmt.setInt(2, transferencia.getNocuenta());// segundo parámetro: número de cuenta

                    // Ejecutar la actualización
                    pstmt.executeUpdate();
                    
                    sql = "UPDATE cuentas_financieras SET saldo_disponible = ? WHERE numero_cuenta = ?";

                    // Preparar la sentencia
                    pstmt = con.prepareStatement(sql);
                    pstmt.setDouble(1, SaldoNuevoDestino); // primer parámetro: nuevo saldo
                    pstmt.setInt(2, transferencia.getNocuentaDestino());// segundo parámetro: número de cuenta

                    // Ejecutar la actualización
                    pstmt.executeUpdate();
                    
                    // Registrar transacción
                    sql = "INSERT INTO historial_transacciones (numero_transaccion, cuenta_origen, cuenta_destino, tipo_operacion, monto_operacion, saldo_anterior, saldo_posterior) VALUES (?, ?, ?, 'transferencia', ?, ?, ?)";
                    pstmt = con.prepareStatement(sql);
                    String numeroTransaccion = "TF" + System.currentTimeMillis();
                    pstmt.setString(1, numeroTransaccion);
                    pstmt.setInt(2, transferencia.getNocuenta());
                    pstmt.setInt(3, transferencia.getNocuentaDestino());
                    pstmt.setDouble(4, transferencia.getSaldo());
                    pstmt.setDouble(5, saldo);
                    pstmt.setDouble(6, SaldoOrigen);
                    pstmt.executeUpdate();
                    
                    return SaldoOrigen;
                }

            }
        } catch (SQLException e) {

        }
        return saldo;
    }

    @Override
    public double Retiro(Movimientos.Retiro retiro, double saldo) {
        try {
            // Intentar conexión
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException ex) {

        }

        try (Connection con = DriverManager.getConnection(URL, USER, PASS)) {
            if (retiro.getSaldo() <= saldo) {
                double NuevoSaldo = this.RestarSaldo(saldo, retiro.getSaldo());

                // Consulta SQL con parámetro
                String sql = "UPDATE cuentas_financieras SET saldo_disponible = ? WHERE numero_cuenta = ?";

                // Preparar la sentencia
                PreparedStatement pstmt = con.prepareStatement(sql);
                pstmt.setDouble(1, NuevoSaldo); // primer parámetro: nuevo saldo
                pstmt.setInt(2, retiro.getNoCuenta());// segundo parámetro: número de cuenta

                // Ejecutar la actualización
                pstmt.executeUpdate();
                
                // Registrar transacción
                sql = "INSERT INTO historial_transacciones (numero_transaccion, cuenta_origen, tipo_operacion, monto_operacion, saldo_anterior, saldo_posterior) VALUES (?, ?, 'retiro', ?, ?, ?)";
                pstmt = con.prepareStatement(sql);
                String numeroTransaccion = "RT" + System.currentTimeMillis();
                pstmt.setString(1, numeroTransaccion);
                pstmt.setInt(2, retiro.getNoCuenta());
                pstmt.setDouble(3, retiro.getSaldo());
                pstmt.setDouble(4, saldo);
                pstmt.setDouble(5, NuevoSaldo);
                pstmt.executeUpdate();

                return NuevoSaldo;
            }
        } catch (SQLException e) {

        }
        return saldo;
    }

    @Override
    public DatosSesion Consulta(int NoCuenta, String Contraseña) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException ex) {

        }

        try (Connection con = DriverManager.getConnection(URL, USER, PASS)) {

            // 1. Verificar contraseña
            String sql = "SELECT password_hash FROM usuarios WHERE numero_cuenta = ?";
            PreparedStatement pstmt = con.prepareStatement(sql);
            pstmt.setInt(1, NoCuenta);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                String consultaContraseña = rs.getString("password_hash");
                if (consultaContraseña.equals(Contraseña)) {

                    // 2. Obtener nombre
                    sql = "SELECT nombre_completo FROM usuarios WHERE numero_cuenta = ?";
                    pstmt = con.prepareStatement(sql);
                    pstmt.setInt(1, NoCuenta);
                    rs = pstmt.executeQuery();
                    String nombre = rs.next() ? rs.getString("nombre_completo") : "Desconocido";

                    // 3. Obtener saldo
                    sql = "SELECT saldo_disponible FROM cuentas_financieras WHERE numero_cuenta = ?";
                    pstmt = con.prepareStatement(sql);
                    pstmt.setInt(1, NoCuenta);
                    rs = pstmt.executeQuery();
                    double saldo = rs.next() ? rs.getDouble("saldo_disponible") : 0.0;

                    DatosSesion datos = new DatosSesion(NoCuenta, saldo, nombre);
                    return datos;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error en retiro: " + e.getMessage());
        }

        return null;
    }
    
    // Métodos auxiliares para cálculos
    public double RestarSaldo(double saldo, double costo) {
        return saldo - costo;
    }

    public double SumarSaldo(double saldo, double agregado) {
        return saldo + agregado;
    }
}
