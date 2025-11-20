package com.payflow.dao;

import com.payflow.model.TransferOperation;
import com.payflow.model.UserSession;
import com.payflow.model.WithdrawalOperation;

/**
 * Interfaz que define las operaciones financieras disponibles en el sistema PayFlow
 * Implementa el patrón Repository para abstraer el acceso a datos
 */
public interface FinancialOperations {
    
    /**
     * Autentica un usuario y retorna la información de sesión
     * @param accountNumber número de cuenta
     * @param password contraseña
     * @return UserSession con los datos del usuario o null si falla la autenticación
     */
    UserSession authenticateUser(int accountNumber, String password);
    
    /**
     * Realiza una transferencia entre cuentas
     * @param transfer objeto con los datos de la transferencia
     * @param currentBalance saldo actual del usuario
     * @return nuevo saldo después de la transferencia, o saldo original si falla
     */
    double executeTransfer(TransferOperation transfer, double currentBalance);
    
    /**
     * Realiza un retiro de efectivo
     * @param withdrawal objeto con los datos del retiro
     * @param currentBalance saldo actual del usuario
     * @return nuevo saldo después del retiro, o saldo original si falla
     */
    double executeWithdrawal(WithdrawalOperation withdrawal, double currentBalance);
    
    /**
     * Consulta el saldo actual de una cuenta
     * @param accountNumber número de cuenta
     * @return saldo actual o -1 si la cuenta no existe
     */
    double getCurrentBalance(int accountNumber);
    
    /**
     * Registra un nuevo usuario en el sistema
     * @param fullName nombre completo
     * @param email correo electrónico
     * @param password contraseña
     * @param phone número de teléfono
     * @return número de cuenta generado o -1 si falla el registro
     */
    int registerNewUser(String fullName, String email, String password, String phone);
    
    /**
     * Verifica si una cuenta existe en el sistema
     * @param accountNumber número de cuenta
     * @return true si existe, false en caso contrario
     */
    boolean accountExists(int accountNumber);
    
    /**
     * Actualiza la información de sesión al finalizar
     * @param session sesión del usuario
     * @return true si se actualizó correctamente, false en caso contrario
     */
    boolean updateSessionOnLogout(UserSession session);
}