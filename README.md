# Выездной автодетейлингке тапсырыс беруге арналған мобильді қосымша

Автор: Қапар Қайсар, ВТ(КИ)к 24-1

## Мәселе

Автодетейлинг қызметін алу үшін клиент көлігін студияға апарып, көп уақыт жоғалтады, ал бос уақыт пен бағаны телефонмен ғана анықтауға болады. Жоба клиентке қызметті таңдап, көлігі тұрған жерге шебер шақыруға мүмкіндік беретін мобильді қосымшаны әзірлейді. Қосымша автодетейлинг шеберлері мен көлік иелеріне арналған.

## Акторлар

- Клиент
- Шебер (детейлер)
- Әкімші

## Талаптар

### Функционалдық

1. Жүйе клиентке детейлинг қызметтерін таңдауға мүмкіндік беруі керек
2. Жүйе клиентке мекенжай мен күн-уақытты көрсетуге мүмкіндік беруі керек
3. Жүйе қызметтің құнын автоматты түрде есептеуі керек
4. Жүйе шебердің бос екенін тексеруі керек
5. Жүйе шеберге жаңа тапсырыс туралы хабарлама жіберуі керек

### Функционалдық емес

1. Қосымша Android және iOS құрылғыларында жұмыс істеуі керек
2. Тапсырыс беру 1 минуттан аз уақытта орындалуы керек

## Диаграммалар

### 1. Use Case
![Use Case](diagrams/01-usecase.png)

### 2. Class
![Class](diagrams/02-class.png)

### 3. Activity: Детейлингке тапсырыс беру
![Activity](diagrams/03-activity.png)

### 4. Sequence: Детейлингке тапсырыс беру
![Sequence](diagrams/04-sequence.png)

## 5-жұмыс: деректер қоры және архитектура

### 5. ER диаграммасы
![ER](diagrams/05-er.png)

Деректер қоры: [db/schema.sql](db/schema.sql), [db/queries.sql](db/queries.sql)

### 6. Архитектура (C4)
![Context](diagrams/05-c4-context.png)
![Container](diagrams/05-c4-container.png)

## 6-жұмыс: интерфейс, тестілеу және қауіпсіздік

### 7. Интерфейс
Figma: https://www.figma.com/design/MzwB7R2PudPmZTaDn9fse3/Autodetailing?m=auto&agent-thread=6a9395fe-1337-4056-9f26-9b43a2b1198e

![Дизайн-жүйе](diagrams/ui/00-design-system.png)

![Экран 1](diagrams/ui/01-login.png)
![Экран 2](diagrams/ui/02-services.png)
![Экран 3](diagrams/ui/03-car.png)
![Экран 4](diagrams/ui/04-address-time.png)
![Экран 5](diagrams/ui/05-master.png)
![Экран 6](diagrams/ui/06-summary.png)
![Экран 7](diagrams/ui/07-payment.png)
![Экран 8](diagrams/ui/08-success.png)
![Экран 9](diagrams/ui/09-my-orders.png)

### 8. Сапа
Тест-кейстер: [tests.md](docs/tests.md)
Жобалау үлгісі (Strategy), қауіпсіздік: [quality.md](docs/quality.md)

Код: [code/PriceStrategy.cs](code/PriceStrategy.cs)

## Репозиторий құрылымы

```
diploma-autodetailing/
├── README.md
├── prototype.txt
├── diagrams/   (01-usecase … 05-c4-container, ui/)
├── db/         (schema.sql, queries.sql)
├── code/       (PriceStrategy.cs)
├── docs/       (tests.md, quality.md)
└── src/
```
