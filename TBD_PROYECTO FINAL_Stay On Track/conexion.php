<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function obtenerConexionPDO(?string $rolForzado = null): PDO {
    $host = '127.0.0.1';
    $db   = 'stay_on_track';
    $charset = 'utf8mb4';

    $rol = $rolForzado ?? ($_SESSION['rol'] ?? 'padre');

    $credenciales = [
        'padre'   => ['user' => 'stay_padre',   'pass' => 'Padre2026!'],
        'docente' => ['user' => 'stay_docente', 'pass' => 'Docente2026!'],
        'admin'   => ['user' => 'stay_admin',   'pass' => 'Admin2026!'],
    ];

    $cred = $credenciales[$rol] ?? $credenciales['padre'];
    $dsn = "mysql:host=$host;dbname=$db;charset=$charset";

    return new PDO($dsn, $cred['user'], $cred['pass'], [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => false,
    ]);
}