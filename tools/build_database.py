#!/usr/bin/env python3
"""Переносит данные из предоставленной Shop.db в рабочую схему SQLite."""

import argparse
from contextlib import closing
from datetime import datetime
from decimal import Decimal
from pathlib import Path
import sqlite3
from tempfile import TemporaryDirectory


DATABASE_DIR = Path(__file__).resolve().parents[1] / 'database'

IMPORT_SQL = """
INSERT INTO roles SELECT RoleID, Role FROM source.Roles;
INSERT INTO users SELECT UserID, RoleID, Surname, Name, Otchestvo, Login FROM source.Users;
INSERT INTO categories SELECT CategoryID, Category FROM source.Categories;
INSERT INTO subcategories
SELECT SubcategoryID, ProductCategories.CategoryID, Subcategory
FROM source.Subcategories
LEFT JOIN (SELECT DISTINCT SubcategoryID, CategoryID FROM source.Products) AS ProductCategories
USING (SubcategoryID);
INSERT INTO suppliers SELECT SupplierID, Supplier FROM source.Suppliers;
INSERT INTO products
SELECT ProductID, SubcategoryID, SupplierID, Article, ProductName,
       NULLIF(trim(Photo), ''), Discription, kopecks(Price)
FROM source.Products;
INSERT INTO materials SELECT MaterialID, Materials FROM source.Materials;
INSERT INTO product_materials SELECT ProductID, MaterialID FROM source.ProductMaterials;
INSERT INTO variants SELECT IspolnenieID, Ispolnenie FROM source.Variants;
INSERT INTO stock_items
SELECT rowid, ProductID, IspolnenieID, InStock FROM source.StockItems;
INSERT INTO orders
SELECT OrderID, OrderDetails.UserID, OrderNumber, order_date_iso(OrderDetails.OrderData)
FROM source.OrderNumbers
LEFT JOIN (SELECT DISTINCT OrderID, UserID, OrderData FROM source.Orders) AS OrderDetails
USING (OrderID);
INSERT INTO order_items
SELECT source.Orders.rowid, OrderID, stock_items.id, Kolichestvo, kopecks(PriceForOne)
FROM source.Orders
LEFT JOIN stock_items ON product_id = ProductID AND variant_id = IspolnenieID;
"""


def kopecks(value: str) -> int:
    normalized = ''.join(value.split()).replace(',', '.')
    amount = Decimal(normalized) * 100
    if not amount.is_finite() or amount != amount.to_integral_value():
        raise ValueError(f'Некорректная денежная сумма: {value!r}')
    return int(amount)


def order_date_iso(value: str) -> str:
    return datetime.strptime(value, '%d.%m.%Y').date().isoformat()


def validate_source(conn: sqlite3.Connection) -> None:
    checks = {
        'производители остатков': '''
            SELECT 1 FROM source.StockItems AS s
            JOIN source.Products AS p USING (ProductID)
            WHERE s.SupplierID IS NOT p.SupplierID
        ''',
        'производители и категории заказанных товаров': '''
            SELECT 1 FROM source.Orders AS o
            JOIN source.Products AS p USING (ProductID)
            WHERE o.SupplierID IS NOT p.SupplierID OR o.CategoryID IS NOT p.CategoryID
        ''',
    }
    for description, query in checks.items():
        if conn.execute(query).fetchone():
            raise ValueError(f'В исходной базе расходятся {description}.')
    if conn.execute('PRAGMA source.foreign_key_check').fetchone():
        raise ValueError('В исходной базе есть нарушенные внешние ключи.')


def export_sql(conn: sqlite3.Connection, schema: str) -> str:
    tables = conn.execute('''
        SELECT name FROM sqlite_schema WHERE type = 'table' ORDER BY rowid
    ''').fetchall()
    inserts = {f'INSERT INTO "{name}" ': [] for (name,) in tables}
    for statement in conn.iterdump():
        if statement.startswith('INSERT INTO '):
            prefix, _, _ = statement.partition(' VALUES(')
            inserts[prefix + ' '].append(statement)
    data = '\n\n'.join('\n'.join(rows) for rows in inserts.values() if rows)
    return f'PRAGMA foreign_keys = ON;\nBEGIN;\n\n{schema.rstrip()}\n\n{data}\n\nCOMMIT;\n'


def build_database(source: Path, output: Path, dump: Path) -> None:
    if len({source.resolve(), output.resolve(), dump.resolve()}) != 3:
        raise ValueError('Укажите три разных пути для исходной базы, рабочей базы и SQL.')
    schema = (DATABASE_DIR / 'schema.sql').read_text(encoding='utf-8')
    with TemporaryDirectory(dir=output.parent) as tmp:
        db_path = Path(tmp) / output.name
        with closing(sqlite3.connect(db_path, uri=True)) as conn:
            conn.execute('PRAGMA foreign_keys = ON')
            conn.execute('ATTACH DATABASE ? AS source', (source.resolve().as_uri() + '?mode=ro',))
            conn.create_function('kopecks', 1, kopecks, deterministic=True)
            conn.create_function('order_date_iso', 1, order_date_iso, deterministic=True)
            validate_source(conn)
            conn.executescript(f'BEGIN;\n{schema}\n{IMPORT_SQL}\nCOMMIT;')
            if conn.execute('PRAGMA foreign_key_check').fetchone():
                raise ValueError('В построенной базе есть нарушенные внешние ключи.')
            dump.write_text(export_sql(conn, schema), encoding='utf-8')
        db_path.replace(output)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=DATABASE_DIR / 'source' / 'Shop.db')
    parser.add_argument('--output', type=Path, default=DATABASE_DIR / 'Shop.db')
    parser.add_argument('--dump', type=Path, default=DATABASE_DIR / 'shop.sql')
    args = parser.parse_args()
    try:
        build_database(args.source, args.output, args.dump)
    except (OSError, sqlite3.Error, ValueError) as error:
        parser.exit(1, f'Не удалось подготовить базу: {error}\n')


if __name__ == '__main__':
    main()
