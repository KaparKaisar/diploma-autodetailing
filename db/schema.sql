-- Выездной автодетейлинг қосымшасы. ДҚБЖ: SQLite
PRAGMA foreign_keys = ON;

CREATE TABLE roles (
    id   INTEGER PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE users (
    id            INTEGER PRIMARY KEY,
    role_id       INTEGER NOT NULL,
    phone         VARCHAR(20)  NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    created_at    DATE NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE clients (
    id        INTEGER PRIMARY KEY,
    user_id   INTEGER NOT NULL UNIQUE,          -- 1:1 users
    full_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE masters (
    id               INTEGER PRIMARY KEY,
    user_id          INTEGER NOT NULL UNIQUE,   -- 1:1 users
    full_name        VARCHAR(100) NOT NULL,
    experience_years INTEGER NOT NULL CHECK (experience_years >= 0),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE cars (
    id        INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL,
    brand     VARCHAR(50) NOT NULL,
    model     VARCHAR(50) NOT NULL,
    plate     VARCHAR(15) NOT NULL UNIQUE,
    body_type VARCHAR(10) NOT NULL CHECK (body_type IN ('sedan','suv','minivan')),
    FOREIGN KEY (client_id) REFERENCES clients(id)
);

CREATE TABLE services (
    id           INTEGER PRIMARY KEY,
    name         VARCHAR(100) NOT NULL UNIQUE,
    base_price   INTEGER NOT NULL CHECK (base_price > 0),
    duration_min INTEGER NOT NULL CHECK (duration_min > 0)
);

-- M:N: шебер <-> қызмет
CREATE TABLE master_services (
    master_id  INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    PRIMARY KEY (master_id, service_id),
    FOREIGN KEY (master_id)  REFERENCES masters(id),
    FOREIGN KEY (service_id) REFERENCES services(id)
);

CREATE TABLE master_schedule (
    id         INTEGER PRIMARY KEY,
    master_id  INTEGER NOT NULL,
    work_date  DATE NOT NULL,
    start_time VARCHAR(5) NOT NULL,
    end_time   VARCHAR(5) NOT NULL,
    UNIQUE (master_id, work_date),
    FOREIGN KEY (master_id) REFERENCES masters(id)
);

CREATE TABLE orders (
    id           INTEGER PRIMARY KEY,
    client_id    INTEGER NOT NULL,
    master_id    INTEGER NOT NULL,
    car_id       INTEGER NOT NULL,
    address      VARCHAR(200) NOT NULL,
    scheduled_at DATETIME NOT NULL,
    status       VARCHAR(15) NOT NULL CHECK (status IN ('new','confirmed','in_progress','done','cancelled')),
    created_at   DATE NOT NULL,
    FOREIGN KEY (client_id) REFERENCES clients(id),
    FOREIGN KEY (master_id) REFERENCES masters(id),
    FOREIGN KEY (car_id)    REFERENCES cars(id)
);

-- M:N: тапсырыс <-> қызмет (баға тапсырыс кезіндегі күйінде сақталады)
CREATE TABLE order_items (
    order_id   INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    price      INTEGER NOT NULL CHECK (price > 0),
    PRIMARY KEY (order_id, service_id),
    FOREIGN KEY (order_id)   REFERENCES orders(id),
    FOREIGN KEY (service_id) REFERENCES services(id)
);

CREATE TABLE payments (
    id       INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL UNIQUE,
    amount   INTEGER NOT NULL CHECK (amount > 0),
    method   VARCHAR(20) NOT NULL,
    status   VARCHAR(10) NOT NULL CHECK (status IN ('paid','failed','refunded')),
    paid_at  DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE reviews (
    id         INTEGER PRIMARY KEY,
    order_id   INTEGER NOT NULL UNIQUE,
    rating     INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment    VARCHAR(300),
    created_at DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE notifications (
    id      INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    text    VARCHAR(200) NOT NULL,
    sent_at DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- ===== Тест жазбалар =====
INSERT INTO roles VALUES (1,'admin'),(2,'client'),(3,'master'),(4,'auditor'),(5,'support');

INSERT INTO users VALUES
(1,1,'+77010000001','h_admin','2026-09-01'),
(2,2,'+77010000002','h_c1','2026-09-05'),(3,2,'+77010000003','h_c2','2026-09-06'),
(4,2,'+77010000004','h_c3','2026-09-07'),(5,2,'+77010000005','h_c4','2026-09-08'),
(6,2,'+77010000006','h_c5','2026-09-09'),
(7,3,'+77020000001','h_m1','2026-09-02'),(8,3,'+77020000002','h_m2','2026-09-02'),
(9,3,'+77020000003','h_m3','2026-09-03'),(10,3,'+77020000004','h_m4','2026-09-03'),
(11,3,'+77020000005','h_m5','2026-09-04');

INSERT INTO clients VALUES
(1,2,'Айдос Нұрланов'),(2,3,'Мадина Сейтқызы'),(3,4,'Ержан Бекетов'),
(4,5,'Аружан Қасымова'),(5,6,'Талғат Оразов');

INSERT INTO masters VALUES
(1,7,'Бауыржан Әлімов',6),(2,8,'Сергей Ким',4),(3,9,'Нұрсұлтан Жақсылық',8),
(4,10,'Данияр Мұқан',3),(5,11,'Асхат Төлеуов',5);

INSERT INTO cars VALUES
(1,1,'Toyota','Camry','777AAA02','sedan'),(2,2,'Hyundai','Tucson','123BKA05','suv'),
(3,3,'Kia','Carnival','555KZA02','minivan'),(4,4,'BMW','X5','001XYZ02','suv'),
(5,5,'Chevrolet','Cobalt','808TTT02','sedan');

INSERT INTO services VALUES
(1,'Сыртқы жуу',5000,40),(2,'Салонды химчистка',15000,120),
(3,'Керамикалық қаптама',60000,300),(4,'Жылтырату',25000,180),
(5,'Фараларды жылтырату',8000,60);

INSERT INTO master_services VALUES (1,1),(1,4),(2,1),(2,2),(3,3),(3,4),(4,5),(5,2);

INSERT INTO master_schedule VALUES
(1,1,'2026-12-10','08:00','20:00'),(2,2,'2026-12-10','08:00','20:00'),
(3,3,'2026-12-10','10:00','18:00'),(4,4,'2026-12-11','09:00','19:00'),
(5,5,'2026-12-11','09:00','19:00');

INSERT INTO orders VALUES
(1,1,1,1,'Алматы, Абай 10','2026-11-20 10:00','done','2026-11-18'),
(2,2,2,2,'Алматы, Достық 5','2026-11-21 12:00','done','2026-11-19'),
(3,3,3,3,'Алматы, Сатпаев 22','2026-11-22 09:00','done','2026-11-20'),
(4,4,1,4,'Алматы, Розыбакиев 120','2026-11-23 15:00','done','2026-11-21'),
(5,5,4,5,'Алматы, Тимирязев 42','2026-11-24 11:00','done','2026-11-22'),
(6,1,2,1,'Алматы, Абай 10','2026-12-10 14:00','confirmed','2026-11-28'),
(7,2,1,2,'Алматы, Достық 5','2026-12-12 10:00','new','2026-11-29');

INSERT INTO order_items VALUES
(1,1,5000),(1,4,25000),(2,2,15000),(3,3,60000),(4,1,5000),(4,5,8000),
(5,5,8000),(6,2,15000),(7,1,5000);

INSERT INTO payments VALUES
(1,1,30000,'Kaspi Pay','paid','2026-11-20'),(2,2,15000,'Kaspi Pay','paid','2026-11-21'),
(3,3,60000,'card','paid','2026-11-22'),(4,4,13000,'Kaspi Pay','paid','2026-11-23'),
(5,5,8000,'card','paid','2026-11-24');

INSERT INTO reviews VALUES
(1,1,5,'Тез әрі сапалы','2026-11-20'),(2,2,4,'Жақсы, 10 минут кешікті','2026-11-21'),
(3,3,5,'Керемет нәтиже','2026-11-22'),(4,4,5,'Ұсынамын','2026-11-23'),
(5,5,3,'Жарайды','2026-11-24');

INSERT INTO notifications VALUES
(1,7,'Жаңа тапсырыс №6','2026-11-28'),(2,8,'Жаңа тапсырыс №7','2026-11-29'),
(3,3,'Тапсырыс №6 расталды','2026-11-28'),(4,2,'Тапсырыс №7 қабылданды','2026-11-29'),
(5,4,'Тапсырыс орындалды, пікір қалдырыңыз','2026-11-23');
