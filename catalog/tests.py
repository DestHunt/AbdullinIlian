import sqlite3
from contextlib import closing
from dataclasses import replace
from datetime import date
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

from django.conf import settings
from django.test import SimpleTestCase

from .data import Product, load_products


class CatalogTest(SimpleTestCase):
    def test_catalog_lists_stock_discount_and_placeholder(self):
        database = settings.BASE_DIR / 'database' / 'Shop.db'
        with self.settings(CATALOG_DATABASE=database, CATALOG_REFERENCE_DATE=date(2027, 6, 1)):
            response = self.client.get('/')
        self.assertEqual(response.status_code, 200)
        products = {product.sku: product for product in response.context['products']}
        self.assertEqual(len(products), 31)
        self.assertEqual(sum(product.discounted for product in products.values()), 14)
        self.assertEqual(sum(product.low_stock for product in products.values()), 6)
        self.assertEqual(products['TR-001'].price, '2\u00a0617,50\u00a0₽')
        self.assertEqual(products['TR-002'].quantity, 3)
        self.assertEqual(products['TR-002'].price, '4\u00a0280,00\u00a0₽')
        self.assertEqual(products['TR-005'].availability, 'мало')
        self.assertEqual(products['TR-006'].availability, 'много')
        self.assertEqual(products['TR-031'].image_path, 'catalog/picture.png')
        self.assertContains(response, '/static/catalog/logo.png')
        self.assertContains(response, '/static/catalog/app.ico')
        self.assertContains(response, '/static/catalog/picture.png')

    def test_cent_rounding_and_unknown_image(self):
        product = Product('T-001', 'Товар', 'missing.png', 'Категория', 'Цех', 'Хлопок', 102, 4, True)
        self.assertEqual(product.price, '0,77\u00a0₽')
        self.assertFalse(product.low_stock)
        self.assertEqual(product.image_path, 'catalog/picture.png')
        self.assertEqual(replace(product, discounted=False).price, '1,02\u00a0₽')

    def test_discount_uses_entire_previous_month_across_year_boundary(self):
        with TemporaryDirectory() as path:
            database = Path(path) / 'test.db'
            with closing(sqlite3.connect(database)) as conn:
                sql = (settings.BASE_DIR / 'database' / 'shop.sql').read_text(encoding='utf-8')
                conn.executescript(sql)
                conn.execute('DELETE FROM orders')
                for order_id, sku, order_date in (
                    (1, 'TR-001', '2027-11-30'),
                    (2, 'TR-002', '2027-12-01'),
                    (3, 'TR-003', '2027-12-31'),
                    (4, 'TR-004', '2028-01-01'),
                ):
                    conn.execute('INSERT INTO orders VALUES (?, 1, ?, ?)', (order_id, order_id, order_date))
                    conn.execute('''
                        INSERT INTO order_items (order_id, stock_item_id, quantity, unit_price_kopecks)
                        SELECT ?, stock_items.id, 1, products.price_kopecks
                        FROM stock_items JOIN products ON products.id = stock_items.product_id
                        WHERE products.sku = ? LIMIT 1
                    ''', (order_id, sku))
                conn.commit()
            products = load_products(database, date(2028, 1, 21))
        without_discount = [product.sku for product in products if not product.discounted]
        self.assertEqual(without_discount, ['TR-002', 'TR-003'])

    def test_missing_database_shows_error_without_creating_file(self):
        with TemporaryDirectory() as path:
            database = Path(path) / 'absent.db'
            with self.settings(CATALOG_DATABASE=database), patch('catalog.views.logger.exception'):
                response = self.client.get('/')
            self.assertFalse(database.exists())
        self.assertContains(response, 'Каталог временно недоступен', status_code=503)
