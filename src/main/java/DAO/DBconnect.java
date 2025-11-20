package DAO;

import java.sql.Connection;
import java.sql.DriverManager;


public class DBconnect {
    
    private static final String URL = "jdbc:mysql://localhost:3306/payflow_db?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASS = "";
    
    
    public static Connection conectar(){
        
        try{
            Connection con = DriverManager.getConnection(URL, USER, PASS);
            return con;       
        }catch(Exception e){
            System.err.println("Error de conexión: " + e.getMessage());
        } 
        return null;        
    }       
}