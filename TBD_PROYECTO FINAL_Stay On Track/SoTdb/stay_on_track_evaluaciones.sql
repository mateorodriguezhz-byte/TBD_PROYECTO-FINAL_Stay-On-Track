-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: stay_on_track
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `evaluaciones`
--

DROP TABLE IF EXISTS `evaluaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `evaluaciones` (
  `id_evaluacion` int NOT NULL AUTO_INCREMENT,
  `id_estudiante` int NOT NULL,
  `modalidad` enum('calificaciones','test','ambos') COLLATE utf8mb4_unicode_ci NOT NULL,
  `calif_lectura` decimal(4,2) DEFAULT NULL,
  `calif_escritura` decimal(4,2) DEFAULT NULL,
  `puntaje_test` decimal(4,2) DEFAULT NULL,
  `promedio` decimal(4,2) NOT NULL,
  `nivel_riesgo` enum('Sin Riesgo','Riesgo Moderado','Riesgo Alto') COLLATE utf8mb4_unicode_ci NOT NULL,
  `observaciones` text COLLATE utf8mb4_unicode_ci,
  `fecha_evaluacion` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_evaluacion`),
  KEY `fk_eval_estudiante` (`id_estudiante`),
  CONSTRAINT `fk_eval_estudiante` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiantes` (`id_estudiante`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `evaluaciones`
--

LOCK TABLES `evaluaciones` WRITE;
/*!40000 ALTER TABLE `evaluaciones` DISABLE KEYS */;
INSERT INTO `evaluaciones` VALUES (1,1,'ambos',9.00,8.80,9.20,9.05,'Sin Riesgo','Buena fluidez lectora y trazo claro.','2026-12-07 20:59:02'),(2,2,'test',NULL,NULL,5.80,5.80,'Riesgo Alto','Confunde sílabas trabadas y omite letras al dictado.','2026-12-07 20:59:02'),(3,3,'ambos',8.00,8.00,7.50,7.75,'Riesgo Moderado','No lee bien','2026-12-07 21:45:42'),(4,3,'ambos',8.00,8.00,1.40,4.70,'Riesgo Alto','','2026-12-07 21:56:20'),(5,3,'ambos',8.00,8.00,10.00,9.00,'Sin Riesgo','','2026-12-07 21:56:32'),(6,3,'ambos',10.00,10.00,10.00,10.00,'Sin Riesgo','','2026-12-07 21:56:50'),(7,2,'calificaciones',5.00,2.00,NULL,3.50,'Riesgo Alto','no sabe ni madres','2026-12-07 21:59:41'),(8,2,'ambos',8.00,8.00,7.50,7.75,'Riesgo Moderado','','2026-12-07 22:06:01'),(11,1,'calificaciones',5.50,6.00,NULL,5.75,'Riesgo Alto','Requiere apoyo en lectura','2026-12-08 20:46:47'),(13,1,'calificaciones',9.00,8.50,NULL,8.75,'Sin Riesgo','Buen avance en comprensión lectora','2026-12-11 17:07:21'),(14,2,'ambos',6.00,5.50,6.00,5.88,'Riesgo Alto','Dificultad en dictado y fluidez','2026-12-11 17:07:33');
/*!40000 ALTER TABLE `evaluaciones` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_despues_evaluacion` AFTER INSERT ON `evaluaciones` FOR EACH ROW BEGIN
    UPDATE estudiantes 
    SET estatus_lectoescritura = NEW.nivel_riesgo
    WHERE id_estudiante = NEW.id_estudiante;

    IF NEW.nivel_riesgo IN ('Riesgo Moderado', 'Riesgo Alto') THEN
        INSERT INTO bitacora_alertas (id_estudiante, id_evaluacion, nivel_riesgo, accion_sugerida)
        VALUES (
            NEW.id_estudiante,
            NEW.id_evaluacion,
            NEW.nivel_riesgo,
            CASE 
                WHEN NEW.nivel_riesgo = 'Riesgo Alto' THEN 'Canalizar a tutoría intensiva de lectoescritura y citar padre/tutor.'
                ELSE 'Asignar cuadernillo de refuerzo de comprensión lectora y ortografía.'
            END
        );
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-12  0:00:15
