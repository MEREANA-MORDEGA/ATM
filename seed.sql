-- Очистка структуры
DROP TABLE IF EXISTS operation_log CASCADE;
DROP TABLE IF EXISTS session CASCADE;
DROP TABLE IF EXISTS transition CASCADE;
DROP TABLE IF EXISTS "user" CASCADE;
DROP TABLE IF EXISTS event CASCADE;
DROP TABLE IF EXISTS account CASCADE;
DROP TABLE IF EXISTS terminal CASCADE;
DROP TABLE IF EXISTS action CASCADE;
DROP TABLE IF EXISTS guard CASCADE;
DROP TABLE IF EXISTS event_source CASCADE;
DROP TABLE IF EXISTS state CASCADE;
DROP TABLE IF EXISTS role CASCADE;

-- Создание структуры
CREATE TABLE state (
    ID_state SERIAL PRIMARY KEY,
    state_code VARCHAR(50) UNIQUE NOT NULL,
    state_name VARCHAR(150),
    description TEXT,
    is_initial BOOLEAN DEFAULT FALSE,
    is_final BOOLEAN DEFAULT FALSE,
    order_no INTEGER
);

CREATE TABLE event_source (
    ID_source SERIAL PRIMARY KEY,
    source_code VARCHAR(50) UNIQUE NOT NULL,
    source_name VARCHAR(150)
);

CREATE TABLE guard (
    ID_guard SERIAL PRIMARY KEY,
    guard_code VARCHAR(50) UNIQUE NOT NULL,
    guard_name VARCHAR(150),
    description TEXT,
    guard_type VARCHAR(30)
);

CREATE TABLE action (
    ID_action SERIAL PRIMARY KEY,
    action_code VARCHAR(50) UNIQUE NOT NULL,
    action_name VARCHAR(150),
    description TEXT,
    action_type VARCHAR(30)
);

CREATE TABLE terminal (
    ID_terminal SERIAL PRIMARY KEY,
    terminal_code VARCHAR(50) UNIQUE NOT NULL,
    location VARCHAR(200),
    status VARCHAR(30)
);

CREATE TABLE account (
    ID_account SERIAL PRIMARY KEY,
    card_number VARCHAR(20) UNIQUE NOT NULL,
    pin_hash VARCHAR(255),
    balance NUMERIC(12,2),
    status VARCHAR(30),
    valid_thru VARCHAR(5),
    last_name VARCHAR(100),
    first_name VARCHAR(100),
    cvc VARCHAR(3),
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE role (
    ID_role SERIAL PRIMARY KEY,
    role_code VARCHAR(50) UNIQUE NOT NULL,
    role_name VARCHAR(150),
    description TEXT,
    access_level INTEGER
);

CREATE TABLE event (
    ID_event SERIAL PRIMARY KEY,
    event_code VARCHAR(50) UNIQUE NOT NULL,
    event_name VARCHAR(150),
    source_id INTEGER REFERENCES event_source(ID_source),
    is_cond BOOLEAN DEFAULT FALSE
);

CREATE TABLE "user" (
    ID_user SERIAL PRIMARY KEY,
    login VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255),
    last_name VARCHAR(100),
    first_name VARCHAR(100),
    patronymic VARCHAR(100),
    role_id INTEGER REFERENCES role(ID_role),
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE transition (
    ID_transition SERIAL PRIMARY KEY,
    from_state_id INTEGER REFERENCES state(ID_state),
    event_id INTEGER REFERENCES event(ID_event),
    to_state_id INTEGER REFERENCES state(ID_state),
    guard_id INTEGER REFERENCES guard(ID_guard),
    action_id INTEGER REFERENCES action(ID_action),
    priority INTEGER
);

CREATE TABLE session (
    ID_session SERIAL PRIMARY KEY,
    terminal_id INTEGER REFERENCES terminal(ID_terminal),
    account_id INTEGER REFERENCES account(ID_account),
    started_at TIMESTAMP DEFAULT now(),
    ended_at TIMESTAMP,
    status VARCHAR(30)
);

CREATE TABLE operation_log (
    ID_log SERIAL PRIMARY KEY,
    session_id INTEGER REFERENCES session(ID_session),
    user_id INTEGER REFERENCES "user"(ID_user),
    transition_id INTEGER REFERENCES transition(ID_transition),
    from_state_id INTEGER REFERENCES state(ID_state),
    to_state_id INTEGER REFERENCES state(ID_state),
    event_id INTEGER REFERENCES event(ID_event),
    guard_result BOOLEAN,
    amount NUMERIC(12,2),
    result VARCHAR(30),
    created_at TIMESTAMP DEFAULT now()
);

-- Заполнение данными
INSERT INTO state (state_code, state_name, is_initial, is_final, order_no) VALUES
('idle', 'Ожидание карты', TRUE, FALSE, 1),
('pin_input', 'Ввод PIN', FALSE, FALSE, 2),
('main_menu', 'Главное меню', FALSE, FALSE, 3),
('error', 'Ошибка', FALSE, TRUE, 4),
('card_return', 'Возврат карты', FALSE, FALSE, 5),
('receipt_print', 'Печать чека', FALSE, FALSE, 6),
('service_mode', 'Сервисный режим', FALSE, FALSE, 7);

INSERT INTO event_source (source_code, source_name) VALUES
('client', 'Клиент'),
('system', 'Система'),
('terminal', 'Терминал'),
('network', 'Сеть'),
('admin', 'Администратор');

INSERT INTO guard (guard_code, guard_name, description, guard_type) VALUES
('check_pin', 'Проверка PIN', 'Сверка хэша PIN-кода', 'PIN'),
('check_balance', 'Проверка баланса', 'Достаточность средств', 'balance'),
('check_card_valid', 'Проверка срока карты', 'Срок действия не истёк', 'card'),
('check_daily_limit', 'Проверка дневного лимита', 'Лимит снятия не превышен', 'balance'),
('check_terminal_status', 'Проверка статуса терминала', 'Терминал активен', 'status');

INSERT INTO action (action_code, action_name, description, action_type) VALUES
('show_menu', 'Показать меню', 'Вывод главного меню на экран', 'display'),
('dispense_cash', 'Выдача наличных', 'Физическая выдача денег', 'dispense'),
('print_receipt', 'Печать чека', 'Распечатать чек операции', 'print'),
('eject_card', 'Извлечение карты', 'Вернуть карту клиенту', 'dispense'),
('log_error', 'Запись ошибки', 'Зафиксировать ошибку в журнале', 'log'),
('show_balance', 'Показать баланс', 'Отобразить баланс на экране', 'display');

INSERT INTO terminal (terminal_code, location, status) VALUES
('ATM_001', 'ул. Ленина 1', 'active'),
('ATM_002', 'ул. Пушкина 15', 'active'),
('ATM_003', 'пр. Мира 42', 'maintenance'),
('ATM_004', 'ул. Ленина 100', 'active');

INSERT INTO account (card_number, pin_hash, balance, status, valid_thru, last_name, first_name, cvc) VALUES
('4276000011112222', '81dc9bdb52d04dc20036dbd8313ed055', 50000.00, 'active', '12/28', 'IVANOV', 'IVAN', '123'),
('5469000033334444', 'b59c67bf196a4758191e42f76670ceba', 125000.50, 'active', '08/27', 'PETROV', 'ALEXEY', '456'),
('4154000055556666', '4a7d1ed414474e4033ac29ccb8653d9b', 8750.00, 'active', '11/26', 'SIDOROV', 'DMITRY', '789'),
('4276000077778888', '77de68daecd823babbb58edb1c8e14d7', 0.00, 'blocked', '03/25', 'KUZNETSOV', 'SERGEY', '321');

INSERT INTO role (role_code, role_name, description, access_level) VALUES
('admin', 'Администратор', 'Полный доступ к системе', 100),
('operator', 'Оператор', 'Просмотр логов и инкассация', 50),
('viewer', 'Наблюдатель', 'Только просмотр журнала', 10),
('technician', 'Техник', 'Обслуживание терминалов', 75);

INSERT INTO event (event_code, event_name, source_id, is_cond) VALUES
('card_insert', 'Вставка карты', 1, FALSE),
('pin_entered', 'PIN введен', 1, TRUE),
('timeout', 'Таймаут', 2, FALSE),
('balance_req', 'Запрос баланса', 1, FALSE),
('withdraw_req', 'Запрос снятия', 1, TRUE),
('exit_req', 'Выход', 1, FALSE),
('card_eject', 'Извлечение карты', 3, FALSE),
('receipt_request', 'Запрос чека', 1, FALSE),
('service_enter', 'Вход в сервис', 5, FALSE),
('service_exit', 'Выход из сервиса', 5, FALSE),
('error_occurred', 'Произошла ошибка', 2, TRUE);

INSERT INTO "user" (login, password_hash, last_name, first_name, patronymic, role_id, is_active) VALUES
('admin', '21232f297a57a5a743894a0e4a801fc3', 'Иванов', 'Иван', 'Иванович', 1, TRUE),
('operator', '81dc9bdb52d04dc20036dbd8313ed055', 'PETROV', 'PETR', 'PETROVICH', 2, TRUE),
('viewer', '6b86b273ff34fce19d6b804eff5a3f57', 'SMIRNOV', 'ANDREY', 'PETROVICH', 3, TRUE),
('tech', '482c811da5d5b4bc6d497ffa98491e38', 'VOLKOV', 'MIKHAIL', 'IVANOVICH', 4, TRUE),
('manager', '21232f297a57a5a743894a0e4a801fc3', 'NOVIKOV', 'ELENA', 'SERGEEVNA', 1, TRUE);

INSERT INTO transition (from_state_id, event_id, to_state_id, guard_id, action_id, priority) VALUES
(1, 1, 2, NULL, NULL, 1),
(2, 2, 3, 1, 1, 1),
(1, 3, 4, NULL, 2, 2),
(3, 4, 3, 2, NULL, 1),
(3, 5, 3, 2, 2, 1),
(3, 6, 4, NULL, NULL, 1),
(3, 8, 6, NULL, 3, 1),
(6, 7, 5, NULL, 4, 1),
(5, 7, 1, NULL, NULL, 1),
(1, 9, 7, 5, NULL, 1),
(7, 10, 1, NULL, NULL, 1),
(2, 11, 4, NULL, 5, 1);

INSERT INTO session (terminal_id, account_id, started_at, ended_at, status) VALUES
(1, 1, now() - interval '1 day', now() - interval '23 hours', 'completed'),
(2, 2, now() - interval '2 hours', now() - interval '1 hour', 'completed'),
(3, 3, now() - interval '5 hours', now() - interval '4 hours', 'aborted'),
(1, 1, now() - interval '10 hours', now() - interval '9 hours', 'completed');

INSERT INTO operation_log (session_id, transition_id, from_state_id, to_state_id, event_id, guard_result, amount, result, created_at) VALUES
(1, 1, 1, 2, 1, TRUE, 0.00, 'success', now() - interval '1 day'),
(1, 2, 2, 3, 2, TRUE, 0.00, 'success', now() - interval '1 day' + interval '5 min'),
(2, 5, 3, 3, 5, TRUE, 5000.00, 'success', now() - interval '1 hour 55 min'),
(3, 12, 2, 4, 11, FALSE, 0.00, 'error', now() - interval '5 hours'),
(4, 1, 1, 2, 1, TRUE, 0.00, 'success', now() - interval '10 hours');