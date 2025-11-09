-- Начальные данные для личного склада

-- Примеры категорий
INSERT INTO categories (name, description) VALUES
    ('Электроника', 'Электронные компоненты и устройства'),
    ('Автозапчасти', 'Запчасти для автомобилей'),
    ('Инструменты', 'Ручные и электрические инструменты'),
    ('Крепёж', 'Болты, гайки, шурупы и т.д.'),
    ('Бытовая техника', 'Техника для дома'),
    ('Прочее', 'Разные вещи')
ON CONFLICT (name) DO NOTHING;

-- Примеры местоположений (иерархическая структура)
INSERT INTO locations (name, description, parent_location_id) VALUES
    ('Гараж', 'Основное хранилище', NULL),
    ('Дом', 'Жилое помещение', NULL),
    ('Балкон', 'Балкон в квартире', NULL)
ON CONFLICT DO NOTHING;

-- Подлокации в гараже
INSERT INTO locations (name, description, parent_location_id) VALUES
    ('Стеллаж 1', 'Первый стеллаж в гараже', (SELECT id FROM locations WHERE name = 'Гараж' LIMIT 1)),
    ('Стеллаж 2', 'Второй стеллаж в гараже', (SELECT id FROM locations WHERE name = 'Гараж' LIMIT 1)),
    ('Верстак', 'Рабочий верстак', (SELECT id FROM locations WHERE name = 'Гараж' LIMIT 1)),
    ('Ящик инструментов', 'Красный ящик с инструментами', (SELECT id FROM locations WHERE name = 'Гараж' LIMIT 1))
ON CONFLICT DO NOTHING;

-- Примеры вещей (можно удалить позже)
INSERT INTO items (name, part_number, category_id, location_id, quantity, description, notes) VALUES
    (
        'Резистор 10кОм',
        'R10K-0.25W',
        (SELECT id FROM categories WHERE name = 'Электроника' LIMIT 1),
        (SELECT id FROM locations WHERE name = 'Стеллаж 1' LIMIT 1),
        50,
        'Резистор 10 кОм, 0.25 Вт',
        'В коробке с электроникой'
    ),
    (
        'Масляный фильтр',
        'OE-0415208012',
        (SELECT id FROM categories WHERE name = 'Автозапчасти' LIMIT 1),
        (SELECT id FROM locations WHERE name = 'Стеллаж 2' LIMIT 1),
        2,
        'Масляный фильтр для Toyota',
        'Запас для следующей замены'
    )
ON CONFLICT DO NOTHING;
