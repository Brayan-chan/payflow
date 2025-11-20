-- Script para resetear la base de datos PayFlow
-- Ejecutar este archivo cuando necesites limpiar y recrear la base de datos

-- Conectar como root
-- mysql -u root -p < reset_payflow_db.sql

-- Eliminar base de datos existente
DROP DATABASE IF EXISTS payflow_db;

-- Ejecutar el script principal de creación
SOURCE payflow_db.sql;