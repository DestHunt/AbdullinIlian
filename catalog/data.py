import sqlite3
from contextlib import closing
from dataclasses import dataclass
from datetime import date, timedelta
from pathlib import Path


CATALOG_SQL = '''
WITH stock AS (
    SELECT product_id, SUM(quantity) AS quantity
    FROM stock_items
    GROUP BY product_id
), recent_orders AS (
    SELECT DISTINCT stock_items.product_id
    FROM orders
    JOIN order_items ON order_items.order_id = orders.id
    JOIN stock_items ON stock_items.id = order_items.stock_item_id
    WHERE orders.order_date >= ? AND orders.order_date < ?
), composition AS (
    SELECT product_id, GROUP_CONCAT(name, ', ') AS materials
    FROM (
        SELECT product_materials.product_id, materials.name
        FROM product_materials
        JOIN materials ON materials.id = product_materials.material_id
        ORDER BY product_materials.product_id, product_materials.material_id
    )
    GROUP BY product_id
)
SELECT p.sku, p.name, p.image_file, categories.name, suppliers.name,
       COALESCE(composition.materials, 'Не указан'), p.price_kopecks,
       COALESCE(stock.quantity, 0), recent_orders.product_id IS NULL
FROM products AS p
JOIN subcategories ON subcategories.id = p.subcategory_id
JOIN categories ON categories.id = subcategories.category_id
JOIN suppliers ON suppliers.id = p.supplier_id
LEFT JOIN stock ON stock.product_id = p.id
LEFT JOIN recent_orders ON recent_orders.product_id = p.id
LEFT JOIN composition ON composition.product_id = p.id
ORDER BY p.sku
'''


def format_price(amount: int) -> str:
    rubles, kopecks = divmod(amount, 100)
    grouped = f'{rubles:,}'.replace(',', '\N{NO-BREAK SPACE}')
    return f'{grouped},{kopecks:02d}\N{NO-BREAK SPACE}₽'


@dataclass(frozen=True, slots=True)
class Product:
    sku: str
    name: str
    image_file: str | None
    category: str
    supplier: str
    materials: str
    base_price_kopecks: int
    quantity: int
    discounted: bool

    @property
    def price(self) -> str:
        price_kopecks = self.base_price_kopecks
        if self.discounted:
            # Полкопейки округляем вверх.
            price_kopecks = (price_kopecks * 75 + 50) // 100
        return format_price(price_kopecks)

    @property
    def base_price(self) -> str:
        return format_price(self.base_price_kopecks)

    @property
    def low_stock(self) -> bool:
        return self.quantity <= 3

    @property
    def availability(self) -> str:
        return 'много' if self.quantity > 5 else 'мало'

    @property
    def image_path(self) -> str:
        if self.image_file and Path(self.image_file).name == self.image_file:
            static_root = Path(__file__).resolve().parent / 'static' / 'catalog'
            if (static_root / 'Images' / self.image_file).is_file():
                return f'catalog/Images/{self.image_file}'
        return 'catalog/picture.png'


def load_products(database: Path, reference_date: date) -> list[Product]:
    month_start = reference_date.replace(day=1)
    previous_month = (month_start - timedelta(days=1)).replace(day=1)
    db_uri = database.resolve().as_uri() + '?mode=ro'
    with closing(sqlite3.connect(db_uri, uri=True)) as conn:
        rows = conn.execute(CATALOG_SQL, (previous_month.isoformat(), month_start.isoformat()))
        return [Product(*row) for row in rows]
