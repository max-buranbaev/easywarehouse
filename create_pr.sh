#!/bin/bash
# Скрипт для создания ветки master и PR

set -e

echo "Создание ветки master и Pull Request"
echo "======================================"
echo ""

# Получаем URL репозитория
REPO_URL=$(git remote get-url origin)
echo "Репозиторий: $REPO_URL"
echo ""

# Создаём ветку master из текущей ветки
echo "1. Создание ветки master..."
git checkout -b master 2>/dev/null || git checkout master
git push -u origin master

echo "✓ Ветка master создана и запушена"
echo ""

# Возвращаемся на feature ветку
FEATURE_BRANCH="claude/database-connection-setup-011CUxPb2hcm3qURLQUGAqRw"
echo "2. Возврат на ветку $FEATURE_BRANCH..."
git checkout $FEATURE_BRANCH

echo "✓ Готово"
echo ""

# Создаём PR через gh CLI
echo "3. Создание Pull Request..."
gh pr create \
  --base master \
  --title "Initial database setup for EasyWarehouse" \
  --body "## Summary
- Complete PostgreSQL schema for personal warehouse management
- Tables for items, categories, locations (with hierarchy support), and movement history
- Support for part numbers and quantity tracking
- Python initialization script with connection check and data seeding
- Example seed data with categories and locations
- Comprehensive README with SQL query examples

## Features
- **Categories**: Organize items by type (Electronics, Auto parts, Tools, etc.)
- **Locations**: Hierarchical storage locations (Garage → Shelf 1, Shelf 2, etc.)
- **Items**: Track items with part numbers, quantities, descriptions, and minimum stock levels
- **Movement History**: Track item movements between locations

## Test plan
- [ ] Clone repository
- [ ] Install dependencies: \`pip install -r requirements.txt\`
- [ ] Check database connection: \`python init_db.py check\`
- [ ] Initialize schema: \`python init_db.py init\`
- [ ] Load seed data: \`python init_db.py seed\`
- [ ] Verify tables created: \`python init_db.py stats\`"

echo ""
echo "✓ Pull Request создан!"
echo ""
echo "Или создайте PR вручную через GitHub интерфейс:"
echo "https://github.com/[ваш-username]/easywarehouse/compare/master...claude/database-connection-setup-011CUxPb2hcm3qURLQUGAqRw"
