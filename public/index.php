<?php

$config = require __DIR__ . '/../config/local.php';

try {
    $dsn = "mysql:host={$config['host']};port={$config['port']};"
         . "dbname={$config['database']};charset=utf8mb4";

    $pdo = new PDO($dsn, $config['username'], $config['password'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);

    $pdo->query('SELECT 1');

    echo '<h1>Конференции.РФ</h1>';
    echo '<p>Подключение к базе данных выполнено успешно.</p>';

} catch (PDOException $e) {
    http_response_code(500);
    error_log($e->getMessage());

    echo '<p>Ошибка подключения к базе данных.</p>';
}