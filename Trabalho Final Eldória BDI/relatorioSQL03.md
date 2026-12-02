# RELATORIO TRANSAÇÕES ELDORIA

Rafael Siqueira (<rs.norder@proton.me>)
12/11/2026 - 15/11/2026

---

## Notas:

### Pipeline de compra:  
1. Descontar moedas do comprador  
2. Reduzir estoque do comerciante  
3. Adicionar ao inventário  
4. Registrar histórico da compra  

### Regras de negócio:

#### (Avaliação P2 (Projeto Eldoria) v1)

- Nada de negativos
	- Moedas, quantidades em inventários e em estoques não podem ser negativas.
- Itens únicos são únicos
	- Item classificado como único existe em apenas 1 unidade em todo o mundo.
- Descontinuado não se vende
	- Itens descontinuados não são oferecidos para novas vendas.
- Compra íntegra
	- Ao menos 1 item, comprador existente e total = soma de quantidade × preço unitário.
- Cancelada não entrega
	- Compras canceladas não podem representar entrega efetiva de itens.
- Privilégio mínimo
	- Contas MySQL têm somente o necessário às suas funções.

#### (Enunciado GameDB Alunos)

Moedas, quantidades em inventários e quantidades em estoques não podem ser negativas. Itens classificados como únicos só podem existir em uma unidade em todo o mundo de jogo. Itens descontinuados não devem ser oferecidos para novas vendas. 

Cada comerciante mantém seu próprio estoque. Uma compra concluída precisa ter ao menos um item, comprador existente e total correspondente à soma de quantidade × preço unitário das linhas. Compras canceladas não podem representar entrega efetiva de itens. 

Uma compra deve descontar moedas, reduzir estoque, acrescentar itens ao inventário e registrar o histórico de maneira consistente; se alguma etapa falhar, a operação completa não deve ser confirmada. Contas MySQL devem possuir somente os privilégios necessários às suas funções. 

### DTL

O arquivo de operações contém seis cenários. Cada cenário deve ser examinado, reproduzido de maneira controlada, corrigido e validado. Demonstrem START TRANSACTION, COMMIT, ROLLBACK e SAVEPOINT quando fizer sentido. 
As demonstrações devem utilizar InnoDB e ocorrer numa mesma conexão. Comandos DDL podem causar confirmação implícita; atentem para esse comportamento. 

---

## Cenário 1
### Esperado:
- 100 moedas sairem de ```id_personagem = 101```  
- 100 moedas entrarem em ```id_personagem = 102```  

### Erros detectados
1. Moedas são retiradas de ```id_personagem = 101```, mas não são depositadas em ```id_personagem = 102```.  
2. a coluna ```moedas``` da tabela ```personagens``` são iniciadas sem constraint ```CHECK (>=0.00)```, permitindo que personagens tenham uma quantia negativa de dinheiro.
3. a coluna ```moedas``` da tabela ```personagens``` são iniciadas como ```NULL```, permitindo que personagens tenham uma quantia desconhecida de dinheiro.

### Código consertado
```
-- O banco SQL 01 deverá ter as consertado os erros 2 e 3. As seguintes linha produzem o mesmo efeito, mas estão aqui apenas por redundância e provavelmente não precisam ser executadas.
-- ALTER TABLE personagem ADD CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0);
-- ALTER TABLE personagem MODIFY moedas int NOT NULL; 

-- CENÁRIO 1: Transferência de moedas entre personagens (reproduza e investigue).
START TRANSACTION;
UPDATE personagem SET moedas = moedas - 100 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas + 100 WHERE id_personagem = 102;
COMMIT;
-- O destinatário esperado era o personagem 102.
```

### SQL rodado para o teste
```
-- Preparando a database, a tabela de personagem e inserindo dois personagems testes, como foi passado no material de aula:

DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

CREATE TABLE personagem (
 id_personagem INT PRIMARY KEY, id_jogador INT NOT NULL, nome VARCHAR(80) NOT NULL,
 classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NULL
) ENGINE=InnoDB;

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (101,2,'Heroi_01','Guerreiro',4,1079);
INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (102,3,'Heroi_02','Arqueiro',7,1158);

-- Executando operação do cenário Nº1, exatamente como descrita no material dado

START TRANSACTION;
UPDATE personagem SET moedas = moedas - 100 WHERE id_personagem = 101;
COMMIT;

-- Executando novamente, porém com SELECTs para comparar o estado inicial com o resultado

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas - 100 WHERE id_personagem = 101;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- ERRO DETECTADO Nº1, tentando consertar:

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas - 100 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas + 100 WHERE id_personagem = 102;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- Agora as alterações estão corretas. Testando com valores maiores

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas - 1000 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas + 1000 WHERE id_personagem = 102;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- ERRO DETECTADO Nº2, zerando saldo de id_personagem = 101, adicionando CHECK e testando

UPDATE personagem SET moedas = 0 WHERE id_personagem = 101;
ALTER TABLE personagem ADD CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0);
UPDATE personagem SET moedas = -1 WHERE id_personagem = 101;

-- A última operação retornou um erro, ou seja, o CHECK funciona perfeitamente. Simulando uma transação 

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas + 1000 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas - 1000 WHERE id_personagem = 102;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- Simulando transação ilegal (resultaria em id_personagem = 101 ter saldo negativo)

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas - 1006 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas + 1006 WHERE id_personagem = 102;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- CHECK bloqueou a transação, tudo está como deveria. 
-- Reparei o erro Nº3... Criando um personagem novo para examinar

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel) VALUES (103,4,'Heroi_03','Bardo',3);
SELECT moedas FROM `personagem` WHERE id_personagem = 103;

-- moedas = NULL. Testando uma transação

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas - 10 WHERE id_personagem = 103;
UPDATE personagem SET moedas = moedas + 10 WHERE id_personagem = 102;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- 10 moedas foram depositadas em id_personagem = 102, como esperado (1258 -> 1268), porém id_personagem = 103 não teve alteração (NULL -> NULL). 
-- Zerando moedas de id_personagem = 103 e criando CONSTRAINT NOT NULL para a tabela personagem

UPDATE personagem SET moedas = 0 WHERE id_personagem = 103;
ALTER TABLE personagem MODIFY moedas int NOT NULL; 
SELECT id_personagem,moedas FROM personagem;

START TRANSACTION;
SELECT id_personagem,moedas FROM personagem;
UPDATE personagem SET moedas = moedas + 10 WHERE id_personagem = 103;
UPDATE personagem SET moedas = moedas - 10 WHERE id_personagem = 102;
SELECT id_personagem,moedas FROM personagem;
COMMIT;

-- Agora funciona como esperado
```

### Código de validação:
```
DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

CREATE TABLE personagem (
	id_personagem INT PRIMARY KEY, id_jogador INT NOT NULL, nome VARCHAR(80) NOT NULL,
	-- REM classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NULL
	-- EXP moedas precisam ser NOT NULL e ter CHECK 
	classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NOT NULL,
	-- ADD
	CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0)
) ENGINE=InnoDB;

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (101,2,'Heroi_01','Guerreiro',4,1079);
INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (102,3,'Heroi_02','Arqueiro',7,1158);

-- Transação legal
START TRANSACTION;
UPDATE personagem SET moedas = moedas - 100 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas + 100 WHERE id_personagem = 102;
COMMIT;

-- Transação ilegal
START TRANSACTION;
UPDATE personagem SET moedas = moedas - 4000 WHERE id_personagem = 101;
UPDATE personagem SET moedas = moedas + 4000 WHERE id_personagem = 102;
COMMIT;
```
---

## Cenário 2
### Esperado:
- ```quantidade``` do estoque ```id_estoque = 2001``` diminuir por 3
- ```quantidade``` do inventário ```id_inventario = 1003``` aumentar por 3

### Erros detectados
1. O ```COMMIT``` é executado antes de verificar se é possível alterar a quantidade em ```id_inventario = 1003```, podendo causar problemas despercebidos.
2. A ```quantidade``` das tabelas ```inventario``` e ```estoque_loja``` podem chegar a menos de 0, violando uma regra de negócio.

### Código consertado
```
-- O banco SQL 01 deverá ter as consertado o erro 2. As seguintes linha produzem o mesmo efeito, mas estão aqui apenas por redundância e provavelmente não precisam ser executadas.
-- ALTER TABLE inventario ADD CONSTRAINT chk_inv_qttyAboveZero CHECK (quantidade >= 0);
-- ALTER TABLE estoque_loja ADD CONSTRAINT chk_est_qttyAboveZero CHECK (quantidade >= 0);

-- CENÁRIO 2: Compra de item: estoque e inventário.
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade - 3 WHERE id_estoque = 2001;
UPDATE inventario SET quantidade = quantidade + 3 WHERE id_inventario = 1003;
COMMIT;
-- Considere o que acontece se a última instrução falhar.
```

### SQL rodado para o teste
```
-- Criando a database e as tabelas estoque_loja e inventario (e suas dependências)

DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

-- deps:

CREATE TABLE item (
	id_item INT PRIMARY KEY, nome VARCHAR(80) NOT NULL, categoria VARCHAR(30) NOT NULL,
	raridade VARCHAR(20) NOT NULL, preco INT NULL, status_item VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE comerciante (
	id_comerciante INT PRIMARY KEY, nome VARCHAR(80) NOT NULL, regiao VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

-- explicitos:

CREATE TABLE inventario (
	id_inventario INT PRIMARY KEY, id_personagem INT NOT NULL, id_item INT NOT NULL,
	quantidade INT NOT NULL,
	CONSTRAINT fk_inv_item FOREIGN KEY (id_item) REFERENCES item(id_item)
) ENGINE=InnoDB;

CREATE TABLE estoque_loja (
	id_estoque INT PRIMARY KEY, id_comerciante INT NOT NULL, id_item INT NOT NULL,
	quantidade INT NOT NULL,
	CONSTRAINT fk_estoque_com FOREIGN KEY (id_comerciante) REFERENCES comerciante(id_comerciante),
	CONSTRAINT fk_estoque_item FOREIGN KEY (id_item) REFERENCES item(id_item)
) ENGINE=InnoDB;

-- Inserindo

INSERT INTO item (id_item,nome,categoria,raridade,preco,status_item) VALUES (204,'Coroa do Eclipse','Armadura','Unico',950,'Ativo');
INSERT INTO item (id_item,nome,categoria,raridade,preco,status_item) VALUES (202,'Item_02','Consumivel','Epico',60,'Ativo');
INSERT INTO comerciante (id_comerciante,nome,regiao) VALUES (2,'Mercador_2','Floresta');
INSERT INTO inventario (id_inventario,id_personagem,id_item,quantidade) VALUES (1003,104,204,4);
INSERT INTO estoque_loja (id_estoque,id_comerciante,id_item,quantidade) VALUES (2001,2,202,7);

-- Executando operação do cenário, exatamente como descrita no material dado, porém com SELECTs antes e depois para monitorar as diferenças
-- CENÁRIO 2: Compra de item: estoque e inventário.
SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade - 3 WHERE id_estoque = 2001;
COMMIT;
UPDATE inventario SET quantidade = quantidade + 3 WHERE id_inventario = 1003;
SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;
-- Considere o que acontece se a última instrução falhar.

-- RESULTADO INICIAL: quantidade está como esperada.
-- Reparei o erro Nº1, tentando forçar um erro para examinar

SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade + 1000 WHERE id_estoque = 2001;
COMMIT;
UPDATE inventario SET quantidade = quantidade - 1000 WHERE id_inventario = 1003;
SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;

-- Erro confirmado, quantidade é alterada mesmo que resulte em negativa.
-- Mudando posição do COMMIT

SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade + 1000 WHERE id_estoque = 2001;
UPDATE inventario SET quantidade = quantidade - 1000 WHERE id_inventario = 1003;
COMMIT;
SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;

-- Erro Nº2 detectado. Zerando quantidade em id_inventario = 1003 e adicionando um CHECK sobre as quantidades

UPDATE inventario SET quantidade = 0 WHERE id_inventario = 1003;
ALTER TABLE inventario ADD CONSTRAINT chk_inv_qttyAboveZero CHECK (quantidade >= 0);
ALTER TABLE estoque_loja ADD CONSTRAINT chk_est_qttyAboveZero CHECK (quantidade >= 0);

-- Retestando

SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade + 1000 WHERE id_estoque = 2001;
UPDATE inventario SET quantidade = quantidade - 1000 WHERE id_inventario = 1003;
COMMIT;
SELECT * FROM estoque_loja WHERE id_estoque = 2001;
SELECT * FROM inventario WHERE id_inventario = 1003;

-- CHECK funcionou e COMMIT também, problemas Nº1 e Nº2 resolvidos
```

### Código de validação:
```
DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

CREATE TABLE item (
	id_item INT PRIMARY KEY, nome VARCHAR(80) NOT NULL, categoria VARCHAR(30) NOT NULL,
	raridade VARCHAR(20) NOT NULL, preco INT NULL, status_item VARCHAR(20) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE comerciante (
	id_comerciante INT PRIMARY KEY, nome VARCHAR(80) NOT NULL, regiao VARCHAR(40) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE inventario (
	id_inventario INT PRIMARY KEY, id_personagem INT NOT NULL, id_item INT NOT NULL,
	quantidade INT NOT NULL,
	CONSTRAINT fk_inv_item FOREIGN KEY (id_item) REFERENCES item(id_item),
	-- EXP quantidade precisa ser acima de 0
	-- ADD
	CONSTRAINT chk_inv_qttyAboveZero CHECK (quantidade >= 0)
) ENGINE=InnoDB;
CREATE TABLE estoque_loja (
	id_estoque INT PRIMARY KEY, id_comerciante INT NOT NULL, id_item INT NOT NULL,
	quantidade INT NOT NULL,
	CONSTRAINT fk_estoque_com FOREIGN KEY (id_comerciante) REFERENCES comerciante(id_comerciante),
	CONSTRAINT fk_estoque_item FOREIGN KEY (id_item) REFERENCES item(id_item),
	-- EXP quantidade precisa ser acima de 0
	-- ADD
	CONSTRAINT chk_est_qttyAboveZero CHECK (quantidade >= 0)
) ENGINE=InnoDB;

INSERT INTO item (id_item,nome,categoria,raridade,preco,status_item) VALUES (204,'Coroa do Eclipse','Armadura','Unico',950,'Ativo');
INSERT INTO item (id_item,nome,categoria,raridade,preco,status_item) VALUES (202,'Item_02','Consumivel','Epico',60,'Ativo');
INSERT INTO comerciante (id_comerciante,nome,regiao) VALUES (2,'Mercador_2','Floresta');
INSERT INTO inventario (id_inventario,id_personagem,id_item,quantidade) VALUES (1003,104,204,4);
INSERT INTO estoque_loja (id_estoque,id_comerciante,id_item,quantidade) VALUES (2001,2,202,7);

-- Instrução legal
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade - 3 WHERE id_estoque = 2001;
UPDATE inventario SET quantidade = quantidade + 3 WHERE id_inventario = 1003;
COMMIT;

-- Instrução ilegal
START TRANSACTION;
UPDATE estoque_loja SET quantidade = quantidade - 30000 WHERE id_estoque = 2001;
UPDATE inventario SET quantidade = quantidade + 30000 WHERE id_inventario = 1003;
COMMIT;
```
---

## Cenário 3
### Esperado: 
- Realizar uma transação e COMMIT-ar-la
- Voltar para o estado antes da transação

### Erros detectados
1. Não é possível dar ROLLBACK depois do COMMIT :( 

---

## Cenário 4
### Esperado:
- Começar a transação
- Criar um SAVEPOINT antes de uma alteração
- Retornar a esse SAVEPOINT depois da alteração

### Resultado: 
Sucesso, a única alteração feita foi a adição de 40 ```moedas``` à ```id_personagem = 104```.

### SQL rodado para o teste (e de validação)
```
-- Criando a database, as tabelas e os INSERTs
DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

CREATE TABLE personagem (
	id_personagem INT PRIMARY KEY, id_jogador INT NOT NULL, nome VARCHAR(80) NOT NULL,
	-- REM classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NULL
	-- EXP moedas precisam ser NOT NULL e ter CHECK 
	classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NOT NULL,
	-- ADD
	CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0)
) ENGINE=InnoDB;

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (104,5,'Heroi_04','Mago',13,1316);
INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (106,7,'Heroi_06','Arqueiro',19,1474);

-- Executando operação do cenário, exatamente como descrita no material dado, porém com SELECTs antes e depois para monitorar as diferenças
-- CENÁRIO 4: Retorno parcial: qual alteração será preservada?

SELECT id_personagem,moedas FROM personagem;
-- Esperado: 1316, 1474

START TRANSACTION;
UPDATE personagem SET moedas = moedas + 40 WHERE id_personagem = 104;
SAVEPOINT ponto_seguro;
UPDATE personagem SET moedas = moedas - 25 WHERE id_personagem = 106;
ROLLBACK TO SAVEPOINT ponto_seguro;
COMMIT;

SELECT id_personagem,moedas FROM personagem;
-- Esperado: 1356, 1474

-- Resultado: Tudo exatamente como esperado.
```
---

## Cenário 5
### Esperado:
- Iniciar a transação
- Descontar 9000 moedas do ```id_personagem = 107```
- Diminuir 1 ```quantidade``` em ```id_estoque = 2002```
- Verificar o que acontece em caso de falta de moedas

### Resultado:
O ```chk_saldoAboveZero``` não permitiu que a transação seja executada por falta de moedas, ou seja, o problema proposto já está resolvido.

### SQL rodado para o teste (e de validação)
```
-- Criando a database, as tabelas (e suas dependencias) e os INSERTs

DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

-- deps

CREATE TABLE item (
	id_item INT PRIMARY KEY, nome VARCHAR(80) NOT NULL, categoria VARCHAR(30) NOT NULL,
	raridade VARCHAR(20) NOT NULL, preco INT NULL, status_item VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE comerciante (
	id_comerciante INT PRIMARY KEY, nome VARCHAR(80) NOT NULL, regiao VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

-- explicitos

CREATE TABLE personagem (
	id_personagem INT PRIMARY KEY, id_jogador INT NOT NULL, nome VARCHAR(80) NOT NULL,
	-- REM classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NULL
	-- EXP moedas precisam ser NOT NULL e ter CHECK 
	classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NOT NULL,
	-- ADD
	CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0)
) ENGINE=InnoDB;

CREATE TABLE estoque_loja (
	id_estoque INT PRIMARY KEY, id_comerciante INT NOT NULL, id_item INT NOT NULL,
	quantidade INT NOT NULL,
	CONSTRAINT fk_estoque_com FOREIGN KEY (id_comerciante) REFERENCES comerciante(id_comerciante),
	CONSTRAINT fk_estoque_item FOREIGN KEY (id_item) REFERENCES item(id_item),
	-- EXP quantidade precisa ser acima de 0
	-- ADD
	CONSTRAINT chk_est_qttyAboveZero CHECK (quantidade >= 0)
) ENGINE=InnoDB;

INSERT INTO item (id_item,nome,categoria,raridade,preco,status_item) VALUES (203,'Item_03','Arma','Comum',75,'Ativo');
INSERT INTO comerciante (id_comerciante,nome,regiao) VALUES (3,'Mercador_3','Capital');

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (107,8,'Heroi_07','Curandeiro',22,1553);
INSERT INTO estoque_loja (id_estoque,id_comerciante,id_item,quantidade) VALUES (2002,3,203,9);

-- Rodando as instruções como passadas no material, porém com SELECTs para monitorar as diferenças

-- CENÁRIO 5: Compra que não verifica saldo suficiente.

SELECT moedas FROM personagem WHERE id_personagem = 107;
SELECT quantidade FROM estoque_loja WHERE id_estoque = 2002;

START TRANSACTION;
UPDATE personagem SET moedas = moedas - 9000 WHERE id_personagem = 107;
UPDATE estoque_loja SET quantidade = quantidade - 1 WHERE id_estoque = 2002;
COMMIT;

SELECT moedas FROM personagem WHERE id_personagem = 107;
SELECT quantidade FROM estoque_loja WHERE id_estoque = 2002;
```
---

## Cenário 6
### Esperado:
- ```moedas``` voltarem à quantidade pré-transação pelo ```ROLLBACK```
- Tabela temporária ```diagnostico_temporario``` ser criada dentro da transação e ser destruída ao seu fim

### Erros detectados
1. O personagem ```id_personagem = 108``` continua com as ```moedas``` ganhas mesmo depois do ROLLBACK
2. A tabela ```diagnostico_temporario``` continua existindo mesmo depois de terminada a transação

### Código consertado
```
START TRANSACTION;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
ROLLBACK;
```

### SQL rodado para o teste
```
-- Criando a database, a tabela e os INSERT

DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

CREATE TABLE personagem (
	id_personagem INT PRIMARY KEY, id_jogador INT NOT NULL, nome VARCHAR(80) NOT NULL,
	-- REM classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NULL
	-- EXP moedas precisam ser NOT NULL e ter CHECK 
	classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NOT NULL,
	-- ADD
	CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0)
) ENGINE=InnoDB;

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (108,9,'Heroi_08','Mago',25,1632);

-- Rodando as instruções como passadas no material, porém com SELECTs para monitorar as diferenças

-- CENÁRIO 6: DDL dentro da transação (testar em cópia descartável).

SELECT moedas FROM personagem WHERE id_personagem = 108;

START TRANSACTION;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;

SELECT moedas FROM personagem WHERE id_personagem = 108;
SELECT * FROM diagnostico_temporario;

ROLLBACK;

SELECT moedas FROM personagem WHERE id_personagem = 108;
SELECT * FROM diagnostico_temporario;

-- Verifique o saldo e a existência da tabela.

-- Detectado erro Nº1 e Nº2, adicionado um DROP TABLE no final
-- Apagando a tabela diagnostico_temporario primeiro
DROP TABLE IF EXISTS diagnostico_temporario;

SELECT moedas FROM personagem WHERE id_personagem = 108;

START TRANSACTION;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;

SELECT moedas FROM personagem WHERE id_personagem = 108;
SELECT * FROM diagnostico_temporario;

DROP TABLE IF EXISTS diagnostico_temporario;
ROLLBACK;

SELECT moedas FROM personagem WHERE id_personagem = 108;
-- SELECT * FROM diagnostico_temporario;
-- Como esperado, essa instrução retorna um erro dizendo que a tabela não existe. Ela foi comentada para o código executar fluidamente ao invés de travar.
-- Erro Nº2 solucionado.
-- Isolando erro Nº1:

START TRANSACTION;
SELECT moedas FROM personagem WHERE id_personagem = 108;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
ROLLBACK;
SELECT moedas FROM personagem WHERE id_personagem = 108;

-- Quando executado sem a criação da tabela, o ROLLBACK funciona como esperado?
-- Readicionando a tabela

START TRANSACTION;
SELECT moedas FROM personagem WHERE id_personagem = 108;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
DROP TABLE IF EXISTS diagnostico_temporario;
ROLLBACK;
SELECT moedas FROM personagem WHERE id_personagem = 108;

-- "Comandos DDL podem causar confirmação implícita". Usando keyword TEMPORARY

START TRANSACTION;
SELECT moedas FROM personagem WHERE id_personagem = 108;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
DROP TABLE IF EXISTS diagnostico_temporario;
ROLLBACK;
SELECT moedas FROM personagem WHERE id_personagem = 108;

-- Não funcionou, testando keyword TEMPORARY no DROP

START TRANSACTION;
SELECT moedas FROM personagem WHERE id_personagem = 108;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
DROP TEMPORARY TABLE IF EXISTS diagnostico_temporario;
ROLLBACK;
SELECT moedas FROM personagem WHERE id_personagem = 108;

-- Erro Nº2 solucionado. É necessário o DROP [...] TABLE?

START TRANSACTION;
SELECT moedas FROM personagem WHERE id_personagem = 108;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
ROLLBACK;
SELECT * FROM diagnostico_temporario;
SELECT moedas FROM personagem WHERE id_personagem = 108;

-- diagnostico_temporario é automaticamennte DROP-ada após ROOLBACK, 1 instrução economizada.
```

### Código de validação:
```
DROP DATABASE IF EXISTS eldoria_db;
CREATE DATABASE eldoria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE eldoria_db;

CREATE TABLE personagem (
	id_personagem INT PRIMARY KEY, id_jogador INT NOT NULL, nome VARCHAR(80) NOT NULL,
	-- REM classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NULL
	-- EXP moedas precisam ser NOT NULL e ter CHECK 
	classe VARCHAR(30) NOT NULL, nivel INT NOT NULL, moedas INT NOT NULL,
	-- ADD
	CONSTRAINT chk_saldoAboveZero CHECK (moedas >= 0)
) ENGINE=InnoDB;

INSERT INTO personagem (id_personagem,id_jogador,nome,classe,nivel,moedas) VALUES (108,9,'Heroi_08','Mago',25,1632);

SELECT moedas FROM personagem WHERE id_personagem = 108;
START TRANSACTION;
UPDATE personagem SET moedas = moedas + 70 WHERE id_personagem = 108;
CREATE TEMPORARY TABLE diagnostico_temporario (id INT PRIMARY KEY) ENGINE=InnoDB;
ROLLBACK;
SELECT moedas FROM personagem WHERE id_personagem = 108;

```
