# Практическая работа № 3. Проект схемы базы данных

## 1. Предметная область: «Конференции.РФ»

Портал предназначен для подачи заявок на бронирование помещений для мероприятий. Пользователь регистрируется, выбирает помещение и способ оплаты, указывает дату начала. Администратор меняет статус заявки. После завершения мероприятия пользователь может оставить отзыв.

### Шаг 1. Сущности из описания

Пользователь, администратор, роль, помещение, конференция, заявка, способ оплаты, статус, отзыв, портал.

### Шаг 2. Выбор таблиц

| Сущность / таблица | Назначение | Вид |
|---|---|---|
| `users` | Хранит данные пользователей и администратора | Основная |
| `bookings` | Хранит заявки на бронирование | Основная |
| `reviews` | Хранит отзывы по заявкам | Основная |
| `roles` | Определяет права пользователя | Справочник |
| `rooms` | Содержит список помещений | Справочник |
| `payment_methods` | Содержит допустимые способы оплаты | Справочник |
| `statuses` | Содержит допустимые статусы | Справочник |

Отдельная таблица для администратора не нужна: он является пользователем с ролью `admin`. Конференция описывается самой заявкой. Портал — это приложение, а не объект, данные о котором нужно хранить.

## 2. Шаг 3. Поля и ограничения

PK — первичный ключ; FK — внешний ключ; UNIQUE — уникальное значение; NOT NULL — обязательное поле; AUTO_INCREMENT — автоматическое присвоение следующего идентификатора.

### 1. `roles` — Роли пользователей

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `TINYINT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `name` | `VARCHAR(20)` | UNIQUE, NOT NULL |

### 2. `users` — Учётные записи, включая администратора

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `login` | `VARCHAR(50)` | UNIQUE, NOT NULL |
| `password_hash` | `VARCHAR(255)` | NOT NULL |
| `full_name` | `VARCHAR(150)` | NOT NULL |
| `phone` | `VARCHAR(20)` | NOT NULL |
| `email` | `VARCHAR(100)` | NOT NULL |
| `role_id` | `TINYINT UNSIGNED` | FK → roles.id, NOT NULL |

### 3. `rooms` — Помещения для проведения мероприятий

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `name` | `VARCHAR(100)` | UNIQUE, NOT NULL |

### 4. `payment_methods` — Допустимые способы оплаты

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `TINYINT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `name` | `VARCHAR(50)` | UNIQUE, NOT NULL |

### 5. `statuses` — Статусы заявок

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `TINYINT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `name` | `VARCHAR(50)` | UNIQUE, NOT NULL |

### 6. `bookings` — Заявки на бронирование помещений

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `user_id` | `INT UNSIGNED` | FK → users.id, NOT NULL |
| `room_id` | `INT UNSIGNED` | FK → rooms.id, NOT NULL |
| `payment_method_id` | `TINYINT UNSIGNED` | FK → payment_methods.id, NOT NULL |
| `status_id` | `TINYINT UNSIGNED` | FK → statuses.id, NOT NULL |
| `start_date` | `DATE` | NOT NULL |
| `created_at` | `DATETIME` | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

### 7. `reviews` — Отзывы о завершённых мероприятиях

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `booking_id` | `INT UNSIGNED` | FK → bookings.id, UNIQUE, NOT NULL |
| `text` | `TEXT` | NOT NULL |
| `created_at` | `DATETIME` | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

Телефон хранится строкой, так как содержит скобки и дефисы (формат 8(XXX)XXX-XX-XX). Дата начала хранится как DATE. В поле password_hash хранится хеш пароля, а не сам пароль; 255 символов оставляются с запасом. Проверку формата логина, ФИО, телефона и почты выполняет приложение.

## 3. Шаг 4. Справочники

- `roles`: `user`, `admin`.
- `rooms`: аудитория, коворкинг, кинозал.
- `payment_methods`: при очном посещении, переводом по СБП.
- `statuses`: Новая, Мероприятие назначено, Завершено.

При создании заявки приложение назначает статус «Новая». Смена статуса доступна администратору. Отзыв можно сохранить только по завершённой заявке; это проверяется на серверной стороне. Уникальность booking_id допускает не более одного отзыва на заявку.

## 4. Шаг 5. Связи таблиц

| Связь | Тип | Внешний ключ |
|---|---|---|
| Одна роль — много пользователей | 1:N | `users.role_id → roles.id` |
| Один пользователь — много заявок | 1:N | `bookings.user_id → users.id` |
| Одно помещение — много заявок | 1:N | `bookings.room_id → rooms.id` |
| Один способ оплаты — много заявок | 1:N | `bookings.payment_method_id → payment_methods.id` |
| Один статус — много заявок | 1:N | `bookings.status_id → statuses.id` |
| Одна заявка — не более одного отзыва | 1:0..1 | `reviews.booking_id → bookings.id` (UNIQUE) |

Схема связей (стрелка направлена от родительской таблицы к зависимой):

```text
roles (id)
    │ 1:N
    ▼
users (id, role_id) ─────────── 1:N ─────┐
rooms (id) ─────────────────── 1:N ─────┤
payment_methods (id) ────────── 1:N ─────┤
statuses (id) ──────────────── 1:N ─────┤
                                         ▼
                                      bookings (id)
                                      user_id
                                      room_id
                                      payment_method_id
                                      status_id
                                         │ 1:0..1
                                         ▼
                                      reviews (booking_id UNIQUE)
```

## 5. Проверка схемы

В заявке не хранятся ФИО, названия помещения, способа оплаты и статуса. Вместо них используются внешние ключи. Имена и названия можно получить из соответствующих таблиц. Логин уникален. Все поля внешних ключей имеют такой же тип, как идентификаторы связанных таблиц. У пользователя может не быть заявок, а у заявки может не быть отзыва. Дублирование данных отсутствует.

# Дополнительное задание. Запись клиентов в салон красоты

### Шаг 1. Сущности из описания

Клиент, мастер, услуга, категория услуги, запись, дата и время, стоимость, статус, салон.

### Шаг 2. Выбор таблиц

Для одного салона достаточно шести таблиц: `clients` (клиенты), `masters` (мастера), `services` (услуги), `service_categories` (категории), `appointment_statuses` (статусы), `appointments` (записи). Дата, время и стоимость являются полями, а не отдельными таблицами. Считаем, что одна запись относится к одной услуге и одному мастеру.

### Шаг 3. Поля таблиц

### `clients` — Клиенты салона

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `full_name` | `VARCHAR(150)` | NOT NULL |
| `phone` | `VARCHAR(20)` | NOT NULL |

### `masters` — Мастера

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `full_name` | `VARCHAR(150)` | NOT NULL |

### `service_categories` — Категории услуг

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `TINYINT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `name` | `VARCHAR(50)` | UNIQUE, NOT NULL |

### `services` — Услуги салона

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `category_id` | `TINYINT UNSIGNED` | FK → service_categories.id, NOT NULL |
| `name` | `VARCHAR(100)` | UNIQUE, NOT NULL |
| `duration_minutes` | `SMALLINT UNSIGNED` | NOT NULL, значение > 0 |
| `price` | `DECIMAL(10,2)` | NOT NULL, значение ≥ 0 |

### `appointment_statuses` — Статусы записи

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `TINYINT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `name` | `VARCHAR(50)` | UNIQUE, NOT NULL |

### `appointments` — Записи клиентов на услуги

| Поле | Тип данных | Ограничения |
|---|---|---|
| `id` | `INT UNSIGNED` | PK, AUTO_INCREMENT, NOT NULL |
| `client_id` | `INT UNSIGNED` | FK → clients.id, NOT NULL |
| `master_id` | `INT UNSIGNED` | FK → masters.id, NOT NULL |
| `service_id` | `INT UNSIGNED` | FK → services.id, NOT NULL |
| `status_id` | `TINYINT UNSIGNED` | FK → appointment_statuses.id, NOT NULL |
| `appointment_at` | `DATETIME` | NOT NULL |

### Шаг 4. Справочники

Категории услуг (`service_categories`): стрижка, окрашивание, уход. Статусы записей (`appointment_statuses`): Новая, Подтверждена, Выполнена, Отменена. Каталог `services` содержит название, продолжительность и стоимость услуги.

### Шаг 5. Связи

- Одна категория — много услуг: `services.category_id → service_categories.id`.
- Один клиент — много записей: `appointments.client_id → clients.id`.
- Один мастер — много записей: `appointments.master_id → masters.id`.
- Одна услуга — много записей: `appointments.service_id → services.id`.
- Один статус — много записей: `appointments.status_id → appointment_statuses.id`.

```text
service_categories 1──N services ── 1:N ─┐
clients ─────────────────────────── 1:N ─┤
masters ─────────────────────────── 1:N ─┤──> appointments
appointment_statuses ────────────── 1:N ─┘
```

В записи хранятся идентификаторы клиента, мастера, услуги и статуса. Имена клиентов и мастеров, название услуги и её текущий тариф остаются в своих таблицах. Пересечение записей одного мастера по времени будет проверяться при оформлении записи.
