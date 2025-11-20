package com.payflow.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Logger;

/**
 * Configuración y administración de conexiones a la base de datos PayFlow
 * Implementa patrón Singleton para optimizar las conexiones
 */
public class DatabaseManager {
    
    private static final Logger LOGGER = Logger.getLogger(DatabaseManager.class.getName());
    
    // Configuración de la base de datos
    private static final String DB_URL = "jdbc:mysql://localhost:3306/payflow_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "";
    private static final String JDBC_DRIVER = "com.mysql.cj.jdbc.Driver";
    
    // Instancia singleton
    private static DatabaseManager instance;
    
    /**
     * Constructor privado para implementar singleton
     */
    private DatabaseManager() {
        try {
            Class.forName(JDBC_DRIVER);
            LOGGER.info("Driver MySQL cargado correctamente");
        } catch (ClassNotFoundException e) {
            LOGGER.severe("Error al cargar el driver MySQL: " + e.getMessage());
            throw new RuntimeException("No se pudo cargar el driver de MySQL", e);
        }
    }
    
    /**
     * Obtiene la instancia única del DatabaseManager
     * @return instancia del DatabaseManager
     */
    public static synchronized DatabaseManager getInstance() {
        if (instance == null) {
            instance = new DatabaseManager();
        }
        return instance;
    }
    
    /**
     * Establece una conexión con la base de datos
     * @return Connection objeto de conexión a la BD
     * @throws SQLException si hay error en la conexión
     */
    public Connection getConnection() throws SQLException {
        try {
            Connection connection = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            LOGGER.info("Conexión a la base de datos establecida exitosamente");
            return connection;
        } catch (SQLException e) {
            LOGGER.severe("Error al conectar con la base de datos: " + e.getMessage());
            throw e;
        }
    }
    
    /**
     * Cierra una conexión de manera segura
     * @param connection conexión a cerrar
     */
    public void closeConnection(Connection connection) {
        if (connection != null) {
            try {
                connection.close();
                LOGGER.info("Conexión cerrada correctamente");
            } catch (SQLException e) {
                LOGGER.warning("Error al cerrar la conexión: " + e.getMessage());
            }
        }
    }
    
    /**
     * Verifica si la base de datos está disponible
     * @return true si la conexión es exitosa, false en caso contrario
     */
    public boolean testConnection() {
        try (Connection conn = getConnection()) {
            return conn != null && !conn.isClosed();
        } catch (SQLException e) {
            LOGGER.severe("Test de conexión fallido: " + e.getMessage());
            return false;
        }
    }
}