package com.payflow.model;

import java.time.LocalDateTime;

/**
 * Modelo que representa una operación de retiro de efectivo
 */
public class WithdrawalOperation {
    
    private final String operationType = "WITHDRAWAL";
    private int accountNumber;
    private double withdrawalAmount;
    private String description;
    private LocalDateTime operationDate;
    private String transactionNumber;
    private String operationStatus;
    private String withdrawalLocation;
    
    // Constructor principal
    public WithdrawalOperation(int accountNumber, double withdrawalAmount) {
        this.accountNumber = accountNumber;
        this.withdrawalAmount = withdrawalAmount;
        this.operationDate = LocalDateTime.now();
        this.operationStatus = "PENDING";
        this.description = "Retiro de efectivo";
    }
    
    // Constructor con descripción personalizada
    public WithdrawalOperation(int accountNumber, double withdrawalAmount, String description) {
        this(accountNumber, withdrawalAmount);
        this.description = description;
    }
    
    // Constructor completo
    public WithdrawalOperation(int accountNumber, double withdrawalAmount, String description, String withdrawalLocation) {
        this(accountNumber, withdrawalAmount, description);
        this.withdrawalLocation = withdrawalLocation;
    }
    
    // Getters y Setters
    public String getOperationType() {
        return operationType;
    }
    
    public int getAccountNumber() {
        return accountNumber;
    }
    
    public void setAccountNumber(int accountNumber) {
        this.accountNumber = accountNumber;
    }
    
    public double getWithdrawalAmount() {
        return withdrawalAmount;
    }
    
    public void setWithdrawalAmount(double withdrawalAmount) {
        this.withdrawalAmount = withdrawalAmount;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public LocalDateTime getOperationDate() {
        return operationDate;
    }
    
    public void setOperationDate(LocalDateTime operationDate) {
        this.operationDate = operationDate;
    }
    
    public String getTransactionNumber() {
        return transactionNumber;
    }
    
    public void setTransactionNumber(String transactionNumber) {
        this.transactionNumber = transactionNumber;
    }
    
    public String getOperationStatus() {
        return operationStatus;
    }
    
    public void setOperationStatus(String operationStatus) {
        this.operationStatus = operationStatus;
    }
    
    public String getWithdrawalLocation() {
        return withdrawalLocation;
    }
    
    public void setWithdrawalLocation(String withdrawalLocation) {
        this.withdrawalLocation = withdrawalLocation;
    }
    
    /**
     * Valida si el retiro tiene todos los datos requeridos
     * @return true si es válido, false en caso contrario
     */
    public boolean isValidWithdrawal() {
        return accountNumber > 0 && withdrawalAmount > 0;
    }
    
    /**
     * Marca el retiro como completado
     * @param transactionNumber número de transacción generado
     */
    public void markAsCompleted(String transactionNumber) {
        this.transactionNumber = transactionNumber;
        this.operationStatus = "COMPLETED";
    }
    
    /**
     * Marca el retiro como fallido
     */
    public void markAsFailed() {
        this.operationStatus = "FAILED";
    }
    
    /**
     * Verifica si el monto está dentro de los límites permitidos
     * @param maxAmount límite máximo permitido
     * @return true si está dentro del límite, false en caso contrario
     */
    public boolean isWithinLimit(double maxAmount) {
        return withdrawalAmount <= maxAmount;
    }
    
    @Override
    public String toString() {
        return "WithdrawalOperation{" +
                "operationType='" + operationType + '\'' +
                ", accountNumber=" + accountNumber +
                ", withdrawalAmount=" + withdrawalAmount +
                ", description='" + description + '\'' +
                ", operationDate=" + operationDate +
                ", transactionNumber='" + transactionNumber + '\'' +
                ", operationStatus='" + operationStatus + '\'' +
                ", withdrawalLocation='" + withdrawalLocation + '\'' +
                '}';
    }
}