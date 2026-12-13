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
-- Table structure for table `bitacora_alertas`
--

DROP TABLE IF EXISTS `bitacora_alertas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bitacora_alertas` (
  `id_alerta` int NOT NULL AUTO_INCREMENT,
  `id_estudiante` int NOT NULL,
  `id_evaluacion` int NOT NULL,
  `nivel_riesgo` enum('Riesgo Moderado','Riesgo Alto') COLLATE utf8mb4_unicode_ci NOT NULL,
  `accion_sugerida` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_alerta` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_alerta`),
  KEY `fk_alerta_estudiante` (`id_estudiante`),
  KEY `fk_alerta_eval` (`id_evaluacion`),
  CONSTRAINT `fk_alerta_estudiante` FOREIGN KEY (`id_estudiante`) REFERENCES `estudiantes` (`id_estudiante`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_alerta_eval` FOREIGN KEY (`id_evaluacion`) REFERENCES `evaluaciones` (`id_evaluacion`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bitacora_alertas`
--

LOCK TABLES `bitacora_alertas` WRITE;
/*!40000 ALTER TABLE `bitacora_alertas` DISABLE KEYS */;
INSERT INTO `bitacora_alertas` VALUES (4,2,7,'Riesgo Alto','Canalizar a tutoría intensiva de lectoescritura y citar padre/tutor.','2026-12-07 21:59:41'),(5,2,8,'Riesgo Moderado','Asignar cuadernillo de refuerzo de comprensión lectora y ortografía.','2026-12-07 22:06:01'),(7,1,11,'Riesgo Alto','Canalizar a tutoría intensiva de lectoescritura y citar padre/tutor.','2026-12-08 20:46:47'),(9,2,14,'Riesgo Alto','Canalizar a tutoría intensiva de lectoescritura y citar padre/tutor.','2026-12-11 17:07:33');
/*!40000 ALTER TABLE `bitacora_alertas` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-12  0:00:15
