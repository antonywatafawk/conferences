CREATE DATABASE IF NOT EXISTS beauty_salon
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE beauty_salon;

CREATE TABLE clients (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE masters (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE service_categories (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE services (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    category_id TINYINT UNSIGNED NOT NULL,
    name VARCHAR(100) NOT NULL UNIQUE,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_services_category
        FOREIGN KEY (category_id) REFERENCES service_categories (id),
    CONSTRAINT chk_services_duration CHECK (duration_minutes > 0),
    CONSTRAINT chk_services_price CHECK (price >= 0)
) ENGINE=InnoDB;

CREATE TABLE appointment_statuses (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE appointments (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    client_id INT UNSIGNED NOT NULL,
    master_id INT UNSIGNED NOT NULL,
    service_id INT UNSIGNED NOT NULL,
    status_id TINYINT UNSIGNED NOT NULL,
    appointment_at DATETIME NOT NULL,
    CONSTRAINT fk_appointments_client
        FOREIGN KEY (client_id) REFERENCES clients (id),
    CONSTRAINT fk_appointments_master
        FOREIGN KEY (master_id) REFERENCES masters (id),
    CONSTRAINT fk_appointments_service
        FOREIGN KEY (service_id) REFERENCES services (id),
    CONSTRAINT fk_appointments_status
        FOREIGN KEY (status_id) REFERENCES appointment_statuses (id)
) ENGINE=InnoDB;

INSERT INTO service_categories (name) VALUES
    ('Стрижка'),
    ('Окрашивание'),
    ('Уход');

INSERT INTO appointment_statuses (name) VALUES
    ('Новая'),
    ('Подтверждена'),
    ('Выполнена'),
    ('Отменена');
