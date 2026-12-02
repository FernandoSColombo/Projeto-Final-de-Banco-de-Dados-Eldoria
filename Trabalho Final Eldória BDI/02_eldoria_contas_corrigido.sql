
DROP USER IF EXISTS 'gm_eldoria'@'localhost';
CREATE USER 'gm_eldoria'@'localhost' IDENTIFIED BY 'Eldoria#GM2026';
DROP USER IF EXISTS 'auditor_eldoria'@'localhost';
CREATE USER 'auditor_eldoria'@'localhost' IDENTIFIED BY 'Eldoria#AUD2026';
DROP USER IF EXISTS 'suporte_eldoria'@'localhost';
CREATE USER 'suporte_eldoria'@'localhost' IDENTIFIED BY 'Eldoria#SUP2026';
DROP USER IF EXISTS 'mercador_eldoria'@'localhost';
CREATE USER 'mercador_eldoria'@'localhost' IDENTIFIED BY 'Eldoria#MER2026';
DROP USER IF EXISTS 'operador_eldoria'@'localhost';
CREATE USER 'operador_eldoria'@'localhost' IDENTIFIED BY 'Eldoria#OPE2026';


GRANT SELECT, INSERT, UPDATE ON eldoria_db.* TO 'gm_eldoria'@'localhost';
GRANT SELECT ON eldoria_db.* TO 'auditor_eldoria'@'localhost';
GRANT SELECT ON eldoria_db.item TO 'suporte_eldoria'@'localhost';
GRANT UPDATE (nome) ON eldoria_db.item TO 'suporte_eldoria'@'localhost';
GRANT SELECT ON eldoria_db.item TO 'mercador_eldoria'@'localhost';
GRANT SELECT, UPDATE ON eldoria_db.estoque_loja TO 'mercador_eldoria'@'localhost';
GRANT SELECT, INSERT ON eldoria_db.estoque_loja TO 'operador_eldoria'@'localhost';
