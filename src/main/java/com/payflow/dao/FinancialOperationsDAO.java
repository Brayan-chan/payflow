package com.payflow.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Random;
import java.util.logging.Level;
import java.util.logging.Logger;
import com.payflow.config.DatabaseManager;
import com.payflow.model.TransferOperation;
import com.payflow.model.UserSession;
import com.payflow.model.WithdrawalOperation;

/**
 * Implementación del DAO para operaciones financieras
 * Maneja todas las interacciones con la base de datos
 */
public class FinancialOperationsDAO implements FinancialOperations {
    
    private static final Logger LOGGER = Logger.getLogger(FinancialOperationsDAO.class.getName());
    private final DatabaseManager dbManager;
    private final Random random;
    
    public FinancialOperationsDAO() {
        this.dbManager = DatabaseManager.getInstance();
        this.random = new Random();
    }
    
    @Override
    public UserSession authenticateUser(int accountNumber, String password) {
        String queryUser = "SELECT u.numero_cuenta, u.nombre_completo, u.email, u.telefono, " +
                          "cf.saldo_disponible, cf.tipo_cuenta, cf.limite_diario " +
                          "FROM usuarios u " +
                          "JOIN cuentas_financieras cf ON u.numero_cuenta = cf.numero_cuenta " +
                          "WHERE u.numero_cuenta = ? AND u.password_hash = ? AND u.estado = 'activo'";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement stmt = conn.prepareStatement(queryUser)) {
            
            stmt.setInt(1, accountNumber);
            stmt.setString(2, password);
            
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                UserSession session = new UserSession(
                    rs.getInt("numero_cuenta"),
                    rs.getString("nombre_completo"),
                    rs.getString("email"),
                    rs.getDouble("saldo_disponible"),
                    rs.getString("tipo_cuenta"),
                    rs.getDouble("limite_diario")
                );
                
                LOGGER.info("Autenticación exitosa para la cuenta: " + accountNumber);
                return session;
            } else {
                LOGGER.warning("Fallo en autenticación para la cuenta: " + accountNumber);
                return null;
            }
            
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error en autenticación de usuario", e);
            return null;
        }
    }
    
    @Override
    public double executeTransfer(TransferOperation transfer, double currentBalance) {
        if (!transfer.isValidTransfer()) {
            LOGGER.warning("Datos de transferencia inválidos");
            return currentBalance;
        }
        
        if (currentBalance < transfer.getTransferAmount()) {
            LOGGER.warning("Saldo insuficiente para la transferencia");
            return currentBalance;
        }
        
        // Verificar que la cuenta destino existe
        if (!accountExists(transfer.getDestinationAccount())) {
            LOGGER.warning("Cuenta destino no existe: " + transfer.getDestinationAccount());
            return currentBalance;
        }
        
        Connection conn = null;
        try {
            conn = dbManager.getConnection();
            conn.setAutoCommit(false); // Iniciar transacción
            
            // Generar número de transacción único
            String transactionNumber = generateTransactionNumber();
            
            // Actualizar saldo cuenta origen
            String updateOrigin = "UPDATE cuentas_financieras SET saldo_disponible = saldo_disponible - ? WHERE numero_cuenta = ?";
            try (PreparedStatement stmt = conn.prepareStatement(updateOrigin)) {
                stmt.setDouble(1, transfer.getTransferAmount());
                stmt.setInt(2, transfer.getSourceAccount());
                stmt.executeUpdate();
            }
            
            // Actualizar saldo cuenta destino
            String updateDestination = "UPDATE cuentas_financieras SET saldo_disponible = saldo_disponible + ? WHERE numero_cuenta = ?";
            try (PreparedStatement stmt = conn.prepareStatement(updateDestination)) {
                stmt.setDouble(1, transfer.getTransferAmount());
                stmt.setInt(2, transfer.getDestinationAccount());
                stmt.executeUpdate();
            }
            
            // Registrar la transacción
            String insertTransaction = "INSERT INTO historial_transacciones " +
                    "(numero_transaccion, cuenta_origen, cuenta_destino, tipo_operacion, monto_operacion, " +
                    "saldo_anterior, saldo_posterior, descripcion, estado_transaccion) VALUES " +
                    "(?, ?, ?, 'transferencia', ?, ?, ?, ?, 'completada')";
            
            double newBalance = currentBalance - transfer.getTransferAmount();
            
            try (PreparedStatement stmt = conn.prepareStatement(insertTransaction)) {
                stmt.setString(1, transactionNumber);
                stmt.setInt(2, transfer.getSourceAccount());
                stmt.setInt(3, transfer.getDestinationAccount());
                stmt.setDouble(4, transfer.getTransferAmount());
                stmt.setDouble(5, currentBalance);
                stmt.setDouble(6, newBalance);
                stmt.setString(7, transfer.getDescription() != null ? transfer.getDescription() : "Transferencia entre cuentas");
                stmt.executeUpdate();
            }
            
            conn.commit(); // Confirmar transacción
            transfer.markAsCompleted(transactionNumber);
            
            LOGGER.info("Transferencia exitosa: " + transactionNumber);
            return newBalance;
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Error en rollback", ex);
                }
            }
            LOGGER.log(Level.SEVERE, "Error en transferencia", e);
            return currentBalance;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    dbManager.closeConnection(conn);
                } catch (SQLException e) {
                    LOGGER.log(Level.WARNING, "Error al cerrar conexión", e);
                }
            }
        }
    }
    
    @Override
    public double executeWithdrawal(WithdrawalOperation withdrawal, double currentBalance) {
        if (!withdrawal.isValidWithdrawal()) {
            LOGGER.warning("Datos de retiro inválidos");
            return currentBalance;
        }
        
        if (currentBalance < withdrawal.getWithdrawalAmount()) {
            LOGGER.warning("Saldo insuficiente para el retiro");
            return currentBalance;
        }
        
        Connection conn = null;
        try {
            conn = dbManager.getConnection();
            conn.setAutoCommit(false);
            
            String transactionNumber = generateTransactionNumber();
            
            // Actualizar saldo
            String updateBalance = "UPDATE cuentas_financieras SET saldo_disponible = saldo_disponible - ? WHERE numero_cuenta = ?";
            try (PreparedStatement stmt = conn.prepareStatement(updateBalance)) {
                stmt.setDouble(1, withdrawal.getWithdrawalAmount());
                stmt.setInt(2, withdrawal.getAccountNumber());
                stmt.executeUpdate();
            }
            
            // Registrar transacción
            String insertTransaction = "INSERT INTO historial_transacciones " +
                    "(numero_transaccion, cuenta_origen, tipo_operacion, monto_operacion, " +
                    "saldo_anterior, saldo_posterior, descripcion, estado_transaccion) VALUES " +
                    "(?, ?, 'retiro', ?, ?, ?, ?, 'completada')";
            
            double newBalance = currentBalance - withdrawal.getWithdrawalAmount();
            
            try (PreparedStatement stmt = conn.prepareStatement(insertTransaction)) {
                stmt.setString(1, transactionNumber);
                stmt.setInt(2, withdrawal.getAccountNumber());
                stmt.setDouble(3, withdrawal.getWithdrawalAmount());
                stmt.setDouble(4, currentBalance);
                stmt.setDouble(5, newBalance);
                stmt.setString(6, withdrawal.getDescription());
                stmt.executeUpdate();
            }
            
            conn.commit();
            withdrawal.markAsCompleted(transactionNumber);
            
            LOGGER.info("Retiro exitoso: " + transactionNumber);
            return newBalance;
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Error en rollback", ex);
                }
            }
            LOGGER.log(Level.SEVERE, "Error en retiro", e);
            return currentBalance;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    dbManager.closeConnection(conn);
                } catch (SQLException e) {
                    LOGGER.log(Level.WARNING, "Error al cerrar conexión", e);
                }
            }
        }
    }
    
    @Override
    public double getCurrentBalance(int accountNumber) {
        String query = "SELECT saldo_disponible FROM cuentas_financieras WHERE numero_cuenta = ? AND estado_cuenta = 'activa'";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, accountNumber);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("saldo_disponible");
            }
            
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error al consultar saldo", e);
        }
        
        return -1;
    }
    
    @Override
    public int registerNewUser(String fullName, String email, String password, String phone) {
        Connection conn = null;
        try {
            conn = dbManager.getConnection();
            conn.setAutoCommit(false);
            
            // Generar número de cuenta único
            int accountNumber = generateAccountNumber();
            
            // Insertar usuario
            String insertUser = "INSERT INTO usuarios (numero_cuenta, nombre_completo, email, telefono, password_hash) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement stmt = conn.prepareStatement(insertUser)) {
                stmt.setInt(1, accountNumber);
                stmt.setString(2, fullName);
                stmt.setString(3, email);
                stmt.setString(4, phone);
                stmt.setString(5, password);
                stmt.executeUpdate();
            }
            
            // Crear cuenta financiera
            String insertAccount = "INSERT INTO cuentas_financieras (numero_cuenta, tipo_cuenta, saldo_disponible) VALUES (?, 'ahorro', 0.00)";
            try (PreparedStatement stmt = conn.prepareStatement(insertAccount)) {
                stmt.setInt(1, accountNumber);
                stmt.executeUpdate();
            }
            
            conn.commit();
            LOGGER.info("Usuario registrado exitosamente: " + accountNumber);
            return accountNumber;
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    LOGGER.log(Level.SEVERE, "Error en rollback", ex);
                }
            }
            LOGGER.log(Level.SEVERE, "Error en registro de usuario", e);
            return -1;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    dbManager.closeConnection(conn);
                } catch (SQLException e) {
                    LOGGER.log(Level.WARNING, "Error al cerrar conexión", e);
                }
            }
        }
    }
    
    @Override
    public boolean accountExists(int accountNumber) {
        String query = "SELECT 1 FROM usuarios WHERE numero_cuenta = ? AND estado = 'activo'";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, accountNumber);
            ResultSet rs = stmt.executeQuery();
            return rs.next();
            
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error al verificar existencia de cuenta", e);
            return false;
        }
    }
    
    @Override
    public boolean updateSessionOnLogout(UserSession session) {
        String updateSession = "UPDATE sesiones_usuario SET estado_sesion = 'cerrada', fecha_expiracion = CURRENT_TIMESTAMP WHERE numero_cuenta = ? AND estado_sesion = 'activa'";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement stmt = conn.prepareStatement(updateSession)) {
            
            stmt.setInt(1, session.getAccountNumber());
            int rowsAffected = stmt.executeUpdate();
            
            LOGGER.info("Sesión cerrada para cuenta: " + session.getAccountNumber());
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error al actualizar sesión", e);
            return false;
        }
    }
    
    /**
     * Genera un número de cuenta único de 6 dígitos
     */
    private int generateAccountNumber() {
        return 100000 + random.nextInt(900000);
    }
    
    /**
     * Genera un número de transacción único
     */
    private String generateTransactionNumber() {
        return "TXN" + System.currentTimeMillis() + random.nextInt(1000);
    }
}