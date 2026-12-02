## 5. Деректер қоры және ER диаграммасы
![ER диаграммасы](diagrams/05-er.png)

Деректер қоры: `db/schema.sql`, сұраныстар: `db/queries.sql`.
Кестелер: users, cars, services, locations, orders, order_services, payments, reviews, order_status_history.

## 6. Архитектура (C4)
![C4 Context](diagrams/05-c4-context.png)
![C4 Container](diagrams/05-c4-container.png)

## 7. Интерфейс
Figma: `prototype.txt` файлындағы жарияланған сілтеме.
Экрандар `diagrams/ui/` ішінде орналасқан. Жергілікті интерактивті демо: `prototype-local.html`.

## 8. Сапа және тестілеу
- Тест-кейстер: [docs/tests.md](docs/tests.md)
- Жобалау үлгісі және қауіпсіздік: [docs/quality.md](docs/quality.md)
- State үлгісінің коды: [code/OrderState.ts](code/OrderState.ts)

> Ескерту: C4 Container диаграммасында Flutter және REST API ұсынылған архитектура ретінде көрсетілген. Егер диплом жобасының нақты технологиялық стегі басқа болса, осы блоктарды нақты стекке сәйкестендір.
