-- Прецедент: Клиент қызметтер тізімін көреді (SELECT)
SELECT name, base_price, duration_min FROM services ORDER BY base_price;

-- Прецедент: Шебердің бос екенін тексеру, 10.12 күні 14:00-18:00 (JOIN, NOT EXISTS)
SELECT m.id, m.full_name
FROM masters m
JOIN master_schedule s ON s.master_id = m.id
WHERE s.work_date = '2026-12-10' AND s.start_time <= '14:00' AND s.end_time >= '18:00'
  AND NOT EXISTS (
      SELECT 1 FROM orders o
      WHERE o.master_id = m.id
        AND o.status IN ('new','confirmed','in_progress')
        AND date(o.scheduled_at) = '2026-12-10'
        AND time(o.scheduled_at) BETWEEN '14:00' AND '18:00');

-- Прецедент: Тапсырыс құнын автоматты есептеу (JOIN, GROUP BY)
SELECT o.id, SUM(oi.price) AS total_price
FROM orders o JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.id;

-- Прецедент: Тапсырыс беру (INSERT)
INSERT INTO orders (client_id, master_id, car_id, address, scheduled_at, status, created_at)
VALUES (3, 1, 3, 'Алматы, Сатпаев 22', '2026-12-10 09:00', 'new', '2026-11-30');

-- Прецедент: Шеберге жаңа тапсырыс туралы хабарлама жіберу (INSERT)
INSERT INTO notifications (user_id, text, sent_at) VALUES (7, 'Жаңа тапсырыс', '2026-11-30');

-- Прецедент: Шебер өзінің жаңа тапсырыстарын көреді (JOIN)
SELECT o.id, o.scheduled_at, o.address, c.full_name AS client, car.brand, car.model
FROM orders o
JOIN clients c ON c.id = o.client_id
JOIN cars car  ON car.id = o.car_id
WHERE o.master_id = 1 AND o.status = 'new'
ORDER BY o.scheduled_at;

-- Прецедент: Клиент тапсырыстар тарихын көреді (JOIN)
SELECT o.scheduled_at, o.status, p.amount, p.status AS payment_status
FROM orders o LEFT JOIN payments p ON p.order_id = o.id
WHERE o.client_id = 1
ORDER BY o.scheduled_at DESC;

-- Прецедент: Әкімші шебер рейтингін көреді (JOIN, GROUP BY)
SELECT m.full_name, ROUND(AVG(r.rating),2) AS avg_rating, COUNT(*) AS reviews
FROM reviews r
JOIN orders o  ON o.id = r.order_id
JOIN masters m ON m.id = o.master_id
GROUP BY m.id
ORDER BY avg_rating DESC;

-- Прецедент: Әкімші қызметтер бойынша түсімді көреді (JOIN, GROUP BY)
SELECT s.name, COUNT(*) AS cnt, SUM(oi.price) AS revenue
FROM order_items oi JOIN services s ON s.id = oi.service_id
GROUP BY s.id ORDER BY revenue DESC;
