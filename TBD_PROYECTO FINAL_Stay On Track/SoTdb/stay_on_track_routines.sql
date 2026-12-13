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
-- Temporary view structure for view `vw_reporte_estudiantes`
--

DROP TABLE IF EXISTS `vw_reporte_estudiantes`;
/*!50001 DROP VIEW IF EXISTS `vw_reporte_estudiantes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_reporte_estudiantes` AS SELECT 
 1 AS `id_estudiante`,
 1 AS `matricula`,
 1 AS `estudiante`,
 1 AS `edad`,
 1 AS `id_grupo`,
 1 AS `grupo`,
 1 AS `docente`,
 1 AS `estatus_lectoescritura`,
 1 AS `total_evaluaciones`,
 1 AS `promedio_historico`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `vw_reporte_estudiantes`
--

/*!50001 DROP VIEW IF EXISTS `vw_reporte_estudiantes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_reporte_estudiantes` AS select `e`.`id_estudiante` AS `id_estudiante`,`e`.`matricula` AS `matricula`,`e`.`nombre_completo` AS `estudiante`,`e`.`edad` AS `edad`,`e`.`id_grupo` AS `id_grupo`,concat(`g`.`grado`,'° ',`g`.`seccion`) AS `grupo`,`d`.`nombre` AS `docente`,`e`.`estatus_lectoescritura` AS `estatus_lectoescritura`,count(`ev`.`id_evaluacion`) AS `total_evaluaciones`,ifnull(round(avg(`ev`.`promedio`),2),0.00) AS `promedio_historico` from (((`estudiantes` `e` join `grupos` `g` on((`e`.`id_grupo` = `g`.`id_grupo`))) join `docentes` `d` on((`g`.`id_docente` = `d`.`id_docente`))) left join `evaluaciones` `ev` on((`e`.`id_estudiante` = `ev`.`id_estudiante`))) group by `e`.`id_estudiante`,`e`.`matricula`,`e`.`nombre_completo`,`e`.`edad`,`e`.`id_grupo`,`g`.`grado`,`g`.`seccion`,`d`.`nombre`,`e`.`estatus_lectoescritura` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Dumping events for database 'stay_on_track'
--

--
-- Dumping routines for database 'stay_on_track'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_actualizar_estudiante` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_actualizar_estudiante`(
    IN p_id_estudiante INT,
    IN p_matricula VARCHAR(20),
    IN p_nombre_completo VARCHAR(120),
    IN p_edad TINYINT,
    IN p_id_grupo INT
)
BEGIN
    START TRANSACTION;

    UPDATE estudiantes
    SET matricula = COALESCE(NULLIF(TRIM(p_matricula), ''), matricula),
        nombre_completo = TRIM(p_nombre_completo),
        edad = p_edad,
        id_grupo = p_id_grupo
    WHERE id_estudiante = p_id_estudiante;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_crear_estudiante` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_crear_estudiante`(
    IN p_matricula VARCHAR(20),
    IN p_nombre_completo VARCHAR(120),
    IN p_edad TINYINT,
    IN p_id_grupo INT
)
BEGIN
    START TRANSACTION;

    INSERT INTO estudiantes (matricula, nombre_completo, edad, id_grupo)
    VALUES (
        NULLIF(TRIM(p_matricula), ''),
        TRIM(p_nombre_completo),
        p_edad,
        p_id_grupo
    );

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_crear_usuario_sistema` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_crear_usuario_sistema`(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(100),
    IN p_nombre_mostrar VARCHAR(120),
    IN p_rol VARCHAR(20),
    IN p_id_estudiante INT,
    IN p_grado INT,
    IN p_seccion CHAR(1)
)
BEGIN
    DECLARE v_id_usuario INT;
    DECLARE v_id_docente INT;
    DECLARE v_correo VARCHAR(120);

    START TRANSACTION;

    INSERT INTO usuarios (username, password, nombre_mostrar, rol, id_estudiante)
    VALUES (p_username, p_password, p_nombre_mostrar, p_rol, p_id_estudiante);

    SET v_id_usuario = LAST_INSERT_ID();

    IF p_rol = 'docente' THEN
        SET v_correo = CONCAT(LOWER(p_username), '_', FLOOR(10 + RAND() * 89), '@primaria.edu.mx');
        
        INSERT INTO docentes (nombre, correo, id_usuario)
        VALUES (p_nombre_mostrar, v_correo, v_id_usuario);

        SET v_id_docente = LAST_INSERT_ID();

        INSERT INTO grupos (grado, seccion, ciclo_escolar, id_docente)
        VALUES (p_grado, UPPER(p_seccion), '2026-2027', v_id_docente);
    END IF;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_eliminar_estudiante` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_eliminar_estudiante`(
    IN p_id_estudiante INT
)
BEGIN
    START TRANSACTION;

    UPDATE usuarios
    SET id_estudiante = NULL
    WHERE id_estudiante = p_id_estudiante;

    DELETE FROM estudiantes
    WHERE id_estudiante = p_id_estudiante;

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_filtrar_estudiantes_riesgo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_filtrar_estudiantes_riesgo`(
    IN p_estatus VARCHAR(30)
)
BEGIN
    IF p_estatus IS NULL OR p_estatus = '' OR p_estatus = 'TODOS' THEN
        SELECT * FROM vw_reporte_estudiantes ORDER BY promedio_historico ASC;
    ELSE
        SELECT * FROM vw_reporte_estudiantes
        WHERE estatus_lectoescritura = p_estatus
        ORDER BY promedio_historico ASC;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_evaluacion` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_evaluacion`(
    IN p_id_estudiante INT,
    IN p_modalidad VARCHAR(20),
    IN p_calif_lectura DECIMAL(4,2),
    IN p_calif_escritura DECIMAL(4,2),
    IN p_puntaje_test DECIMAL(4,2),
    IN p_observaciones TEXT
)
BEGIN
    DECLARE v_promedio DECIMAL(4,2);
    DECLARE v_riesgo VARCHAR(20);
    DECLARE v_prom_calif DECIMAL(4,2);

    START TRANSACTION;

    IF p_modalidad = 'calificaciones' THEN
        SET v_promedio = (p_calif_lectura + p_calif_escritura) / 2;
        SET p_puntaje_test = NULL;
    ELSEIF p_modalidad = 'test' THEN
        SET v_promedio = p_puntaje_test;
        SET p_calif_lectura = NULL;
        SET p_calif_escritura = NULL;
    ELSE
        SET v_prom_calif = (p_calif_lectura + p_calif_escritura) / 2;
        SET v_promedio = (v_prom_calif * 0.50) + (p_puntaje_test * 0.50);
    END IF;

    IF v_promedio < 6.5 THEN
        SET v_riesgo = 'Riesgo Alto';
    ELSEIF v_promedio < 8.0 THEN
        SET v_riesgo = 'Riesgo Moderado';
    ELSE
        SET v_riesgo = 'Sin Riesgo';
    END IF;

    INSERT INTO evaluaciones (
        id_estudiante, modalidad, calif_lectura, calif_escritura, 
        puntaje_test, promedio, nivel_riesgo, observaciones
    ) VALUES (
        p_id_estudiante, p_modalidad, p_calif_lectura, p_calif_escritura,
        p_puntaje_test, v_promedio, v_riesgo, p_observaciones
    );

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_resumen_escuela` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_resumen_escuela`(
    OUT p_total_alumnos INT,
    OUT p_riesgo_alto INT,
    OUT p_riesgo_moderado INT,
    OUT p_sin_riesgo INT
)
BEGIN
    SELECT COUNT(*) INTO p_total_alumnos FROM estudiantes;
    SELECT COUNT(*) INTO p_riesgo_alto FROM estudiantes WHERE estatus_lectoescritura = 'Riesgo Alto';
    SELECT COUNT(*) INTO p_riesgo_moderado FROM estudiantes WHERE estatus_lectoescritura = 'Riesgo Moderado';
    SELECT COUNT(*) INTO p_sin_riesgo FROM estudiantes WHERE estatus_lectoescritura = 'Sin Riesgo';
END ;;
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
