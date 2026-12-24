<?php

declare(strict_types=1);

$config = require __DIR__ . '/../config/local.php';

$dsn = "mysql:host={$config['host']};port={$config['port']};"
     . "dbname={$config['database']};charset=utf8mb4";

$pdo = new PDO($dsn, $config['username'], $config['password'], [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_EMULATE_PREPARES => false,
]);

// Учебная учётная запись администратора по условию задания.
$hash = password_hash('Demo77', PASSWORD_DEFAULT);

$stmt = $pdo->prepare(
    'INSERT INTO users (login, password_hash, full_name, phone, email, role_id)
     VALUES (:login, :hash, :name, :phone, :email, 2)
     ON DUPLICATE KEY UPDATE password_hash = :updated_hash, role_id = 2'
);

$stmt->execute([
    'login' => 'Conf2027',
    'hash' => $hash,
    'name' => 'Администратор портала',
    'phone' => '8(000)000-00-00',
    'email' => 'admin@conferences.local',
    'updated_hash' => $hash,
]);

echo "Администратор создан или обновлён.\n";
