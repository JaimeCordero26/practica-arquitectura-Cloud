-- Script de inicialización opcional
CREATE TABLE IF NOT EXISTS test_table (
    id SERIAL PRIMARY KEY,
    mensaje VARCHAR(255)
);

INSERT INTO test_table (mensaje) VALUES ('Arquitectura Cloud funcionando!');
