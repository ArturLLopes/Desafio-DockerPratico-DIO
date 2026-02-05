-- Criação de bancos por contexto (boa prática de microsserviços)

CREATE DATABASE IF NOT EXISTS auth_db;
-- Banco exclusivo do serviço de autenticação

CREATE DATABASE IF NOT EXISTS product_db;
-- Banco exclusivo do serviço de produtos
