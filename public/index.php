<?php

declare(strict_types=1);

use App\Db;

require __DIR__ . '/../src/bootstrap.php';

$title = 'Конференции.РФ';
$rooms = [];
$error = null;

try {
    $rooms = Db::pdo()->query('SELECT name FROM rooms ORDER BY id')->fetchAll();
} catch (PDOException $exception) {
    http_response_code(503);
    error_log($exception->getMessage());
    $error = 'Не удалось получить данные. Проверьте подключение к базе.';
}

require __DIR__ . '/../views/header.php';
?>

<h1>Бронирование помещений для конференций</h1>

<?php if ($error !== null): ?>
    <p class="alert alert-error" role="alert"><?= e($error) ?></p>
<?php else: ?>
    <h2>Доступные помещения</h2>
    <ul class="room-list">
        <?php foreach ($rooms as $room): ?>
            <li><?= e($room['name']) ?></li>
        <?php endforeach; ?>
    </ul>
<?php endif; ?>

<?php require __DIR__ . '/../views/footer.php'; ?>
