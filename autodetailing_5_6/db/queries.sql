-- 1. Прецедент: Клиенттің барлық тапсырыстарын көру
SELECT o.id, o.scheduled_at, o.status, o.total_price, c.brand, c.model
FROM orders o
JOIN cars c ON c.id = o.car_id
WHERE o.client_id = 1
ORDER BY o.scheduled_at DESC;

-- 2. Прецедент: Таңдалған тапсырыстың қызметтерін көру
SELECT s.name, os.quantity, os.unit_price,
       (os.quantity * os.unit_price) AS line_total
FROM order_services os
JOIN services s ON s.id = os.service_id
WHERE os.order_id = 1;

-- 3. Прецедент: Детейлердің рейтингін және орындалған тапсырыс санын көру
SELECT u.full_name, u.rating, COUNT(o.id) AS completed_orders
FROM users u
LEFT JOIN orders o ON o.detailer_id = u.id AND o.status = 'completed'
WHERE u.role = 'detailer'
GROUP BY u.id, u.full_name, u.rating;

-- 4. Прецедент: Әкімшіге төлем мәртебелері бойынша түсімді көру
SELECT status, COUNT(*) AS payment_count, SUM(amount) AS total_amount
FROM payments
GROUP BY status;

-- 5. Прецедент: Детейлерге жаңа тапсырыстар тізімін көрсету
SELECT o.id, o.scheduled_at, o.total_price, l.address,
       c.brand || ' ' || c.model AS car
FROM orders o
JOIN locations l ON l.id = o.location_id
JOIN cars c ON c.id = o.car_id
WHERE o.status = 'new'
ORDER BY o.scheduled_at;

-- 6. Прецедент: Әкімшіге тапсырыс тарихын көру
SELECT h.order_id, h.old_status, h.new_status, h.changed_at, u.full_name AS changed_by
FROM order_status_history h
JOIN users u ON u.id = h.changed_by
ORDER BY h.changed_at DESC;
