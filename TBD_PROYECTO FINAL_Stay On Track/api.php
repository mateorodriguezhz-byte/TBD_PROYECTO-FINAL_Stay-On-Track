<?php
header('Content-Type: application/json; charset=utf-8');
require_once 'conexion.php';

$accion = $_GET['accion'] ?? '';

function exigirRol(array $rolesPermitidos): void {
    if (!isset($_SESSION['rol']) || !in_array($_SESSION['rol'], $rolesPermitidos, true)) {
        http_response_code(403);
        echo json_encode(['error' => 'Acceso denegado: tu rol no tiene permisos para esta operación.']);
        exit;
    }
}

try {
    // 1. Iniciar Sesión
    if ($accion === 'login' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $data = json_decode(file_get_contents('php://input'), true);
        $username = trim($data['username'] ?? '');
        $password = $data['password'] ?? '';

        $pdoAuth = obtenerConexionPDO('padre');
        $stmt = $pdoAuth->prepare("SELECT * FROM usuarios WHERE username = ? AND password = ?");
        $stmt->execute([$username, $password]);
        $user = $stmt->fetch();

        if (!$user) {
            http_response_code(401);
            echo json_encode(['error' => 'Usuario o contraseña incorrectos.']);
            exit;
        }

        $_SESSION['id_usuario']     = $user['id_usuario'];
        $_SESSION['username']       = $user['username'];
        $_SESSION['nombre_mostrar'] = $user['nombre_mostrar'];
        $_SESSION['rol']            = $user['rol'];
        $_SESSION['id_estudiante']  = $user['id_estudiante'];

        echo json_encode(['ok' => true, 'usuario' => $_SESSION]);
        exit;
    }

    // 2. Consultar Sesión Actual
    if ($accion === 'sesion') {
        if (!isset($_SESSION['rol'])) {
            echo json_encode(['autenticado' => false]);
        } else {
            $dbUsers = ['padre' => 'stay_padre', 'docente' => 'stay_docente', 'admin' => 'stay_admin'];
            echo json_encode([
                'autenticado' => true,
                'usuario' => $_SESSION,
                'db_user' => $dbUsers[$_SESSION['rol']]
            ]);
        }
        exit;
    }

    // 3. Cerrar Sesión
    if ($accion === 'logout') {
        session_destroy();
        echo json_encode(['ok' => true]);
        exit;
    }

    exigirRol(['padre', 'docente', 'admin']);
    $pdo = obtenerConexionPDO();
    $rol = $_SESSION['rol'];

    // 4. Listar Datos
    if ($accion === 'listar') {
        if ($rol === 'padre') {
            $idHijo = (int)($_SESSION['id_estudiante'] ?? 0);
            $stmtEst = $pdo->prepare("SELECT * FROM vw_reporte_estudiantes WHERE id_estudiante = ?");
            $stmtEst->execute([$idHijo]);
            $estudiantes = $stmtEst->fetchAll();

            $stmtAlertas = $pdo->prepare("
                SELECT a.id_alerta, e.nombre_completo, CONCAT(g.grado, '° ', g.seccion) AS grupo,
                       ev.modalidad, ev.promedio, a.nivel_riesgo, a.accion_sugerida, a.fecha_alerta
                FROM bitacora_alertas a
                INNER JOIN estudiantes e ON a.id_estudiante = e.id_estudiante
                INNER JOIN grupos g ON e.id_grupo = g.id_grupo
                INNER JOIN evaluaciones ev ON a.id_evaluacion = ev.id_evaluacion
                WHERE a.id_estudiante = ?
                ORDER BY a.id_alerta DESC
            ");
            $stmtAlertas->execute([$idHijo]);
            $alertas = $stmtAlertas->fetchAll();

            $stmtEvals = $pdo->prepare("
                SELECT modalidad, calif_lectura, calif_escritura, puntaje_test, promedio, nivel_riesgo, observaciones, fecha_evaluacion
                FROM evaluaciones WHERE id_estudiante = ? ORDER BY id_evaluacion DESC
            ");
            $stmtEvals->execute([$idHijo]);
            $historial = $stmtEvals->fetchAll();

            echo json_encode([
                'estudiantes' => $estudiantes,
                'alertas' => $alertas,
                'historial' => $historial
            ]);
            exit;
        }

        // Vista para Docente y Admin
        $estudiantes = $pdo->query("SELECT * FROM vw_reporte_estudiantes ORDER BY id_estudiante DESC")->fetchAll();
        $alertas = $pdo->query("
            SELECT a.id_alerta, e.nombre_completo, CONCAT(g.grado, '° ', g.seccion) AS grupo,
                   ev.modalidad, ev.promedio, a.nivel_riesgo, a.accion_sugerida, a.fecha_alerta
            FROM bitacora_alertas a
            INNER JOIN estudiantes e ON a.id_estudiante = e.id_estudiante
            INNER JOIN grupos g ON e.id_grupo = g.id_grupo
            INNER JOIN evaluaciones ev ON a.id_evaluacion = ev.id_evaluacion
            ORDER BY a.id_alerta DESC
        ")->fetchAll();

        $grupos = $pdo->query("
            SELECT g.id_grupo, CONCAT(u.nombre_mostrar, ' (', g.grado, '° ', g.seccion, ')') AS descripcion
            FROM grupos g
            INNER JOIN docentes d ON g.id_docente = d.id_docente
            INNER JOIN usuarios u ON d.id_usuario = u.id_usuario
            WHERE u.rol = 'docente'
            ORDER BY u.nombre_mostrar, g.grado, g.seccion
        ")->fetchAll();

        $usuarios = ($rol === 'admin')
            ? $pdo->query("
                SELECT u.id_usuario, u.username, u.nombre_mostrar, u.rol,
                       e.nombre_completo AS hijo,
                       CONCAT(g.grado, '° ', g.seccion) AS grupo_docente
                FROM usuarios u
                LEFT JOIN estudiantes e ON u.id_estudiante = e.id_estudiante
                LEFT JOIN docentes d ON d.id_usuario = u.id_usuario
                LEFT JOIN grupos g ON g.id_docente = d.id_docente
                ORDER BY u.id_usuario
            ")->fetchAll()
            : [];

        echo json_encode([
            'estudiantes' => $estudiantes,
            'alertas' => $alertas,
            'grupos' => $grupos,
            'usuarios' => $usuarios
        ]);
        exit;
    }

    // 5. Subir Evaluación
    if ($accion === 'evaluar' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['docente', 'admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $modalidad = $data['modalidad'];
        $lectura   = ($modalidad === 'test') ? null : (float)$data['calif_lectura'];
        $escritura = ($modalidad === 'test') ? null : (float)$data['calif_escritura'];
        $test      = ($modalidad === 'calificaciones') ? null : (float)$data['puntaje_test'];
        $obs       = trim($data['observaciones'] ?? '');

        $stmt = $pdo->prepare("CALL sp_registrar_evaluacion(?, ?, ?, ?, ?, ?)");
        $stmt->execute([(int)$data['id_estudiante'], $modalidad, $lectura, $escritura, $test, $obs]);

        echo json_encode(['ok' => true, 'mensaje' => 'Evaluación procesada correctamente.']);
        exit;
    }

    // 6. CRUD Completo de Estudiantes y Usuarios
    if ($accion === 'crear_estudiante' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $matricula = trim($data['matricula'] ?? '');
        $matriculaVal = ($matricula === '') ? null : $matricula;

        $stmt = $pdo->prepare("INSERT INTO estudiantes (matricula, nombre_completo, edad, id_grupo) VALUES (?, ?, ?, ?)");
        $stmt->execute([$matriculaVal, trim($data['nombre_completo']), (int)$data['edad'], (int)$data['id_grupo']]);
        echo json_encode(['ok' => true, 'mensaje' => 'Estudiante registrado correctamente.']);
        exit;
    }

    if ($accion === 'editar_estudiante' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $matricula = trim($data['matricula'] ?? '');

        $stmt = $pdo->prepare("UPDATE estudiantes SET matricula = COALESCE(NULLIF(?, ''), matricula), nombre_completo = ?, edad = ?, id_grupo = ? WHERE id_estudiante = ?");
        $stmt->execute([$matricula, trim($data['nombre_completo']), (int)$data['edad'], (int)$data['id_grupo'], (int)$data['id_estudiante']]);
        echo json_encode(['ok' => true, 'mensaje' => 'Datos del estudiante actualizados.']);
        exit;
    }

    if ($accion === 'eliminar_estudiante' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $stmt = $pdo->prepare("DELETE FROM estudiantes WHERE id_estudiante = ?");
        $stmt->execute([(int)$data['id_estudiante']]);
        echo json_encode(['ok' => true, 'mensaje' => 'Estudiante eliminado correctamente.']);
        exit;
    }

    if ($accion === 'eliminar_alerta' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $stmt = $pdo->prepare("DELETE FROM bitacora_alertas WHERE id_alerta = ?");
        $stmt->execute([(int)$data['id_alerta']]);
        echo json_encode(['ok' => true, 'mensaje' => 'Alerta marcada como atendida.']);
        exit;
    }

    if ($accion === 'crear_usuario' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $username = trim($data['username']);
        $nombreMostrar = trim($data['nombre_mostrar']);
        $nuevoRol = $data['rol'];
        $idEst = ($nuevoRol === 'padre' && !empty($data['id_estudiante'])) ? (int)$data['id_estudiante'] : null;

        $pdo->beginTransaction();

        $stmt = $pdo->prepare("INSERT INTO usuarios (username, password, nombre_mostrar, rol, id_estudiante) VALUES (?, ?, ?, ?, ?)");
        $stmt->execute([$username, $data['password'], $nombreMostrar, $nuevoRol, $idEst]);
        $idUsuarioNuevo = (int)$pdo->lastInsertId();

        if ($nuevoRol === 'docente') {
            $grado = max(1, min(6, (int)($data['grado'] ?? 1)));
            $seccion = strtoupper(substr(trim($data['seccion'] ?? 'A'), 0, 1)) ?: 'A';
            $correo = strtolower(preg_replace('/[^a-zA-Z0-9._-]/', '', $username)) . '_' . random_int(10, 99) . '@primaria.edu.mx';

            $stmtDoc = $pdo->prepare("INSERT INTO docentes (nombre, correo, id_usuario) VALUES (?, ?, ?)");
            $stmtDoc->execute([$nombreMostrar, $correo, $idUsuarioNuevo]);
            $idDocente = (int)$pdo->lastInsertId();

            $stmtGrp = $pdo->prepare("INSERT INTO grupos (grado, seccion, ciclo_escolar, id_docente) VALUES (?, ?, '2026-2027', ?)");
            $stmtGrp->execute([$grado, $seccion, $idDocente]);
        }

        $pdo->commit();
        echo json_encode(['ok' => true, 'mensaje' => 'Cuenta creada y sincronizada en el sistema.']);
        exit;
    }

    if ($accion === 'eliminar_usuario' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        exigirRol(['admin']);
        $data = json_decode(file_get_contents('php://input'), true);
        $idUsuario = (int)$data['id_usuario'];

        if ($idUsuario === (int)$_SESSION['id_usuario']) {
            http_response_code(400);
            echo json_encode(['error' => 'No puedes eliminar la cuenta con la que iniciaste sesión.']);
            exit;
        }

        $stmtDoc = $pdo->prepare("SELECT id_docente FROM docentes WHERE id_usuario = ? LIMIT 1");
        $stmtDoc->execute([$idUsuario]);
        $doc = $stmtDoc->fetch();

        if ($doc) {
            try {
                $pdo->prepare("DELETE FROM grupos WHERE id_docente = ?")->execute([$doc['id_docente']]);
                $pdo->prepare("DELETE FROM docentes WHERE id_docente = ?")->execute([$doc['id_docente']]);
            } catch (PDOException $e) {
                http_response_code(409);
                echo json_encode(['error' => 'No se puede eliminar este maestro porque tiene alumnos asignados. Reasigna o elimina primero a sus alumnos.']);
                exit;
            }
        }

        $pdo->prepare("DELETE FROM usuarios WHERE id_usuario = ?")->execute([$idUsuario]);
        echo json_encode(['ok' => true, 'mensaje' => 'Cuenta de usuario eliminada correctamente.']);
        exit;
    }

    http_response_code(400);
    echo json_encode(['error' => 'Acción no válida']);
} catch (Exception $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    http_response_code(500);
    echo json_encode(['error' => $e->getMessage()]);
}