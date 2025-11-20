package com.payflow.model;

import java.time.LocalDateTime;

/**
 * Modelo que representa una operación de transferencia entre cuentas
 */
public class TransferOperation {
    
    private final String operationType = "TRANSFER";
    private int sourceAccount;
    private int destinationAccount;
    private double transferAmount;
    private String description;
    private LocalDateTime operationDate;
    private String transactionNumber;
    private String operationStatus;
    
    // Constructor principal
    public TransferOperation(int sourceAccount, int destinationAccount, double transferAmount) {
        this.sourceAccount = sourceAccount;
        this.destinationAccount = destinationAccount;
        this.transferAmount = transferAmount;
        this.operationDate = LocalDateTime.now();
        this.operationStatus = "PENDING";
    }
    
    // Constructor con descripción
    public TransferOperation(int sourceAccount, int destinationAccount, double transferAmount, String description) {
        this(sourceAccount, destinationAccount, transferAmount);
        this.description = description;
    }
    
    // Getters y Setters
    public String getOperationType() {
        return operationType;
    }
    
    public int getSourceAccount() {
        return sourceAccount;
    }
    
    public void setSourceAccount(int sourceAccount) {
        this.sourceAccount = sourceAccount;
    }
    
    public int getDestinationAccount() {
        return destinationAccount;
    }
    
    public void setDestinationAccount(int destinationAccount) {
        this.destinationAccount = destinationAccount;
    }
    
    public double getTransferAmount() {
        return transferAmount;
    }
    
    public void setTransferAmount(double transferAmount) {
        this.transferAmount = transferAmount;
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
    
    /**
     * Valida si la transferencia tiene todos los datos requeridos
     * @return true si es válida, false en caso contrario
     */
    public boolean isValidTransfer() {
        return sourceAccount > 0 && 
               destinationAccount > 0 && 
               sourceAccount != destinationAccount &&
               transferAmount > 0;
    }
    
    /**
     * Marca la transferencia como completada
     * @param transactionNumber número de transacción generado
     */
    public void markAsCompleted(String transactionNumber) {
        this.transactionNumber = transactionNumber;
        this.operationStatus = "COMPLETED";
    }
    
    /**
     * Marca la transferencia como fallida
     */
    public void markAsFailed() {
        this.operationStatus = "FAILED";
    }
    
    @Override
    public String toString() {
        return "TransferOperation{" +
                "operationType='" + operationType + '\'' +
                ", sourceAccount=" + sourceAccount +
                ", destinationAccount=" + destinationAccount +
                ", transferAmount=" + transferAmount +
                ", description='" + description + '\'' +
                ", operationDate=" + operationDate +
                ", transactionNumber='" + transactionNumber + '\'' +
                ", operationStatus='" + operationStatus + '\'' +
                '}';
    }
}