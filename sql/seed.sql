USE conferences;

INSERT INTO roles (id, name) VALUES
    (1, 'user'),
    (2, 'admin');

INSERT INTO rooms (id, name) VALUES
    (1, 'Аудитория'),
    (2, 'Коворкинг'),
    (3, 'Кинозал');

INSERT INTO payment_methods (id, name) VALUES
    (1, 'При очном посещении'),
    (2, 'Переводом по СБП');

INSERT INTO statuses (id, name) VALUES
    (1, 'Новая'),
    (2, 'Мероприятие назначено'),
    (3, 'Завершено');
