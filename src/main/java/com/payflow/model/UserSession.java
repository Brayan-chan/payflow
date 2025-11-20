package com.payflow.model;

import java.time.LocalDateTime;

/**
 * Modelo que representa la información de sesión del usuario
 * Contiene los datos necesarios para mantener la sesión activa
 */
public class UserSession {
    
    private int accountNumber;
    private String fullName;
    private String email;
    private double availableBalance;
    private String accountType;
    private double dailyLimit;
    private LocalDateTime loginTime;
    private String sessionToken;
    
    // Constructor principal
    public UserSession(int accountNumber, String fullName, String email, double availableBalance) {
        this.accountNumber = accountNumber;
        this.fullName = fullName;
        this.email = email;
        this.availableBalance = availableBalance;
        this.loginTime = LocalDateTime.now();
    }
    
    // Constructor simplificado (compatibilidad con código existente)
    public UserSession(int accountNumber, String fullName) {
        this(accountNumber, fullName, null, 0.0);
    }
    
    // Constructor completo
    public UserSession(int accountNumber, String fullName, String email, 
                      double availableBalance, String accountType, double dailyLimit) {
        this(accountNumber, fullName, email, availableBalance);
        this.accountType = accountType;
        this.dailyLimit = dailyLimit;
    }
    
    // Getters y Setters
    public int getAccountNumber() {
        return accountNumber;
    }
    
    public void setAccountNumber(int accountNumber) {
        this.accountNumber = accountNumber;
    }
    
    public String getFullName() {
        return fullName;
    }
    
    public void setFullName(String fullName) {
        this.fullName = fullName;
    }
    
    public String getEmail() {
        return email;
    }
    
    public void setEmail(String email) {
        this.email = email;
    }
    
    public double getAvailableBalance() {
        return availableBalance;
    }
    
    public void setAvailableBalance(double availableBalance) {
        this.availableBalance = availableBalance;
    }
    
    public String getAccountType() {
        return accountType;
    }
    
    public void setAccountType(String accountType) {
        this.accountType = accountType;
    }
    
    public double getDailyLimit() {
        return dailyLimit;
    }
    
    public void setDailyLimit(double dailyLimit) {
        this.dailyLimit = dailyLimit;
    }
    
    public LocalDateTime getLoginTime() {
        return loginTime;
    }
    
    public void setLoginTime(LocalDateTime loginTime) {
        this.loginTime = loginTime;
    }
    
    public String getSessionToken() {
        return sessionToken;
    }
    
    public void setSessionToken(String sessionToken) {
        this.sessionToken = sessionToken;
    }
    
    /**
     * Verifica si el usuario puede realizar una operación con el monto especificado
     * @param amount monto de la operación
     * @return true si tiene saldo suficiente, false en caso contrario
     */
    public boolean hasSufficientBalance(double amount) {
        return this.availableBalance >= amount && amount > 0;
    }
    
    /**
     * Verifica si el monto está dentro del límite diario
     * @param amount monto a verificar
     * @return true si está dentro del límite, false en caso contrario
     */
    public boolean isWithinDailyLimit(double amount) {
        return amount <= this.dailyLimit;
    }
    
    /**
     * Actualiza el saldo después de una operación
     * @param newBalance nuevo saldo
     */
    public void updateBalance(double newBalance) {
        this.availableBalance = newBalance;
    }
    
    @Override
    public String toString() {
        return "UserSession{" +
                "accountNumber=" + accountNumber +
                ", fullName='" + fullName + '\'' +
                ", email='" + email + '\'' +
                ", availableBalance=" + availableBalance +
                ", accountType='" + accountType + '\'' +
                ", dailyLimit=" + dailyLimit +
                ", loginTime=" + loginTime +
                '}';
    }
}