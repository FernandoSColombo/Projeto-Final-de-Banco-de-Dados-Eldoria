-- SEIS CENÁRIOS INDEPENDENTES: NÃO EXECUTAR O ARQUIVO TODO DE UMA VEZ.
-- Execute UM bloco por vez em uma CÓPIA RESTAURÁVEL do banco; registre antes/depois.
-- ESSE ARQUIVO FOI MODIFICADO POR RAFAEL SIQUEIRA
-- TODAS AS LINHAS MODIFICADAS TERÃO A ORIGINAL COMENTADA E EXPLICADA
-- "-- REM [...]" em linhas removidas
-- "-- ADD" antes de linhas adicionadas
-- "-- EXP [...]" para explicações

USE eldoria_db;

-- CENÁRIO 1: Transferência de moedas entre personagens (reproduza e investigue).
START TRANSACTION;
UPDATE personagem SET moedas = moedas - 100 WHERE id_personagem = 101;
-- EXP moedas deveram, além de sair do #101, serem depositadas no #102
-- ADD
UPDATE personagem SET moedas = moedas + 100 WHERE id_personagem = 102;
COMMIT;
-- O destinatário esperado era o personagem 102.

-- CENÁRIO 2: Compra de item: estoque e inventário.
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade - 3 WHERE id_estoque = 2001;
-- EXP o COMMIT deve ser executado só depois de todas as operações serem passadas
-- REM COMMIT;
UPDATE inventario SET quantidade = quantidade + 3 WHERE id_inventario = 1003;
-- ADD
COMMIT;
-- Considere o que acontece se a última instrução falhar.

-- CENÁRIO 3: Tentativa de cancelar depois da confirmação.
START TRANSACTION;
UPDATE personagem SET moedas = moedas - 80 WHERE id_personagem = 103;
COMMIT;
ROLLBACK;
-- EXP :( dá nn

-- CENÁRIO 4: Retorno parcial: qual alteração será preservada?
START TRANSACTION;
UPDATE personagem SET moedas = moedas + 40 WHERE id_personagem = 104;
SAVEPOINT ponto_seguro;
UPDATE personagem SET moedas = moedas - 25 WHERE id_personagem = 106;
ROLLBACK TO SAVEPOINT ponto_seguro;
COMMIT;

-- CENÁRIO 5: Compra que não verifica saldo suficiente.
START TRANSACTION;
UPDATE personagem SET moedas = moedas - 9000 WHERE id_personagem = 107;
UPDATE estoque_loja SET quantidade = quantidade - 1 WHERE id_estoque = 2002;
COMMIT;

-- CENÁRIO 6: DDL dentro da transação (testar em cópia descartável).
START TRANSACTION;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
-- REM CREATE TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
-- EXP "CREATE TABLE" e "DROP TABLE" causam COMMIT implícito, inutilizando o ROLLBACK. Para evitar isso, é necessário usar a keyword TEMPORARY.
-- ADD
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
ROLLBACK;
-- Verifique o saldo e a existência da tabela.
