# Практическая работа № 4. Проверка базы данных

База данных: conferences.

## 1. Проверка справочников

```sql
SELECT id, name FROM statuses ORDER BY id;
```

| id | name |
| --- | --- |
| 1 | Новая |
| 2 | Мероприятие назначено |
| 3 | Завершено |

```sql
SELECT id, name FROM rooms ORDER BY id;
```

| id | name |
| --- | --- |
| 1 | Аудитория |
| 2 | Коворкинг |
| 3 | Кинозал |

```sql
SELECT id, name FROM payment_methods ORDER BY id;
```

| id | name |
| --- | --- |
| 1 | При очном посещении |
| 2 | Переводом по СБП |

```sql
SELECT id, name FROM roles ORDER BY id;
```

| id | name |
| --- | --- |
| 1 | user |
| 2 | admin |

## 2. Проверка администратора

```sql
SELECT u.id, u.login, r.name AS role
FROM users u JOIN roles r ON r.id = u.role_id
WHERE u.login = 'Conf2027';
```

| id | login | role |
| --- | --- | --- |
| 1 | Conf2027 | admin |

Повторный запуск: `php bin/create_admin.php`.

Администратор создан или обновлён.

```sql
SELECT u.id, u.login, r.name AS role
FROM users u JOIN roles r ON r.id = u.role_id
WHERE u.login = 'Conf2027';
```

| id | login | role |
| --- | --- | --- |
| 1 | Conf2027 | admin |

Администратор остался в единственном экземпляре с прежним идентификатором.

```sql
SELECT login, password_hash FROM users WHERE login = 'Conf2027';
```

| login | password_hash |
| --- | --- |
| Conf2027 | $2y$12$nNewx7z0cNR9IB1mktVrE.MpSo0orUujlgtXGNP12z.mADldkV2he |

Пароль хранится в виде хеша. Проверка password_verify выполнена успешно.

## 3. Проверка внешнего ключа

```sql
INSERT INTO bookings (user_id, room_id, start_date, payment_method_id)
VALUES (9999, 1, '2027-03-01', 1);
```

```text
SQLSTATE[23000]: Integrity constraint violation: 1452 Cannot add or update a child row: a foreign key constraint fails (`conferences`.`bookings`, CONSTRAINT `fk_bookings_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`))
```

Получена ожидаемая ошибка 1452: пользователь не существует.

## 4. Проверка статуса заявки по умолчанию

```sql
INSERT INTO bookings (user_id, room_id, start_date, payment_method_id)
VALUES (1, 1, '2027-03-01', 1);
```


```sql
SELECT b.id, s.name AS status
FROM bookings b JOIN statuses s ON s.id = b.status_id
WHERE b.id = 2;
```

| id | status |
| --- | --- |
| 2 | Новая |

Статус «Новая» присвоен автоматически.

## 5. Вывод заявки с названиями из справочников

```sql
SELECT b.id, u.login, rm.name AS room, b.start_date, pm.name AS payment, s.name AS status
FROM bookings b
JOIN users u ON u.id = b.user_id
JOIN rooms rm ON rm.id = b.room_id
JOIN payment_methods pm ON pm.id = b.payment_method_id
JOIN statuses s ON s.id = b.status_id
WHERE b.id = 2
ORDER BY b.created_at DESC;
```

| id | login | room | start_date | payment | status |
| --- | --- | --- | --- | --- | --- |
| 2 | Conf2027 | Аудитория | 2027-03-01 | При очном посещении | Новая |

## Итог

Все пять проверок выполнены. Тестовая заявка удалена откатом транзакции (ROLLBACK); существующие записи не удалялись.
