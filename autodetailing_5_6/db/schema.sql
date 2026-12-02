PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name VARCHAR(120) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(120) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('client','detailer','admin')),
    rating REAL NOT NULL DEFAULT 0 CHECK (rating BETWEEN 0 AND 5),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cars (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER NOT NULL,
    brand VARCHAR(60) NOT NULL,
    model VARCHAR(60) NOT NULL,
    plate_number VARCHAR(20) UNIQUE,
    color VARCHAR(40),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS services (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1))
);

CREATE TABLE IF NOT EXISTS locations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER NOT NULL,
    address VARCHAR(255) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    comment VARCHAR(255),
    FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER NOT NULL,
    detailer_id INTEGER,
    car_id INTEGER NOT NULL,
    location_id INTEGER NOT NULL,
    scheduled_at DATETIME NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'new'
      CHECK (status IN ('new','accepted','in_progress','completed','cancelled','rejected')),
    total_price DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (total_price >= 0),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES users(id),
    FOREIGN KEY (detailer_id) REFERENCES users(id),
    FOREIGN KEY (car_id) REFERENCES cars(id),
    FOREIGN KEY (location_id) REFERENCES locations(id)
);

CREATE TABLE IF NOT EXISTS order_services (
    order_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, service_id),
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(id)
);

CREATE TABLE IF NOT EXISTS payments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(30) NOT NULL CHECK (payment_method IN ('cash','card','kaspi')),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
      CHECK (status IN ('pending','paid','failed','refunded')),
    paid_at DATETIME,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS reviews (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL UNIQUE,
    client_id INTEGER NOT NULL,
    detailer_id INTEGER NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (client_id) REFERENCES users(id),
    FOREIGN KEY (detailer_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS order_status_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    changed_by INTEGER NOT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30) NOT NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES users(id)
);

-- Demo data
INSERT OR IGNORE INTO users (id, full_name, phone, email, password_hash, role, rating) VALUES
(1,'Айдана Серік','+77010000001','aidana@example.kz','demo_hash_client','client',0),
(2,'Нұрлан Әлиев','+77010000002','nurlan@example.kz','demo_hash_detailer','detailer',4.8),
(3,'Әкімші','+77010000003','admin@example.kz','demo_hash_admin','admin',0),
(4,'Ермек Қасым','+77010000004','ermek@example.kz','demo_hash_client2','client',0),
(5,'Мадина Ораз','+77010000005','madina@example.kz','demo_hash_client3','client',0);

INSERT OR IGNORE INTO cars (id, client_id, brand, model, plate_number, color) VALUES
(1,1,'Toyota','Camry','777AAA02','Ақ'),
(2,1,'Hyundai','Sonata','888BBB02','Қара'),
(3,4,'Kia','K5','555CCC02','Сұр'),
(4,4,'Lexus','ES','111DDD02','Қара'),
(5,1,'BMW','5 Series','222EEE02','Көк');

INSERT OR IGNORE INTO services (id, name, description, price, duration_minutes) VALUES
(1,'Сыртқы жуу','Кузовты қауіпсіз жуу және кептіру',7000,60),
(2,'Салон химчисткасы','Салонды терең тазалау',25000,180),
(3,'Полировка','Кузовты полировка жасау',40000,240),
(4,'Керамикалық қаптама','Қорғаныш керамикалық қабат',55000,300),
(5,'Детейлинг кешені','Кешенді сыртқы және ішкі тазалау',65000,360);

INSERT OR IGNORE INTO locations (id, client_id, address, latitude, longitude, comment) VALUES
(1,1,'Алматы қ., Абай даңғылы 10',43.2389,76.8897,'Көлік аулада тұр'),
(2,4,'Алматы қ., Әл-Фараби даңғылы 20',43.2185,76.9275,'Жер асты паркингі'),
(3,1,'Алматы қ., Достық даңғылы 15',43.2450,76.9560,'Ашық тұрақ'),
(4,4,'Алматы қ., Сәтбаев көшесі 30',43.2380,76.9100,'Кіру қақпасы жанында'),
(5,5,'Алматы қ., Назарбаев даңғылы 100',43.2500,76.9400,'Көлік аулада');

INSERT OR IGNORE INTO orders (id, client_id, detailer_id, car_id, location_id, scheduled_at, status, total_price) VALUES
(1,1,2,1,1,'2026-12-05 10:00:00','accepted',32000),
(2,4,2,3,2,'2026-12-06 14:00:00','new',7000),
(3,1,2,2,1,'2026-12-01 11:00:00','completed',40000),
(4,4,NULL,4,2,'2026-12-08 09:00:00','new',25000),
(5,1,2,5,1,'2026-12-09 13:00:00','cancelled',7000);

INSERT OR IGNORE INTO order_services (order_id, service_id, quantity, unit_price) VALUES
(1,1,1,7000),(1,2,1,25000),(2,1,1,7000),(3,3,1,40000),(4,2,1,25000),(5,1,1,7000);

INSERT OR IGNORE INTO payments (id, order_id, amount, payment_method, status, paid_at) VALUES
(1,1,32000,'kaspi','paid','2026-12-05 12:00:00'),
(2,2,7000,'card','pending',NULL),
(3,3,40000,'cash','paid','2026-12-01 15:00:00'),
(4,4,25000,'kaspi','pending',NULL),
(5,5,7000,'card','refunded','2026-12-02 10:00:00');

INSERT OR IGNORE INTO reviews (id, order_id, client_id, detailer_id, rating, comment) VALUES
(1,3,1,2,5,'Жұмыс сапалы әрі уақытында орындалды'),
(2,1,1,2,5,'Көлік өте жақсы тазаланды'),
(3,2,4,2,4,'Нәтижесі жақсы'),
(4,4,4,2,5,'Маман уақытында келді'),
(5,5,1,2,4,'Қызмет ұнады');

INSERT OR IGNORE INTO order_status_history (order_id, changed_by, old_status, new_status) VALUES
(1,3,NULL,'new'),(1,2,'new','accepted'),(2,3,NULL,'new'),
(3,2,'in_progress','completed'),(5,1,'new','cancelled');
