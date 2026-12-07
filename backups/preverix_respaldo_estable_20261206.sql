-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: preverix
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
-- Current Database: `preverix`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `preverix` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `preverix`;

--
-- Table structure for table `accion`
--

DROP TABLE IF EXISTS `accion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accion` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `plan_accion_id` int(10) unsigned NOT NULL,
  `paso` text NOT NULL,
  `cargo_id` int(10) unsigned DEFAULT NULL,
  `canal` varchar(255) DEFAULT NULL,
  `pertinencia` varchar(500) DEFAULT NULL,
  `confianza` varchar(500) DEFAULT NULL,
  `estado` enum('pendiente','en_gestion','completado','bloqueado','no_requerido') NOT NULL DEFAULT 'pendiente',
  PRIMARY KEY (`id`),
  KEY `idx_accion_plan_estado` (`plan_accion_id`,`estado`),
  KEY `idx_accion_cargo` (`cargo_id`),
  CONSTRAINT `fk_accion_cargo` FOREIGN KEY (`cargo_id`) REFERENCES `cargo` (`id`),
  CONSTRAINT `fk_accion_plan_accion` FOREIGN KEY (`plan_accion_id`) REFERENCES `plan_accion` (`id`),
  CONSTRAINT `chk_accion_estado` CHECK (`estado` in ('pendiente','en_gestion','completado','bloqueado','no_requerido'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accion`
--

LOCK TABLES `accion` WRITE;
/*!40000 ALTER TABLE `accion` DISABLE KEYS */;
/*!40000 ALTER TABLE `accion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accion_afirmacion`
--

DROP TABLE IF EXISTS `accion_afirmacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accion_afirmacion` (
  `accion_id` int(10) unsigned NOT NULL,
  `afirmacion_id` int(10) unsigned NOT NULL,
  `tipo_respaldo` enum('existencia_area_interes','relacion_compra','relacion_especificacion_tecnica','relacion_recepcion') NOT NULL,
  PRIMARY KEY (`accion_id`,`afirmacion_id`),
  KEY `idx_accion_afirmacion_tipo` (`accion_id`,`tipo_respaldo`),
  KEY `idx_accion_afirmacion_afirmacion` (`afirmacion_id`),
  CONSTRAINT `fk_accion_afirmacion_accion` FOREIGN KEY (`accion_id`) REFERENCES `accion` (`id`),
  CONSTRAINT `fk_accion_afirmacion_afirmacion` FOREIGN KEY (`afirmacion_id`) REFERENCES `afirmacion` (`id`),
  CONSTRAINT `chk_accion_afirmacion_tipo` CHECK (`tipo_respaldo` in ('existencia_area_interes','relacion_compra','relacion_especificacion_tecnica','relacion_recepcion'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accion_afirmacion`
--

LOCK TABLES `accion_afirmacion` WRITE;
/*!40000 ALTER TABLE `accion_afirmacion` DISABLE KEYS */;
/*!40000 ALTER TABLE `accion_afirmacion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `afirmacion`
--

DROP TABLE IF EXISTS `afirmacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `afirmacion` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `fuente_id` int(10) unsigned NOT NULL,
  `sujeto` varchar(500) NOT NULL,
  `atributo` varchar(500) NOT NULL,
  `valor` varchar(1000) NOT NULL,
  `texto_literal` text NOT NULL,
  `estado_evidencia` enum('verificado_oficial','corroborado','no_verificado','sugerido_por_preverix','parcial','historico','sin_evidencia') NOT NULL DEFAULT 'no_verificado',
  `vigencia` enum('vigente','historica','indeterminada') NOT NULL DEFAULT 'indeterminada',
  `version_actual` int(10) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_afirmacion_fuente` (`fuente_id`),
  KEY `idx_afirmacion_estado_vigencia` (`estado_evidencia`,`vigencia`),
  CONSTRAINT `fk_afirmacion_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `chk_version` CHECK (`version_actual` >= 1),
  CONSTRAINT `chk_afirmacion_estados` CHECK (`estado_evidencia` in ('verificado_oficial','corroborado','no_verificado','sugerido_por_preverix','parcial','historico','sin_evidencia') and `vigencia` in ('vigente','historica','indeterminada')),
  CONSTRAINT `chk_afirmacion_contenido` CHECK (char_length(trim(`sujeto`)) > 0 and char_length(trim(`atributo`)) > 0 and char_length(trim(`valor`)) > 0 and char_length(trim(`texto_literal`)) > 0)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `afirmacion`
--

LOCK TABLES `afirmacion` WRITE;
/*!40000 ALTER TABLE `afirmacion` DISABLE KEYS */;
INSERT INTO `afirmacion` VALUES (1,2,'Minera Las Bambas','titulo_informe_sostenibilidad_2024','Las Bambas Sustainability Report 2024','Las Bambas Sustainability Report 2024','verificado_oficial','indeterminada',1),(2,2,'Minera Las Bambas','fecha_publicacion_informe_sostenibilidad_2024','24 October 2025','Posted on 24 October 2025 at 1:40pm, Hong Kong time (HKT)','verificado_oficial','historica',1),(3,3,'Minera Las Bambas','titulo_presentacion_inversionistas_2025','Las Bambas Outlook – Investors trip in May 2025','Las Bambas Outlook – Investors trip in May 2025','verificado_oficial','historica',1);
/*!40000 ALTER TABLE `afirmacion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_before_insert
BEFORE INSERT ON afirmacion
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id
      AND tipo_fuente = 'oficial'
      AND enlace IS NOT NULL
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Toda afirmacion requiere una fuente oficial con URL';
  END IF;
  SET NEW.version_actual = 1;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_after_insert
AFTER INSERT ON afirmacion
FOR EACH ROW
BEGIN
  INSERT INTO afirmacion_version (
    afirmacion_id,
    numero_version,
    fuente_id,
    sujeto,
    atributo,
    valor,
    texto_literal,
    estado_evidencia,
    vigencia,
    estado_version
  )
  VALUES (
    NEW.id,
    NEW.version_actual,
    NEW.fuente_id,
    NEW.sujeto,
    NEW.atributo,
    NEW.valor,
    NEW.texto_literal,
    NEW.estado_evidencia,
    NEW.vigencia,
    'vigente'
  );
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_before_update
BEFORE UPDATE ON afirmacion
FOR EACH ROW
BEGIN
  IF NOT (NEW.id <=> OLD.id) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El identificador de una afirmacion no se puede modificar';
  END IF;

  IF NOT (
    NEW.fuente_id <=> OLD.fuente_id
    AND NEW.sujeto <=> OLD.sujeto
    AND NEW.atributo <=> OLD.atributo
    AND NEW.valor <=> OLD.valor
    AND NEW.texto_literal <=> OLD.texto_literal
    AND NEW.estado_evidencia <=> OLD.estado_evidencia
    AND NEW.vigencia <=> OLD.vigencia
  ) THEN
    SET NEW.version_actual = OLD.version_actual + 1;
  ELSE
    SET NEW.version_actual = OLD.version_actual;
  END IF;

  IF NEW.version_actual > OLD.version_actual AND NOT EXISTS (
    SELECT 1 FROM afirmacion_version
    WHERE afirmacion_id = OLD.id
      AND numero_version = OLD.version_actual
      AND estado_version = 'vigente'
      AND fuente_id = OLD.fuente_id
      AND sujeto <=> OLD.sujeto
      AND atributo <=> OLD.atributo
      AND valor <=> OLD.valor
      AND texto_literal <=> OLD.texto_literal
      AND estado_evidencia <=> OLD.estado_evidencia
      AND vigencia <=> OLD.vigencia
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La version vigente de la afirmacion no coincide con el registro actual';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id
      AND tipo_fuente = 'oficial'
      AND enlace IS NOT NULL
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Toda afirmacion requiere una fuente oficial con URL';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_after_update
AFTER UPDATE ON afirmacion
FOR EACH ROW
BEGIN
  IF NEW.version_actual > OLD.version_actual THEN
    UPDATE afirmacion_version
    SET estado_version = 'historico'
    WHERE afirmacion_id = OLD.id
      AND numero_version = OLD.version_actual
      AND estado_version = 'vigente';

    INSERT INTO afirmacion_version (
      afirmacion_id,
      numero_version,
      fuente_id,
      sujeto,
      atributo,
      valor,
      texto_literal,
      estado_evidencia,
      vigencia,
      estado_version
    )
    VALUES (
      NEW.id,
      NEW.version_actual,
      NEW.fuente_id,
      NEW.sujeto,
      NEW.atributo,
      NEW.valor,
      NEW.texto_literal,
      NEW.estado_evidencia,
      NEW.vigencia,
      'vigente'
    );
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `afirmacion_version`
--

DROP TABLE IF EXISTS `afirmacion_version`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `afirmacion_version` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `afirmacion_id` int(10) unsigned NOT NULL,
  `numero_version` int(10) unsigned NOT NULL,
  `fuente_id` int(10) unsigned NOT NULL,
  `sujeto` varchar(500) NOT NULL,
  `atributo` varchar(500) NOT NULL,
  `valor` varchar(1000) NOT NULL,
  `texto_literal` text NOT NULL,
  `estado_evidencia` enum('verificado_oficial','corroborado','no_verificado','sugerido_por_preverix','parcial','historico','sin_evidencia') NOT NULL,
  `vigencia` enum('vigente','historica','indeterminada') NOT NULL,
  `estado_version` enum('vigente','historico') NOT NULL,
  `creada_en` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_afirmacion_version_numero` (`afirmacion_id`,`numero_version`),
  KEY `idx_afirmacion_version_estado` (`estado_evidencia`,`vigencia`),
  KEY `idx_afirmacion_version_ciclo` (`afirmacion_id`,`estado_version`),
  KEY `fk_afirmacion_version_fuente` (`fuente_id`),
  CONSTRAINT `fk_afirmacion_version_afirmacion` FOREIGN KEY (`afirmacion_id`) REFERENCES `afirmacion` (`id`),
  CONSTRAINT `fk_afirmacion_version_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `chk_afirmacion_version_numero` CHECK (`numero_version` >= 1),
  CONSTRAINT `chk_afirmacion_version_estados` CHECK (`estado_evidencia` in ('verificado_oficial','corroborado','no_verificado','sugerido_por_preverix','parcial','historico','sin_evidencia') and `vigencia` in ('vigente','historica','indeterminada') and `estado_version` in ('vigente','historico'))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `afirmacion_version`
--

LOCK TABLES `afirmacion_version` WRITE;
/*!40000 ALTER TABLE `afirmacion_version` DISABLE KEYS */;
INSERT INTO `afirmacion_version` VALUES (1,1,1,2,'Minera Las Bambas','titulo_informe_sostenibilidad_2024','Las Bambas Sustainability Report 2024','Las Bambas Sustainability Report 2024','verificado_oficial','indeterminada','vigente','2026-12-06 14:46:29'),(2,2,1,2,'Minera Las Bambas','fecha_publicacion_informe_sostenibilidad_2024','24 October 2025','Posted on 24 October 2025 at 1:40pm, Hong Kong time (HKT)','verificado_oficial','historica','vigente','2026-12-06 14:46:29'),(3,3,1,3,'Minera Las Bambas','titulo_presentacion_inversionistas_2025','Las Bambas Outlook – Investors trip in May 2025','Las Bambas Outlook – Investors trip in May 2025','verificado_oficial','historica','vigente','2026-12-06 14:46:29');
/*!40000 ALTER TABLE `afirmacion_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_version_before_insert
BEFORE INSERT ON afirmacion_version
FOR EACH ROW
BEGIN
  DECLARE parent_version INT UNSIGNED;
  DECLARE parent_source INT UNSIGNED;
  DECLARE parent_subject VARCHAR(500);
  DECLARE parent_attribute VARCHAR(500);
  DECLARE parent_value VARCHAR(1000);
  DECLARE parent_literal TEXT;
  DECLARE parent_evidence VARCHAR(40);
  DECLARE parent_validity VARCHAR(20);

  SELECT
    version_actual,
    fuente_id,
    sujeto,
    atributo,
    valor,
    texto_literal,
    estado_evidencia,
    vigencia
  INTO
    parent_version,
    parent_source,
    parent_subject,
    parent_attribute,
    parent_value,
    parent_literal,
    parent_evidence,
    parent_validity
  FROM afirmacion
  WHERE id = NEW.afirmacion_id;

  IF NOT (
    NEW.numero_version = parent_version
    AND NEW.fuente_id = parent_source
    AND NEW.sujeto <=> parent_subject
    AND NEW.atributo <=> parent_attribute
    AND NEW.valor <=> parent_value
    AND NEW.texto_literal <=> parent_literal
    AND NEW.estado_evidencia = parent_evidence
    AND NEW.vigencia = parent_validity
    AND NEW.estado_version = 'vigente'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La version debe coincidir con la version actual de la afirmacion';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_version_before_update
BEFORE UPDATE ON afirmacion_version
FOR EACH ROW
BEGIN
  DECLARE parent_version INT UNSIGNED;

  SELECT version_actual
  INTO parent_version
  FROM afirmacion
  WHERE id = OLD.afirmacion_id;

  IF NOT (
    NEW.id <=> OLD.id
    AND NEW.afirmacion_id <=> OLD.afirmacion_id
    AND NEW.numero_version <=> OLD.numero_version
    AND NEW.fuente_id <=> OLD.fuente_id
    AND NEW.sujeto <=> OLD.sujeto
    AND NEW.atributo <=> OLD.atributo
    AND NEW.valor <=> OLD.valor
    AND NEW.texto_literal <=> OLD.texto_literal
    AND NEW.estado_evidencia <=> OLD.estado_evidencia
    AND NEW.vigencia <=> OLD.vigencia
    AND NEW.creada_en <=> OLD.creada_en
    AND NEW.estado_version = 'historico'
    AND OLD.estado_version = 'vigente'
    AND OLD.numero_version < parent_version
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La version de una afirmacion es inmutable y solo se archiva tras una correccion';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_afirmacion_version_before_delete
BEFORE DELETE ON afirmacion_version
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No se permite eliminar versiones de afirmaciones';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `cargo`
--

DROP TABLE IF EXISTS `cargo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cargo` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `titulo_original` varchar(500) NOT NULL,
  `idioma` varchar(50) NOT NULL,
  `titulo_traduccion` varchar(500) DEFAULT NULL,
  `familia` enum('Compras de bienes','Contratos','Usuario técnico (Mantenimiento / Planta)') DEFAULT NULL,
  `nivel` enum('Gerencia','Jefatura / Superintendencia','Profesional') DEFAULT NULL,
  `sede_id` int(10) unsigned DEFAULT NULL,
  `fuente_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cargo_sede` (`sede_id`),
  KEY `idx_cargo_fuente` (`fuente_id`),
  CONSTRAINT `fk_cargo_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `fk_cargo_sede` FOREIGN KEY (`sede_id`) REFERENCES `sede` (`id`),
  CONSTRAINT `chk_cargo_familia_nivel` CHECK ((`familia` is null or `familia` in ('Compras de bienes','Contratos','Usuario técnico (Mantenimiento / Planta)')) and (`nivel` is null or `nivel` in ('Gerencia','Jefatura / Superintendencia','Profesional')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cargo`
--

LOCK TABLES `cargo` WRITE;
/*!40000 ALTER TABLE `cargo` DISABLE KEYS */;
/*!40000 ALTER TABLE `cargo` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_cargo_fuente_before_insert
BEFORE INSERT ON cargo
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El cargo requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_cargo_fuente_before_update
BEFORE UPDATE ON cargo
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El cargo requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `celda_matriz`
--

DROP TABLE IF EXISTS `celda_matriz`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `celda_matriz` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `expediente_id` int(10) unsigned NOT NULL,
  `dimension` varchar(100) NOT NULL,
  `celda` varchar(255) NOT NULL,
  `afirmacion_id` int(10) unsigned DEFAULT NULL,
  `estado_cobertura` enum('pendiente','evidencia_registrada','vacio_declarado') NOT NULL DEFAULT 'pendiente',
  `es_critica` tinyint(1) NOT NULL DEFAULT 0,
  `busqueda_planificada_completada` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_celda_matriz_expediente` (`expediente_id`,`dimension`,`celda`),
  KEY `idx_celda_matriz_afirmacion` (`afirmacion_id`),
  KEY `idx_celda_matriz_auditoria` (`expediente_id`,`estado_cobertura`,`es_critica`,`busqueda_planificada_completada`),
  CONSTRAINT `fk_celda_matriz_afirmacion` FOREIGN KEY (`afirmacion_id`) REFERENCES `afirmacion` (`id`),
  CONSTRAINT `fk_celda_matriz_expediente` FOREIGN KEY (`expediente_id`) REFERENCES `expediente` (`id`),
  CONSTRAINT `chk_celda_matriz_booleanos` CHECK (`es_critica` in (0,1) and `busqueda_planificada_completada` in (0,1)),
  CONSTRAINT `chk_celda_matriz_dimension` CHECK (`dimension` in ('Gerencia','Jefatura / Superintendencia','Profesional')),
  CONSTRAINT `chk_celda_matriz_familia` CHECK (`celda` in ('Compras de bienes','Contratos','Usuario técnico (Mantenimiento / Planta)')),
  CONSTRAINT `chk_celda_matriz_cobertura` CHECK (`estado_cobertura` in ('pendiente','evidencia_registrada','vacio_declarado') and (`estado_cobertura` = 'pendiente' and `afirmacion_id` is null and `busqueda_planificada_completada` = 0 or `estado_cobertura` = 'evidencia_registrada' and `afirmacion_id` is not null or `estado_cobertura` = 'vacio_declarado' and `afirmacion_id` is null and `busqueda_planificada_completada` = 1))
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `celda_matriz`
--

LOCK TABLES `celda_matriz` WRITE;
/*!40000 ALTER TABLE `celda_matriz` DISABLE KEYS */;
INSERT INTO `celda_matriz` VALUES (1,1,'Gerencia','Compras de bienes',NULL,'pendiente',0,0),(2,1,'Gerencia','Contratos',NULL,'pendiente',0,0),(3,1,'Gerencia','Usuario técnico (Mantenimiento / Planta)',NULL,'pendiente',0,0),(4,1,'Jefatura / Superintendencia','Compras de bienes',NULL,'pendiente',0,0),(5,1,'Jefatura / Superintendencia','Contratos',NULL,'pendiente',0,0),(6,1,'Jefatura / Superintendencia','Usuario técnico (Mantenimiento / Planta)',NULL,'pendiente',0,0),(7,1,'Profesional','Compras de bienes',NULL,'pendiente',0,0),(8,1,'Profesional','Contratos',NULL,'pendiente',0,0),(9,1,'Profesional','Usuario técnico (Mantenimiento / Planta)',NULL,'pendiente',0,0),(10,2,'Gerencia','Compras de bienes',NULL,'pendiente',0,0),(11,2,'Gerencia','Contratos',NULL,'pendiente',0,0),(12,2,'Gerencia','Usuario técnico (Mantenimiento / Planta)',NULL,'pendiente',0,0),(13,2,'Jefatura / Superintendencia','Compras de bienes',NULL,'pendiente',0,0),(14,2,'Jefatura / Superintendencia','Contratos',NULL,'pendiente',0,0),(15,2,'Jefatura / Superintendencia','Usuario técnico (Mantenimiento / Planta)',NULL,'pendiente',0,0),(16,2,'Profesional','Compras de bienes',NULL,'pendiente',0,0),(17,2,'Profesional','Contratos',NULL,'pendiente',0,0),(18,2,'Profesional','Usuario técnico (Mantenimiento / Planta)',NULL,'pendiente',0,0);
/*!40000 ALTER TABLE `celda_matriz` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_celda_matriz_before_insert
BEFORE INSERT ON celda_matriz
FOR EACH ROW
BEGIN
  IF NOT (
    NEW.estado_cobertura = 'pendiente'
    AND NEW.afirmacion_id IS NULL
    AND NEW.busqueda_planificada_completada = FALSE
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Las celdas nuevas deben iniciar pendientes de investigar';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_celda_matriz_before_update
BEFORE UPDATE ON celda_matriz
FOR EACH ROW
BEGIN
  IF NOT (
    NEW.id <=> OLD.id
    AND NEW.expediente_id <=> OLD.expediente_id
    AND NEW.dimension <=> OLD.dimension
    AND NEW.celda <=> OLD.celda
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La identidad de una celda de matriz no se puede modificar';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_celda_matriz_before_delete
BEFORE DELETE ON celda_matriz
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No se permite eliminar celdas de la matriz del expediente';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `expediente`
--

DROP TABLE IF EXISTS `expediente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expediente` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `cliente_organizacion_id` int(10) unsigned NOT NULL,
  `pais` varchar(100) NOT NULL,
  `oferta` varchar(500) NOT NULL,
  `objetivo` text NOT NULL,
  `ruta` enum('R00','R01') NOT NULL,
  `estado` enum('activo','pausado','cerrado') NOT NULL DEFAULT 'activo',
  `version_actual` int(10) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `idx_expediente_cliente` (`cliente_organizacion_id`),
  CONSTRAINT `fk_expediente_cliente` FOREIGN KEY (`cliente_organizacion_id`) REFERENCES `organizacion` (`id`),
  CONSTRAINT `chk_expediente_version` CHECK (`version_actual` >= 1),
  CONSTRAINT `chk_expediente_estados` CHECK (`ruta` in ('R00','R01') and `estado` in ('activo','pausado','cerrado')),
  CONSTRAINT `chk_expediente_datos_ficha` CHECK (char_length(trim(`pais`)) > 0 and char_length(trim(`oferta`)) > 0 and char_length(trim(`objetivo`)) > 0)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expediente`
--

LOCK TABLES `expediente` WRITE;
/*!40000 ALTER TABLE `expediente` DISABLE KEYS */;
INSERT INTO `expediente` VALUES (1,1,'Perú','Oferta hipotética del proveedor: equipamiento FRP/PRFV (rejillas, plataformas y tuberías) y mantenimiento','Escenario de demostración para evaluar si la oferta del proveedor amerita investigación documental. No afirma que Minera Las Bambas tenga una necesidad, contratación, proceso abierto o solicitud de cotización.','R00','activo',1),(2,1,'Mexico','2','negocios','R00','pausado',1);
/*!40000 ALTER TABLE `expediente` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_before_insert
BEFORE INSERT ON expediente
FOR EACH ROW
BEGIN
  SET NEW.version_actual = 1;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_after_insert
AFTER INSERT ON expediente
FOR EACH ROW
BEGIN
  INSERT INTO expediente_version (
    expediente_id,
    numero_version,
    cliente_organizacion_id,
    pais,
    oferta,
    objetivo,
    ruta,
    estado_expediente,
    estado_version
  )
  VALUES (
    NEW.id,
    NEW.version_actual,
    NEW.cliente_organizacion_id,
    NEW.pais,
    NEW.oferta,
    NEW.objetivo,
    NEW.ruta,
    NEW.estado,
    'vigente'
  );

  INSERT INTO celda_matriz (
    expediente_id,
    dimension,
    celda,
    estado_cobertura,
    busqueda_planificada_completada
  )
  VALUES
    (NEW.id, 'Gerencia', 'Compras de bienes', 'pendiente', FALSE),
    (NEW.id, 'Gerencia', 'Contratos', 'pendiente', FALSE),
    (NEW.id, 'Gerencia', 'Usuario técnico (Mantenimiento / Planta)', 'pendiente', FALSE),
    (NEW.id, 'Jefatura / Superintendencia', 'Compras de bienes', 'pendiente', FALSE),
    (NEW.id, 'Jefatura / Superintendencia', 'Contratos', 'pendiente', FALSE),
    (NEW.id, 'Jefatura / Superintendencia', 'Usuario técnico (Mantenimiento / Planta)', 'pendiente', FALSE),
    (NEW.id, 'Profesional', 'Compras de bienes', 'pendiente', FALSE),
    (NEW.id, 'Profesional', 'Contratos', 'pendiente', FALSE),
    (NEW.id, 'Profesional', 'Usuario técnico (Mantenimiento / Planta)', 'pendiente', FALSE);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_before_update
BEFORE UPDATE ON expediente
FOR EACH ROW
BEGIN
  IF NOT (NEW.id <=> OLD.id) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El identificador de un expediente no se puede modificar';
  END IF;

  IF NOT (
    NEW.cliente_organizacion_id <=> OLD.cliente_organizacion_id
    AND NEW.pais <=> OLD.pais
    AND NEW.oferta <=> OLD.oferta
    AND NEW.objetivo <=> OLD.objetivo
    AND NEW.ruta <=> OLD.ruta
    AND NEW.estado <=> OLD.estado
  ) THEN
    SET NEW.version_actual = OLD.version_actual + 1;
  ELSE
    SET NEW.version_actual = OLD.version_actual;
  END IF;

  IF NEW.version_actual > OLD.version_actual AND NOT EXISTS (
    SELECT 1 FROM expediente_version
    WHERE expediente_id = OLD.id
      AND numero_version = OLD.version_actual
      AND estado_version = 'vigente'
      AND cliente_organizacion_id = OLD.cliente_organizacion_id
      AND pais <=> OLD.pais
      AND oferta <=> OLD.oferta
      AND objetivo <=> OLD.objetivo
      AND ruta <=> OLD.ruta
      AND estado_expediente <=> OLD.estado
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La version vigente del expediente no coincide con la ficha actual';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_after_update
AFTER UPDATE ON expediente
FOR EACH ROW
BEGIN
  IF NEW.version_actual > OLD.version_actual THEN
    UPDATE expediente_version
    SET estado_version = 'historico'
    WHERE expediente_id = OLD.id
      AND numero_version = OLD.version_actual
      AND estado_version = 'vigente';

    INSERT INTO expediente_version (
      expediente_id,
      numero_version,
      cliente_organizacion_id,
      pais,
      oferta,
      objetivo,
      ruta,
      estado_expediente,
      estado_version
    )
    VALUES (
      NEW.id,
      NEW.version_actual,
      NEW.cliente_organizacion_id,
      NEW.pais,
      NEW.oferta,
      NEW.objetivo,
      NEW.ruta,
      NEW.estado,
      'vigente'
    );
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `expediente_decision`
--

DROP TABLE IF EXISTS `expediente_decision`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expediente_decision` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `expediente_id` int(10) unsigned NOT NULL,
  `decision` text NOT NULL,
  `autor` varchar(255) NOT NULL,
  `fecha` date NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_expediente_decision_fecha` (`expediente_id`,`fecha`),
  CONSTRAINT `fk_expediente_decision_expediente` FOREIGN KEY (`expediente_id`) REFERENCES `expediente` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expediente_decision`
--

LOCK TABLES `expediente_decision` WRITE;
/*!40000 ALTER TABLE `expediente_decision` DISABLE KEYS */;
/*!40000 ALTER TABLE `expediente_decision` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_decision_before_update
BEFORE UPDATE ON expediente_decision
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Las decisiones del expediente son de solo adicion';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_decision_before_delete
BEFORE DELETE ON expediente_decision
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No se permite eliminar decisiones del expediente';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `expediente_version`
--

DROP TABLE IF EXISTS `expediente_version`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expediente_version` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `expediente_id` int(10) unsigned NOT NULL,
  `numero_version` int(10) unsigned NOT NULL,
  `cliente_organizacion_id` int(10) unsigned NOT NULL,
  `pais` varchar(100) NOT NULL,
  `oferta` varchar(500) NOT NULL,
  `objetivo` text NOT NULL,
  `ruta` enum('R00','R01') NOT NULL,
  `estado_expediente` enum('activo','pausado','cerrado') NOT NULL,
  `estado_version` enum('vigente','historico') NOT NULL,
  `creada_en` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_expediente_version_numero` (`expediente_id`,`numero_version`),
  KEY `idx_expediente_version_estado` (`expediente_id`,`estado_version`),
  KEY `fk_expediente_version_cliente` (`cliente_organizacion_id`),
  CONSTRAINT `fk_expediente_version_cliente` FOREIGN KEY (`cliente_organizacion_id`) REFERENCES `organizacion` (`id`),
  CONSTRAINT `fk_expediente_version_expediente` FOREIGN KEY (`expediente_id`) REFERENCES `expediente` (`id`),
  CONSTRAINT `chk_expediente_version_numero` CHECK (`numero_version` >= 1),
  CONSTRAINT `chk_expediente_version_estados` CHECK (`ruta` in ('R00','R01') and `estado_expediente` in ('activo','pausado','cerrado') and `estado_version` in ('vigente','historico'))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expediente_version`
--

LOCK TABLES `expediente_version` WRITE;
/*!40000 ALTER TABLE `expediente_version` DISABLE KEYS */;
INSERT INTO `expediente_version` VALUES (1,1,1,1,'Perú','Oferta hipotética del proveedor: equipamiento FRP/PRFV (rejillas, plataformas y tuberías) y mantenimiento','Escenario de demostración para evaluar si la oferta del proveedor amerita investigación documental. No afirma que Minera Las Bambas tenga una necesidad, contratación, proceso abierto o solicitud de cotización.','R00','activo','vigente','2026-12-06 14:46:29'),(2,2,1,1,'Mexico','2','negocios','R00','pausado','vigente','2026-12-06 14:50:35');
/*!40000 ALTER TABLE `expediente_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_version_before_insert
BEFORE INSERT ON expediente_version
FOR EACH ROW
BEGIN
  DECLARE parent_version INT UNSIGNED;
  DECLARE parent_client INT UNSIGNED;
  DECLARE parent_country VARCHAR(100);
  DECLARE parent_offer VARCHAR(500);
  DECLARE parent_objective TEXT;
  DECLARE parent_route VARCHAR(3);
  DECLARE parent_status VARCHAR(20);

  SELECT
    version_actual,
    cliente_organizacion_id,
    pais,
    oferta,
    objetivo,
    ruta,
    estado
  INTO
    parent_version,
    parent_client,
    parent_country,
    parent_offer,
    parent_objective,
    parent_route,
    parent_status
  FROM expediente
  WHERE id = NEW.expediente_id;

  IF NOT (
    NEW.numero_version = parent_version
    AND NEW.cliente_organizacion_id = parent_client
    AND NEW.pais <=> parent_country
    AND NEW.oferta <=> parent_offer
    AND NEW.objetivo <=> parent_objective
    AND NEW.ruta = parent_route
    AND NEW.estado_expediente = parent_status
    AND NEW.estado_version = 'vigente'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La version debe coincidir con la ficha actual del expediente';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_version_before_update
BEFORE UPDATE ON expediente_version
FOR EACH ROW
BEGIN
  DECLARE parent_version INT UNSIGNED;

  SELECT version_actual
  INTO parent_version
  FROM expediente
  WHERE id = OLD.expediente_id;

  IF NOT (
    NEW.id <=> OLD.id
    AND NEW.expediente_id <=> OLD.expediente_id
    AND NEW.numero_version <=> OLD.numero_version
    AND NEW.cliente_organizacion_id <=> OLD.cliente_organizacion_id
    AND NEW.pais <=> OLD.pais
    AND NEW.oferta <=> OLD.oferta
    AND NEW.objetivo <=> OLD.objetivo
    AND NEW.ruta <=> OLD.ruta
    AND NEW.estado_expediente <=> OLD.estado_expediente
    AND NEW.creada_en <=> OLD.creada_en
    AND NEW.estado_version = 'historico'
    AND OLD.estado_version = 'vigente'
    AND OLD.numero_version < parent_version
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La version de expediente es inmutable y solo se archiva tras una correccion';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_expediente_version_before_delete
BEFORE DELETE ON expediente_version
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'No se permite eliminar versiones de expedientes';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `fuente`
--

DROP TABLE IF EXISTS `fuente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fuente` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `tipo_fuente` enum('oficial','demo') NOT NULL,
  `codigo_demo` varchar(64) DEFAULT NULL,
  `enlace` varchar(2048) DEFAULT NULL,
  `fecha_consulta` date NOT NULL,
  `fecha_dato` date NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_fuente_codigo_demo` (`codigo_demo`),
  KEY `idx_fuente_fecha_dato` (`fecha_dato`),
  KEY `idx_fuente_fecha_consulta` (`fecha_consulta`),
  CONSTRAINT `chk_fuente_url` CHECK (`enlace` is null or `enlace` regexp '^https?://[^[:space:]]+$'),
  CONSTRAINT `chk_fuente_tipo` CHECK (`tipo_fuente` = 'oficial' and `enlace` is not null and `codigo_demo` is null or `tipo_fuente` = 'demo' and `enlace` is null and `codigo_demo` is not null and cast(left(`codigo_demo`,5) as char charset binary) = cast('DEMO-' as char charset binary) and char_length(trim(`codigo_demo`)) > 5 and cast(`codigo_demo` as char charset binary) = cast(trim(`codigo_demo`) as char charset binary)),
  CONSTRAINT `chk_fuente_fechas` CHECK (`fecha_dato` <> '0000-00-00' and `fecha_consulta` <> '0000-00-00')
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fuente`
--

LOCK TABLES `fuente` WRITE;
/*!40000 ALTER TABLE `fuente` DISABLE KEYS */;
INSERT INTO `fuente` VALUES (1,'oficial',NULL,'https://www.mmg.com/operations/las-bambas/','2026-12-06','2026-12-06'),(2,'oficial',NULL,'https://www.mmg.com/investors/reports-and-presentations/las-bambas-sustainability-report-2024/','2026-12-06','2025-10-24'),(3,'oficial',NULL,'https://www.mmg.com/investors/reports-and-presentations/las-bambas-outlook-investors-trip-on-may-2025/','2026-12-06','2025-05-13'),(4,'demo','DEMO-D3-CAPACITACION-001',NULL,'2026-12-06','2026-12-06'),(5,'demo','DEMO-D3-PERSONAS-001',NULL,'2026-12-06','2026-12-06'),(6,'demo','DEMO-D3-ESCENARIO-001',NULL,'2026-12-06','2026-12-06');
/*!40000 ALTER TABLE `fuente` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_fuente_before_update
BEFORE UPDATE ON fuente
FOR EACH ROW
BEGIN
  IF NOT (
    NEW.id <=> OLD.id
    AND NEW.tipo_fuente <=> OLD.tipo_fuente
    AND NEW.codigo_demo <=> OLD.codigo_demo
    AND NEW.enlace <=> OLD.enlace
    AND NEW.fecha_consulta <=> OLD.fecha_consulta
    AND NEW.fecha_dato <=> OLD.fecha_dato
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Las fuentes son inmutables; registre una fuente nueva para corregirlas';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `organizacion`
--

DROP TABLE IF EXISTS `organizacion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `organizacion` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `razon_social` varchar(255) NOT NULL,
  `nombre_comercial` varchar(255) DEFAULT NULL,
  `alias_espanol` varchar(255) DEFAULT NULL,
  `alias_ingles` varchar(255) DEFAULT NULL,
  `dominio_oficial` varchar(253) DEFAULT NULL,
  `fuente_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_organizacion_fuente` (`fuente_id`),
  CONSTRAINT `fk_organizacion_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `chk_organizacion_nombres` CHECK (char_length(trim(`razon_social`)) > 0 and (`nombre_comercial` is null or char_length(trim(`nombre_comercial`)) > 0) and (`alias_espanol` is null or char_length(trim(`alias_espanol`)) > 0) and (`alias_ingles` is null or char_length(trim(`alias_ingles`)) > 0) and (`dominio_oficial` is null or char_length(trim(`dominio_oficial`)) > 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizacion`
--

LOCK TABLES `organizacion` WRITE;
/*!40000 ALTER TABLE `organizacion` DISABLE KEYS */;
INSERT INTO `organizacion` VALUES (1,'Minera Las Bambas','Las Bambas','Minera Las Bambas','Las Bambas','lasbambas.com',1);
/*!40000 ALTER TABLE `organizacion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_organizacion_fuente_before_insert
BEFORE INSERT ON organizacion
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La organizacion requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_organizacion_fuente_before_update
BEFORE UPDATE ON organizacion
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La organizacion requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `persona`
--

DROP TABLE IF EXISTS `persona`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `persona` (
  `id` varchar(64) NOT NULL,
  `es_simulada` tinyint(1) NOT NULL,
  `nombre_ficticio` varchar(255) DEFAULT NULL,
  `nombre_publicado` varchar(255) DEFAULT NULL,
  `fuente_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_persona_fuente` (`fuente_id`),
  CONSTRAINT `fk_persona_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `chk_persona_es_simulada` CHECK (`es_simulada` in (0,1)),
  CONSTRAINT `chk_demo` CHECK (`es_simulada` = 0 or cast(left(`id`,5) as char charset binary) = cast('DEMO-' as char charset binary) and `nombre_ficticio` is not null and char_length(trim(`nombre_ficticio`)) > 0 and `nombre_publicado` is null),
  CONSTRAINT `chk_publica` CHECK (`es_simulada` = 1 or cast(left(`id`,4) as char charset binary) = cast('PUB-' as char charset binary) and `nombre_publicado` is not null and char_length(trim(`nombre_publicado`)) > 0 and `nombre_ficticio` is null and `fuente_id` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `persona`
--

LOCK TABLES `persona` WRITE;
/*!40000 ALTER TABLE `persona` DISABLE KEYS */;
INSERT INTO `persona` VALUES ('DEMO-PERSONA-001',1,'Persona ficticia DEMO-PERSONA-001',NULL,NULL),('DEMO-PERSONA-002',1,'Persona ficticia DEMO-PERSONA-002',NULL,NULL),('DEMO-PERSONA-003',1,'Persona ficticia DEMO-PERSONA-003',NULL,NULL),('DEMO-PERSONA-004',1,'Persona ficticia DEMO-PERSONA-004',NULL,NULL),('DEMO-PERSONA-005',1,'Persona ficticia DEMO-PERSONA-005',NULL,NULL),('DEMO-PERSONA-006',1,'Persona ficticia DEMO-PERSONA-006',NULL,NULL),('DEMO-PERSONA-007',1,'Persona ficticia DEMO-PERSONA-007',NULL,NULL),('DEMO-PERSONA-008',1,'Persona ficticia DEMO-PERSONA-008',NULL,NULL);
/*!40000 ALTER TABLE `persona` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_persona_fuente_before_insert
BEFORE INSERT ON persona
FOR EACH ROW
BEGIN
  IF NEW.es_simulada = FALSE AND NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Una persona publica requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_persona_fuente_before_update
BEFORE UPDATE ON persona
FOR EACH ROW
BEGIN
  IF NEW.es_simulada = FALSE AND NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Una persona publica requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `plan_accion`
--

DROP TABLE IF EXISTS `plan_accion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `plan_accion` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `expediente_id` int(10) unsigned NOT NULL,
  `ruta` enum('R00','R01') NOT NULL,
  `generada_en` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_plan_accion_expediente_fecha` (`expediente_id`,`generada_en`),
  CONSTRAINT `fk_plan_accion_expediente` FOREIGN KEY (`expediente_id`) REFERENCES `expediente` (`id`),
  CONSTRAINT `chk_plan_accion_ruta` CHECK (`ruta` in ('R00','R01'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_accion`
--

LOCK TABLES `plan_accion` WRITE;
/*!40000 ALTER TABLE `plan_accion` DISABLE KEYS */;
/*!40000 ALTER TABLE `plan_accion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `plan_accion_bloqueo`
--

DROP TABLE IF EXISTS `plan_accion_bloqueo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `plan_accion_bloqueo` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `plan_accion_id` int(10) unsigned NOT NULL,
  `tipo_intento` varchar(100) NOT NULL,
  `intento_en` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_plan_accion_bloqueo_fecha` (`plan_accion_id`,`intento_en`),
  CONSTRAINT `fk_plan_accion_bloqueo_plan` FOREIGN KEY (`plan_accion_id`) REFERENCES `plan_accion` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_accion_bloqueo`
--

LOCK TABLES `plan_accion_bloqueo` WRITE;
/*!40000 ALTER TABLE `plan_accion_bloqueo` DISABLE KEYS */;
/*!40000 ALTER TABLE `plan_accion_bloqueo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `resultado_parcial`
--

DROP TABLE IF EXISTS `resultado_parcial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `resultado_parcial` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `expediente_id` int(10) unsigned NOT NULL,
  `causa` varchar(500) NOT NULL,
  `declarada_en` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_resultado_parcial_expediente_fecha` (`expediente_id`,`declarada_en`),
  CONSTRAINT `fk_resultado_parcial_expediente` FOREIGN KEY (`expediente_id`) REFERENCES `expediente` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `resultado_parcial`
--

LOCK TABLES `resultado_parcial` WRITE;
/*!40000 ALTER TABLE `resultado_parcial` DISABLE KEYS */;
/*!40000 ALTER TABLE `resultado_parcial` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sede`
--

DROP TABLE IF EXISTS `sede`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sede` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organizacion_id` int(10) unsigned NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `fuente_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sede_organizacion` (`organizacion_id`),
  KEY `idx_sede_fuente` (`fuente_id`),
  CONSTRAINT `fk_sede_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `fk_sede_organizacion` FOREIGN KEY (`organizacion_id`) REFERENCES `organizacion` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sede`
--

LOCK TABLES `sede` WRITE;
/*!40000 ALTER TABLE `sede` DISABLE KEYS */;
/*!40000 ALTER TABLE `sede` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_sede_fuente_before_insert
BEFORE INSERT ON sede
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La sede requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_sede_fuente_before_update
BEFORE UPDATE ON sede
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'La sede requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `vinculo`
--

DROP TABLE IF EXISTS `vinculo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vinculo` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `organizacion_id` int(10) unsigned NOT NULL,
  `persona_id` varchar(64) NOT NULL,
  `cargo_id` int(10) unsigned DEFAULT NULL,
  `rol` varchar(255) DEFAULT NULL,
  `fecha_inicio` date DEFAULT NULL,
  `fecha_fin` date DEFAULT NULL,
  `fuente_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vinculo_organizacion` (`organizacion_id`),
  KEY `idx_vinculo_persona` (`persona_id`),
  KEY `idx_vinculo_cargo` (`cargo_id`),
  KEY `idx_vinculo_fuente` (`fuente_id`),
  CONSTRAINT `fk_vinculo_cargo` FOREIGN KEY (`cargo_id`) REFERENCES `cargo` (`id`),
  CONSTRAINT `fk_vinculo_fuente` FOREIGN KEY (`fuente_id`) REFERENCES `fuente` (`id`),
  CONSTRAINT `fk_vinculo_organizacion` FOREIGN KEY (`organizacion_id`) REFERENCES `organizacion` (`id`),
  CONSTRAINT `fk_vinculo_persona` FOREIGN KEY (`persona_id`) REFERENCES `persona` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vinculo`
--

LOCK TABLES `vinculo` WRITE;
/*!40000 ALTER TABLE `vinculo` DISABLE KEYS */;
/*!40000 ALTER TABLE `vinculo` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_vinculo_fuente_before_insert
BEFORE INSERT ON vinculo
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El vinculo requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_preverix_vinculo_fuente_before_update
BEFORE UPDATE ON vinculo
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM fuente
    WHERE id = NEW.fuente_id AND tipo_fuente = 'oficial'
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'El vinculo requiere una fuente oficial';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary table structure for view `vista_afirmacion_vigencia`
--

DROP TABLE IF EXISTS `vista_afirmacion_vigencia`;
/*!50001 DROP VIEW IF EXISTS `vista_afirmacion_vigencia`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `vista_afirmacion_vigencia` AS SELECT
 1 AS `id`,
  1 AS `fuente_id`,
  1 AS `sujeto`,
  1 AS `atributo`,
  1 AS `valor`,
  1 AS `texto_literal`,
  1 AS `estado_evidencia`,
  1 AS `vigencia`,
  1 AS `version_actual`,
  1 AS `tipo_fuente`,
  1 AS `codigo_demo`,
  1 AS `enlace`,
  1 AS `fecha_dato`,
  1 AS `fecha_consulta`,
  1 AS `etiqueta_vigencia` */;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'preverix'
--

--
-- Current Database: `preverix`
--

USE `preverix`;

--
-- Final view structure for view `vista_afirmacion_vigencia`
--

/*!50001 DROP VIEW IF EXISTS `vista_afirmacion_vigencia`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vista_afirmacion_vigencia` AS select `a`.`id` AS `id`,`a`.`fuente_id` AS `fuente_id`,`a`.`sujeto` AS `sujeto`,`a`.`atributo` AS `atributo`,`a`.`valor` AS `valor`,`a`.`texto_literal` AS `texto_literal`,`a`.`estado_evidencia` AS `estado_evidencia`,`a`.`vigencia` AS `vigencia`,`a`.`version_actual` AS `version_actual`,`f`.`tipo_fuente` AS `tipo_fuente`,`f`.`codigo_demo` AS `codigo_demo`,`f`.`enlace` AS `enlace`,`f`.`fecha_dato` AS `fecha_dato`,`f`.`fecha_consulta` AS `fecha_consulta`,case when curdate() > `f`.`fecha_dato` + interval 24 month then 'Vigencia pendiente' else NULL end AS `etiqueta_vigencia` from (`afirmacion` `a` join `fuente` `f` on(`f`.`id` = `a`.`fuente_id`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06 19:05:31
