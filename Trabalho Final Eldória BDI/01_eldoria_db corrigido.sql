-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: eldoria_db
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `comerciante`
--

DROP TABLE IF EXISTS `comerciante`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `comerciante` (
  `id_comerciante` int(11) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `regiao` varchar(40) NOT NULL,
  PRIMARY KEY (`id_comerciante`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comerciante`
--

LOCK TABLES `comerciante` WRITE;
/*!40000 ALTER TABLE `comerciante` DISABLE KEYS */;
INSERT INTO `comerciante` VALUES (1,'Mercador_1','Montanha'),(2,'Mercador_2','Floresta'),(3,'Mercador_3','Capital'),(4,'Mercador_4','Porto'),(5,'Mercador_5','Montanha'),(6,'Mercador_6','Floresta');
/*!40000 ALTER TABLE `comerciante` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `compra`
--

DROP TABLE IF EXISTS `compra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `compra` (
  `id_compra` int(11) NOT NULL,
  `id_personagem` int(11) NOT NULL,
  `id_comerciante` int(11) NOT NULL,
  `data_compra` date NOT NULL,
  `status_compra` varchar(20) NOT NULL,
  `valor_total` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_compra`),
  KEY `fk_compra_com` (`id_comerciante`),
  KEY `fk_compra_personagem` (`id_personagem`),
  CONSTRAINT `fk_compra_com` FOREIGN KEY (`id_comerciante`) REFERENCES `comerciante` (`id_comerciante`),
  CONSTRAINT `fk_compra_personagem` FOREIGN KEY (`id_personagem`) REFERENCES `personagem` (`id_personagem`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `compra`
--

LOCK TABLES `compra` WRITE;
/*!40000 ALTER TABLE `compra` DISABLE KEYS */;
INSERT INTO `compra` VALUES (501,101,1,'2026-10-02','Concluida',200),(502,102,2,'2026-10-03','Concluida',120),(504,104,4,'2026-10-05','Cancelada',100),(506,107,1,'2026-10-07','Concluida',90),(507,108,2,'2026-10-08','Concluida',120),(508,109,3,'2026-10-09','Concluida',150),(509,110,4,'2026-10-10','Concluida',180),(510,111,5,'2026-10-11','Concluida',60),(512,113,1,'2026-10-13','Concluida',120),(513,114,2,'2026-10-14','Concluida',150),(514,115,3,'2026-10-15','Concluida',180),(515,116,4,'2026-10-16','Concluida',60),(516,117,5,'2026-10-17','Concluida',90),(517,118,6,'2026-10-18','Concluida',120),(518,119,1,'2026-10-19','Concluida',150);
/*!40000 ALTER TABLE `compra` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `compra_item`
--

DROP TABLE IF EXISTS `compra_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `compra_item` (
  `id_linha` int(11) NOT NULL,
  `id_compra` int(11) NOT NULL,
  `id_item` int(11) NOT NULL,
  `quantidade` int(11) NOT NULL,
  `preco_unitario` int(11) NOT NULL,
  PRIMARY KEY (`id_linha`),
  KEY `fk_linha_compra` (`id_compra`),
  KEY `fk_linha_item` (`id_item`),
  CONSTRAINT `fk_linha_compra` FOREIGN KEY (`id_compra`) REFERENCES `compra` (`id_compra`),
  CONSTRAINT `fk_linha_item` FOREIGN KEY (`id_item`) REFERENCES `item` (`id_item`),
  CONSTRAINT `ck_linha_quantidade` CHECK (`quantidade` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `compra_item`
--

LOCK TABLES `compra_item` WRITE;
/*!40000 ALTER TABLE `compra_item` DISABLE KEYS */;
INSERT INTO `compra_item` VALUES (3001,501,201,2,120),(3002,502,203,1,120),(3004,504,204,1,100),(3006,506,207,1,90),(3007,507,208,1,120),(3008,508,209,1,150),(3009,509,210,1,180),(3013,513,214,1,150),(3014,514,215,1,180),(3015,515,216,1,60),(3016,516,217,1,90),(3017,517,218,1,120),(3018,518,201,1,150);
/*!40000 ALTER TABLE `compra_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estoque_loja`
--

DROP TABLE IF EXISTS `estoque_loja`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `estoque_loja` (
  `id_estoque` int(11) NOT NULL,
  `id_comerciante` int(11) NOT NULL,
  `id_item` int(11) NOT NULL,
  `quantidade` int(11) NOT NULL,
  PRIMARY KEY (`id_estoque`),
  KEY `fk_estoque_com` (`id_comerciante`),
  KEY `fk_estoque_item` (`id_item`),
  CONSTRAINT `fk_estoque_com` FOREIGN KEY (`id_comerciante`) REFERENCES `comerciante` (`id_comerciante`),
  CONSTRAINT `fk_estoque_item` FOREIGN KEY (`id_item`) REFERENCES `item` (`id_item`),
  CONSTRAINT `ck_estoque_quantidade` CHECK (`quantidade` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estoque_loja`
--

LOCK TABLES `estoque_loja` WRITE;
/*!40000 ALTER TABLE `estoque_loja` DISABLE KEYS */;
INSERT INTO `estoque_loja` VALUES (2001,2,202,4),(2002,3,203,9),(2003,4,204,11),(2004,1,209,8),(2005,6,206,15),(2006,1,207,17),(2007,2,208,19),(2008,3,209,21),(2010,5,211,6),(2011,6,212,8),(2012,1,213,10),(2013,2,214,12),(2014,3,215,14),(2015,4,216,16),(2016,5,217,18),(2017,2,207,0),(2018,1,201,22),(2019,2,202,5),(2020,3,203,7),(2021,4,204,9),(2022,5,205,11),(2023,6,206,13),(2024,1,207,15),(2025,2,208,17),(2026,3,209,19),(2027,4,210,21),(2028,5,211,23),(2029,6,212,6);
/*!40000 ALTER TABLE `estoque_loja` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventario`
--

DROP TABLE IF EXISTS `inventario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventario` (
  `id_inventario` int(11) NOT NULL AUTO_INCREMENT,
  `id_personagem` int(11) NOT NULL,
  `id_item` int(11) NOT NULL,
  `quantidade` int(11) NOT NULL,
  PRIMARY KEY (`id_inventario`),
  UNIQUE KEY `uq_inventario` (`id_personagem`,`id_item`),
  KEY `fk_inv_item` (`id_item`),
  CONSTRAINT `fk_inv_item` FOREIGN KEY (`id_item`) REFERENCES `item` (`id_item`),
  CONSTRAINT `fk_inv_personagem` FOREIGN KEY (`id_personagem`) REFERENCES `personagem` (`id_personagem`),
  CONSTRAINT `chk_inv_qttyAboveZero` CHECK (`quantidade` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=1036 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventario`
--

LOCK TABLES `inventario` WRITE;
/*!40000 ALTER TABLE `inventario` DISABLE KEYS */;
INSERT INTO `inventario` VALUES (1001,102,201,5),(1003,104,204,7),(1005,106,206,2),(1006,107,207,3),(1008,109,209,1),(1009,110,210,2),(1010,111,211,3),(1012,113,213,1),(1013,108,204,1),(1014,109,204,1),(1015,116,216,4),(1016,117,217,1),(1017,118,218,2),(1018,119,201,3),(1019,120,202,4),(1020,121,203,1),(1022,123,205,3),(1024,125,207,1),(1025,101,208,2),(1026,102,209,3),(1027,103,210,4),(1028,104,211,1),(1030,106,213,3),(1031,107,214,4),(1032,108,215,1),(1033,109,216,2),(1034,110,217,3),(1035,111,218,4);
/*!40000 ALTER TABLE `inventario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item`
--

DROP TABLE IF EXISTS `item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `item` (
  `id_item` int(11) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `categoria` varchar(30) NOT NULL,
  `raridade` varchar(20) NOT NULL,
  `preco` int(11) NOT NULL,
  `status_item` varchar(20) NOT NULL,
  PRIMARY KEY (`id_item`),
  CONSTRAINT `chk_item_preco` CHECK (`preco` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item`
--

LOCK TABLES `item` WRITE;
/*!40000 ALTER TABLE `item` DISABLE KEYS */;
INSERT INTO `item` VALUES (201,'Item_01','Armadura','Raro',45,'Ativo'),(202,'Item_02','Consumivel','Epico',60,'Ativo'),(203,'Item_03','Arma','Comum',75,'Ativo'),(204,'Coroa do Eclipse','Armadura','Unico',950,'Ativo'),(205,'Item_05','Consumivel','Epico',105,'Ativo'),(206,'Item_06','Arma','Comum',120,'Ativo'),(207,'Item_07','Armadura','Raro',135,'Ativo'),(208,'Item_08','Consumivel','Epico',150,'Ativo'),(209,'Arco Antigo','Arma','Raro',180,'Descontinuado'),(210,'Item_10','Armadura','Raro',180,'Ativo'),(211,'Item_11','Consumivel','Epico',195,'Ativo'),(212,'Item_12','Arma','Comum',210,'Ativo'),(213,'Item_13','Armadura','Raro',225,'Ativo'),(214,'Item_14','Consumivel','Epico',240,'Ativo'),(215,'Orbe Sem Preco','Consumivel','Comum',0,'Inativo'),(216,'Item_16','Armadura','Raro',270,'Ativo'),(217,'Item_17','Consumivel','Epico',285,'Ativo'),(218,'Item_18','Arma','Comum',300,'Ativo'),(219,'Item Teste Valido','Arma','Comum',50,'Ativo');
/*!40000 ALTER TABLE `item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jogador`
--

DROP TABLE IF EXISTS `jogador`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `jogador` (
  `id_jogador` int(11) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `email` varchar(120) NOT NULL,
  `data_cadastro` date NOT NULL,
  PRIMARY KEY (`id_jogador`),
  UNIQUE KEY `uk_jogador_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jogador`
--

LOCK TABLES `jogador` WRITE;
/*!40000 ALTER TABLE `jogador` DISABLE KEYS */;
INSERT INTO `jogador` VALUES (1,'Jogador_01','jogador01@eldoria.test','2026-02-12'),(2,'Jogador_02','jogador02@eldoria.test','2026-03-12'),(3,'Jogador_03','jogador03@eldoria.test','2026-04-12'),(4,'Jogador_04','jogador04@eldoria.test','2026-05-12'),(5,'Jogador_05','jogador05@eldoria.test','2026-06-12'),(6,'Jogador_06','jogador06@eldoria.test','2026-07-12'),(7,'Jogador_07','jogador07@eldoria.test','2026-08-12'),(8,'Jogador_08','jogador08@eldoria.test','2026-09-12'),(9,'Jogador_09','jogador09@eldoria.test','2026-01-12'),(10,'Jogador_10','jogador10@eldoria.test','2026-02-12'),(11,'Jogador_11','jogador11@eldoria.test','2026-03-12'),(12,'Jogador_12','jogador12@eldoria.test','2026-04-12'),(13,'Jogador_13','jogador13@eldoria.test','2026-05-12'),(14,'Jogador_14','jogador14@eldoria.test','2026-06-12'),(15,'Jogador_15','jogador15@eldoria.test','2026-07-12'),(16,'Jogador_16','jogador16@eldoria.test','2026-08-12'),(17,'Jogador_17','jogador17@eldoria.test','2026-09-12'),(18,'Jogador_18','jogador18@eldoria.test','2026-01-12'),(19,'Jogador_19','jogador19@eldoria.test','2026-02-12'),(20,'Jogador_20','jogador20@eldoria.test','2026-03-12'),(21,'Jogador_21','jogador21@eldoria.test','2026-11-22');
/*!40000 ALTER TABLE `jogador` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personagem`
--

DROP TABLE IF EXISTS `personagem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `personagem` (
  `id_personagem` int(11) NOT NULL,
  `id_jogador` int(11) NOT NULL,
  `nome` varchar(80) NOT NULL,
  `classe` varchar(30) NOT NULL,
  `nivel` int(11) NOT NULL,
  `moedas` int(11) NOT NULL,
  PRIMARY KEY (`id_personagem`),
  KEY `fk_personagem_jogador` (`id_jogador`),
  CONSTRAINT `fk_personagem_jogador` FOREIGN KEY (`id_jogador`) REFERENCES `jogador` (`id_jogador`),
  CONSTRAINT `chk_saldoAboveZero` CHECK (`moedas` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personagem`
--

LOCK TABLES `personagem` WRITE;
/*!40000 ALTER TABLE `personagem` DISABLE KEYS */;
INSERT INTO `personagem` VALUES (101,2,'Heroi_01','Guerreiro',4,979),(102,3,'Heroi_02','Arqueiro',7,1258),(103,4,'Heroi_03','Curandeiro',10,1237),(104,5,'Heroi_04','Mago',13,1356),(106,7,'Heroi_06','Arqueiro',19,1474),(107,8,'Heroi_07','Curandeiro',22,1553),(108,9,'Heroi_08','Mago',25,1632),(109,10,'Heroi_09','Guerreiro',28,1711),(110,11,'Heroi_10','Arqueiro',31,1790),(111,12,'Heroi_11','Curandeiro',34,1869),(113,14,'Heroi_13','Guerreiro',40,2027),(114,15,'Heroi_14','Arqueiro',43,2106),(115,16,'Heroi_15','Curandeiro',1,2185),(116,17,'Heroi_16','Mago',4,2264),(117,18,'Heroi_17','Guerreiro',7,2343),(118,19,'Heroi_18','Arqueiro',10,2422),(119,20,'Heroi_19','Curandeiro',13,2501),(120,20,'Heroi_20','Arqueiro',0,850),(121,2,'Heroi_21','Guerreiro',19,2659),(122,3,'Heroi_22','Arqueiro',22,1038),(123,4,'Heroi_23','Curandeiro',25,1117),(125,6,'Heroi_25','Guerreiro',31,1275);
/*!40000 ALTER TABLE `personagem` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'eldoria_db'
--

--
-- Dumping routines for database 'eldoria_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-22 18:07:33
