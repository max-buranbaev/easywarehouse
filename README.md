# EasyWarehouse - Личный склад

Простая система для учёта личных вещей и запчастей.

## Возможности

- Хранение информации о вещах и запчастях с артикулами
- Организация по категориям
- Учёт местоположений (с поддержкой иерархии)
- Отслеживание количества
- История перемещений вещей

## Структура БД

### Таблицы:

1. **categories** - категории вещей (Электроника, Автозапчасти, и т.д.)
2. **locations** - места хранения (Гараж, Стеллаж 1, и т.д.)
3. **items** - вещи и запчасти с номерами, количеством, описанием
4. **item_movements** - история перемещений между локациями

## Установка

1. Установите зависимости:
```bash
pip install -r requirements.txt
```

2. Настройте подключение к БД в файле `.env` (см. `.env.example`)

3. Проверьте подключение:
```bash
python init_db.py check
```

4. Создайте таблицы:
```bash
python init_db.py init
```

5. Загрузите начальные данные (опционально):
```bash
python init_db.py seed
```

Или всё сразу:
```bash
python init_db.py all
```

## Использование

### Проверка статистики:
```bash
python init_db.py stats
```

### Прямое подключение через psql:
```bash
psql -h $DATABASE_HOST -p $DATABASE_PORT -U $DATABASE_USERNAME -d $DATABASE_NAME
```

## Примеры запросов

### Найти все запчасти в определённой локации:
```sql
SELECT i.name, i.part_number, i.quantity, l.name as location
FROM items i
LEFT JOIN locations l ON i.location_id = l.id
WHERE l.name = 'Стеллаж 1';
```

### Найти запчасть по номеру:
```sql
SELECT * FROM items WHERE part_number LIKE '%OE-0415%';
```

### Список всех вещей по категориям:
```sql
SELECT c.name as category, COUNT(i.id) as items_count, SUM(i.quantity) as total_quantity
FROM categories c
LEFT JOIN items i ON c.id = i.category_id
GROUP BY c.id, c.name
ORDER BY items_count DESC;
```

### Вещи с количеством ниже минимального:
```sql
SELECT name, part_number, quantity, min_quantity, location_id
FROM items
WHERE quantity < min_quantity;
```

## Файлы проекта

- `schema.sql` - схема базы данных
- `seed.sql` - начальные данные для примера
- `init_db.py` - скрипт инициализации БД
- `.env` - настройки подключения (не коммитится в git)
- `.env.example` - пример настроек

## Лицензия

Личный проект
