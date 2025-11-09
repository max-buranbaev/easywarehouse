#!/usr/bin/env python3
"""
Скрипт для инициализации базы данных личного склада
"""
import os
import sys
import psycopg2
from psycopg2 import sql
from dotenv import load_dotenv

# Загружаем переменные окружения
load_dotenv()

def get_db_config():
    """Получает конфигурацию БД из переменных окружения"""
    return {
        'host': os.getenv('DATABASE_HOST'),
        'port': os.getenv('DATABASE_PORT', 5432),
        'database': os.getenv('DATABASE_NAME'),
        'user': os.getenv('DATABASE_USERNAME'),
        'password': os.getenv('DATABASE_PASSWORD'),
        'sslmode': os.getenv('DATABASE_SSL_MODE', 'require')
    }

def check_connection():
    """Проверяет подключение к БД"""
    config = get_db_config()
    print(f"Подключение к БД: {config['host']}:{config['port']}/{config['database']}")
    print(f"Пользователь: {config['user']}")

    try:
        conn = psycopg2.connect(**config)
        print("✓ Подключение установлено успешно!")

        # Проверяем версию PostgreSQL
        with conn.cursor() as cur:
            cur.execute("SELECT version();")
            version = cur.fetchone()[0]
            print(f"✓ PostgreSQL версия: {version.split(',')[0]}")

        conn.close()
        return True
    except Exception as e:
        print(f"✗ Ошибка подключения: {e}")
        return False

def init_schema():
    """Создаёт таблицы из schema.sql"""
    config = get_db_config()

    try:
        # Читаем schema.sql
        with open('schema.sql', 'r', encoding='utf-8') as f:
            schema_sql = f.read()

        # Выполняем SQL
        conn = psycopg2.connect(**config)
        with conn.cursor() as cur:
            cur.execute(schema_sql)
        conn.commit()
        print("✓ Схема базы данных создана успешно!")
        conn.close()
        return True
    except FileNotFoundError:
        print("✗ Ошибка: файл schema.sql не найден")
        return False
    except Exception as e:
        print(f"✗ Ошибка создания схемы: {e}")
        return False

def load_seed_data():
    """Загружает начальные данные из seed.sql"""
    config = get_db_config()

    try:
        # Читаем seed.sql
        with open('seed.sql', 'r', encoding='utf-8') as f:
            seed_sql = f.read()

        # Выполняем SQL
        conn = psycopg2.connect(**config)
        with conn.cursor() as cur:
            cur.execute(seed_sql)
        conn.commit()
        print("✓ Начальные данные загружены успешно!")
        conn.close()
        return True
    except FileNotFoundError:
        print("✗ Ошибка: файл seed.sql не найден")
        return False
    except Exception as e:
        print(f"✗ Ошибка загрузки данных: {e}")
        return False

def show_stats():
    """Показывает статистику БД"""
    config = get_db_config()

    try:
        conn = psycopg2.connect(**config)
        with conn.cursor() as cur:
            # Считаем записи в таблицах
            tables = ['categories', 'locations', 'items', 'item_movements']
            print("\nСтатистика базы данных:")
            print("-" * 40)
            for table in tables:
                cur.execute(f"SELECT COUNT(*) FROM {table}")
                count = cur.fetchone()[0]
                print(f"  {table:20s}: {count:5d} записей")
        conn.close()
    except Exception as e:
        print(f"✗ Ошибка получения статистики: {e}")

def main():
    """Главная функция"""
    print("=" * 50)
    print("  Инициализация базы данных EasyWarehouse")
    print("=" * 50)
    print()

    # Проверяем подключение
    if not check_connection():
        print("\nНевозможно подключиться к базе данных.")
        print("Проверьте настройки в файле .env")
        sys.exit(1)

    print()

    # Спрашиваем, что делать
    if len(sys.argv) > 1:
        action = sys.argv[1]
    else:
        print("Команды:")
        print("  check  - проверить подключение (по умолчанию)")
        print("  init   - создать схему БД")
        print("  seed   - загрузить начальные данные")
        print("  all    - выполнить init + seed")
        print("  stats  - показать статистику")
        print()
        action = input("Выберите действие [check]: ").strip().lower() or 'check'

    if action == 'init':
        init_schema()
    elif action == 'seed':
        load_seed_data()
    elif action == 'all':
        if init_schema():
            load_seed_data()
    elif action == 'stats':
        show_stats()
    elif action == 'check':
        print("\nПодключение проверено. Используйте 'init' для создания таблиц.")
    else:
        print(f"✗ Неизвестная команда: {action}")
        sys.exit(1)

    print()
    print("Готово!")

if __name__ == '__main__':
    main()
