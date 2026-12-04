PRAGMA foreign_keys = ON;
BEGIN;

CREATE TABLE roles (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    role_id INTEGER NOT NULL REFERENCES roles(id),
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    patronymic TEXT NOT NULL,
    login TEXT NOT NULL UNIQUE CHECK (length(trim(login)) > 0)
) STRICT;

CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE subcategories (
    id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES categories(id),
    name TEXT NOT NULL,
    UNIQUE (category_id, name)
) STRICT;

CREATE TABLE suppliers (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    subcategory_id INTEGER NOT NULL REFERENCES subcategories(id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(id),
    sku TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    image_file TEXT,
    description TEXT NOT NULL,
    price_kopecks INTEGER NOT NULL CHECK (price_kopecks >= 0)
) STRICT;

CREATE TABLE materials (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE product_materials (
    product_id INTEGER NOT NULL REFERENCES products(id),
    material_id INTEGER NOT NULL REFERENCES materials(id),
    PRIMARY KEY (product_id, material_id)
) STRICT;

CREATE TABLE variants (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE stock_items (
    id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(id),
    variant_id INTEGER NOT NULL REFERENCES variants(id),
    quantity INTEGER NOT NULL CHECK (quantity >= 0),
    UNIQUE (product_id, variant_id)
) STRICT;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES users(id),
    order_number INTEGER NOT NULL UNIQUE,
    order_date TEXT NOT NULL CHECK (date(order_date, '+0 days') IS order_date)
) STRICT;

CREATE TABLE order_items (
    id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    stock_item_id INTEGER NOT NULL REFERENCES stock_items(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_kopecks INTEGER NOT NULL CHECK (unit_price_kopecks >= 0)
) STRICT;

CREATE INDEX orders_date_idx ON orders(order_date);
CREATE INDEX order_items_order_idx ON order_items(order_id);
CREATE INDEX order_items_stock_idx ON order_items(stock_item_id);

INSERT INTO "roles" VALUES(1,'Администратор');
INSERT INTO "roles" VALUES(2,'Менеджер');
INSERT INTO "roles" VALUES(3,'Авторизованный пользователь');

INSERT INTO "users" VALUES(1,1,'Белов','Максим','Андреевич','m.belov');
INSERT INTO "users" VALUES(2,1,'Смирнова','Алёна','Игоревна','a.smirnova');
INSERT INTO "users" VALUES(3,1,'Ушаков','Роман','Олегович','r.ushakov');
INSERT INTO "users" VALUES(4,1,'Громова','Тамара','Ильинична','t.gromova');
INSERT INTO "users" VALUES(5,2,'Носова','Ольга','Павловна','o.nosova');
INSERT INTO "users" VALUES(6,2,'Ефимов','Глеб','Петрович','g.efimov');
INSERT INTO "users" VALUES(7,2,'Кирсанов','Вадим','Ильич','v.kirsanov');
INSERT INTO "users" VALUES(8,2,'Миронова','Вера','Юрьевна','v.mironova');
INSERT INTO "users" VALUES(9,2,'Мазур','Лев','Антонович','l.mazur');
INSERT INTO "users" VALUES(10,2,'Синицына','Марина','Даниловна','m.sinitsyna');
INSERT INTO "users" VALUES(11,2,'Чернов','Андрей','Борисович','a.chernov');
INSERT INTO "users" VALUES(12,3,'Дроздова','Лидия','Викторовна','l.drozdova');
INSERT INTO "users" VALUES(13,3,'Сафонов','Павел','Григорьевич','p.safonov');
INSERT INTO "users" VALUES(14,3,'Тихонова','Анна','Дмитриевна','a.tikhonova');
INSERT INTO "users" VALUES(15,3,'Зимин','Олег','Романович','o.zimin');
INSERT INTO "users" VALUES(16,3,'Корнева','Инга','Олеговна','i.korneva');
INSERT INTO "users" VALUES(17,3,'Власов','Иван','Денисович','i.vlasov');
INSERT INTO "users" VALUES(18,3,'Горина','Ирина','Владимировна','i.gorina');
INSERT INTO "users" VALUES(19,3,'Давыдов','Артур','Витальевич','a.davydov');
INSERT INTO "users" VALUES(20,3,'Борисова','Нина','Сергеевна','n.borisova');

INSERT INTO "categories" VALUES(1,'Рюкзаки');
INSERT INTO "categories" VALUES(2,'Укрытия');
INSERT INTO "categories" VALUES(3,'Спальное снаряжение');

INSERT INTO "subcategories" VALUES(1,1,'Однодневные рюкзаки');
INSERT INTO "subcategories" VALUES(2,1,'Треккинговые рюкзаки');
INSERT INTO "subcategories" VALUES(3,2,'Палатки');
INSERT INTO "subcategories" VALUES(4,2,'Тенты');
INSERT INTO "subcategories" VALUES(5,3,'Спальные мешки');
INSERT INTO "subcategories" VALUES(6,3,'Коврики');

INSERT INTO "suppliers" VALUES(1,'Лесная артель');
INSERT INTO "suppliers" VALUES(2,'Речной берег');
INSERT INTO "suppliers" VALUES(3,'Земляника');
INSERT INTO "suppliers" VALUES(4,'Скальный двор');
INSERT INTO "suppliers" VALUES(5,'Белый склон');
INSERT INTO "suppliers" VALUES(6,'Вольный ветер');
INSERT INTO "suppliers" VALUES(7,'Северная нить');
INSERT INTO "suppliers" VALUES(8,'Тихий лагерь');

INSERT INTO "products" VALUES(1,1,1,'TR-001','Рюкзак «Мох»','TR-001.png','Компактный рюкзак с округлой молнией и мягкими лямками для коротких выходов.',349000);
INSERT INTO "products" VALUES(2,1,2,'TR-002','Рюкзак «Быстрина»','TR-002.png','Передняя эластичная шнуровка удерживает ветровку на переходе.',428000);
INSERT INTO "products" VALUES(3,1,3,'TR-003','Рюкзак «Листопад»','TR-003.png','Боковые карманы для фляг и передний карман с изогнутой молнией.',386000);
INSERT INTO "products" VALUES(4,1,1,'TR-004','Рюкзак «Черника»','TR-004.png','Вход в основное отделение сворачивается и фиксируется ремнём.',512000);
INSERT INTO "products" VALUES(5,1,2,'TR-005','Рюкзак «Зарница»','TR-005.png','Основное отделение открывается по периметру для удобной укладки вещей.',475000);
INSERT INTO "products" VALUES(6,2,4,'TR-006','Рюкзак «Перевал»','TR-006.png','Верхний клапан и фронтальный сетчатый карман для вещей в дороге.',888000);
INSERT INTO "products" VALUES(7,2,5,'TR-007','Рюкзак «Горизонт»','TR-007.png','Два объёмных боковых кармана и регулируемая спинка.',1249000);
INSERT INTO "products" VALUES(8,2,1,'TR-008','Рюкзак «Лесник»','TR-008.png','Сворачиваемая горловина защищает содержимое от брызг.',1098000);
INSERT INTO "products" VALUES(9,2,3,'TR-009','Рюкзак «Рассвет»','TR-009.png','Клапан регулируется по высоте, на поясном ремне предусмотрены карманы.',1376000);
INSERT INTO "products" VALUES(10,2,4,'TR-010','Рюкзак «Камень»','TR-010.png','Боковые стяжки фиксируют груз, широкий пояс распределяет нагрузку.',1485000);
INSERT INTO "products" VALUES(11,3,5,'TR-011','Палатка «Роща»','TR-011.png','Самонесущая полусфера с перекрёстными дугами и тамбуром.',1120000);
INSERT INTO "products" VALUES(12,3,6,'TR-012','Палатка «Песчаник»','TR-012.png','Туннельная конструкция на трёх дугах с торцевым входом.',1584000);
INSERT INTO "products" VALUES(13,3,4,'TR-013','Палатка «Седловина»','TR-013.png','Низкий купол с перекрёстными дугами и тамбуром для снаряжения.',2249000);
INSERT INTO "products" VALUES(14,3,7,'TR-014','Палатка «Уголёк»','TR-014.png','Двухслойная полусфера с боковым тамбуром.',1356000);
INSERT INTO "products" VALUES(15,3,8,'TR-015','Палатка «Слобода»','TR-015.png','Высокая кемпинговая палатка с почти вертикальными стенками.',2690000);
INSERT INTO "products" VALUES(16,3,5,'TR-016','Палатка «Ельник»','TR-016.png','Туннельная палатка с удлинённым передним тамбуром для рюкзаков.',1870000);
INSERT INTO "products" VALUES(17,4,6,'TR-017','Тент «Жнивьё»','TR-017.png','Прямоугольное полотнище для двускатной установки между опорами.',420000);
INSERT INTO "products" VALUES(18,4,8,'TR-018','Тент «Поляна»','TR-018.png','Шестиугольный тент с усиленными точками крепления растяжек.',568000);
INSERT INTO "products" VALUES(19,4,3,'TR-019','Тент «Терракота»','TR-019.png','Квадратный тент с центральной петлёй можно установить домиком.',648000);
INSERT INTO "products" VALUES(20,4,2,'TR-020','Тент «Стриж»','TR-020.png','Ромбовидное укрытие с двумя основными точками подвеса.',517000);
INSERT INTO "products" VALUES(21,4,8,'TR-021','Тент «Дюна»','TR-021.png','Широкий групповой навес на четырёх опорах.',982000);
INSERT INTO "products" VALUES(22,5,7,'TR-022','Спальник «Озеро»','TR-022.png','Кокон с капюшоном и поперечными секциями утеплителя.',768000);
INSERT INTO "products" VALUES(23,5,5,'TR-023','Спальник «Костёр»','TR-023.png','Тёплый кокон с диагональной стёжкой и планкой вдоль молнии.',895000);
INSERT INTO "products" VALUES(24,5,1,'TR-024','Спальник «Опушка»','TR-024.png','Прямоугольный мешок расстёгивается в одеяло.',593000);
INSERT INTO "products" VALUES(25,5,7,'TR-025','Спальник «Сумерки»','TR-025.png','Зауженный кокон с регулируемым капюшоном и мягкой подкладкой.',928000);
INSERT INTO "products" VALUES(26,5,3,'TR-026','Спальник «Морошка»','TR-026.png','Мешок-одеяло с боковой молнией и карманом для мелочей.',624000);
INSERT INTO "products" VALUES(27,6,1,'TR-027','Коврик «Лишайник»','TR-027.png','Ячеистый складной коврик собирается гармошкой.',189000);
INSERT INTO "products" VALUES(28,6,2,'TR-028','Коврик «Волна»','TR-028.png','Надувной прямоугольный коврик с поперечными камерами и клапаном.',497000);
INSERT INTO "products" VALUES(29,6,8,'TR-029','Коврик «Глина»','TR-029.png','Самонадувающийся коврик с округлыми углами и поворотным клапаном.',546000);
INSERT INTO "products" VALUES(30,6,6,'TR-030','Коврик «Олива»','TR-030.png','Гладкий пенополиэтиленовый коврик сворачивается в рулон.',132000);
INSERT INTO "products" VALUES(31,6,7,'TR-031','Коврик «Слива»',NULL,'Зауженный надувной коврик с продольными камерами.',648000);

INSERT INTO "materials" VALUES(1,'Полиэстер 420D');
INSERT INTO "materials" VALUES(2,'сетчатая подкладка');
INSERT INTO "materials" VALUES(3,'эластичный шнур');
INSERT INTO "materials" VALUES(4,'Нейлон 210D рипстоп');
INSERT INTO "materials" VALUES(5,'Полиэстер 450D');
INSERT INTO "materials" VALUES(6,'сетка');
INSERT INTO "materials" VALUES(7,'Полиэстер с полиуретановой пропиткой');
INSERT INTO "materials" VALUES(8,'полиэстер');
INSERT INTO "materials" VALUES(9,'Нейлон 330D');
INSERT INTO "materials" VALUES(10,'Нейлон 420D');
INSERT INTO "materials" VALUES(11,'Полиэстер 600D');
INSERT INTO "materials" VALUES(12,'алюминиевые латы');
INSERT INTO "materials" VALUES(13,'Нейлон рипстоп 420D');
INSERT INTO "materials" VALUES(14,'Нейлон 500D');
INSERT INTO "materials" VALUES(15,'вспененный полиэтилен');
INSERT INTO "materials" VALUES(16,'Полиэстер 68D');
INSERT INTO "materials" VALUES(17,'дуги из алюминия');
INSERT INTO "materials" VALUES(18,'Полиэстер 75D');
INSERT INTO "materials" VALUES(19,'дуги из дюралюминия');
INSERT INTO "materials" VALUES(20,'Силиконизированный нейлон');
INSERT INTO "materials" VALUES(21,'алюминий');
INSERT INTO "materials" VALUES(22,'Полиэстер 190T');
INSERT INTO "materials" VALUES(23,'стальной каркас');
INSERT INTO "materials" VALUES(24,'Нейлон 70D с пропиткой');
INSERT INTO "materials" VALUES(25,'Полиэстер рипстоп');
INSERT INTO "materials" VALUES(26,'полиуретановое покрытие');
INSERT INTO "materials" VALUES(27,'Нейлон 70D');
INSERT INTO "materials" VALUES(28,'стропа');
INSERT INTO "materials" VALUES(29,'Полиэстер 210T с пропиткой');
INSERT INTO "materials" VALUES(30,'Силиконизированный нейлон 40D');
INSERT INTO "materials" VALUES(31,'Полиэстер 300D');
INSERT INTO "materials" VALUES(32,'стальные стойки');
INSERT INTO "materials" VALUES(33,'Нейлон 40D');
INSERT INTO "materials" VALUES(34,'полиэфирное волокно');
INSERT INTO "materials" VALUES(35,'синтетический пух');
INSERT INTO "materials" VALUES(36,'полая синтетическая нить');
INSERT INTO "materials" VALUES(37,'Нейлон 30D');
INSERT INTO "materials" VALUES(38,'микроволокно');
INSERT INTO "materials" VALUES(39,'Полиэстер 210T');
INSERT INTO "materials" VALUES(40,'холлофайбер');
INSERT INTO "materials" VALUES(41,'термополиуретан');
INSERT INTO "materials" VALUES(42,'Полиэстер 75D, открытоячеистая пена');
INSERT INTO "materials" VALUES(43,'Двухслойный вспененный полиэтилен');

INSERT INTO "product_materials" VALUES(1,1);
INSERT INTO "product_materials" VALUES(1,2);
INSERT INTO "product_materials" VALUES(2,3);
INSERT INTO "product_materials" VALUES(2,4);
INSERT INTO "product_materials" VALUES(3,5);
INSERT INTO "product_materials" VALUES(3,6);
INSERT INTO "product_materials" VALUES(4,7);
INSERT INTO "product_materials" VALUES(5,8);
INSERT INTO "product_materials" VALUES(5,9);
INSERT INTO "product_materials" VALUES(6,10);
INSERT INTO "product_materials" VALUES(6,6);
INSERT INTO "product_materials" VALUES(7,11);
INSERT INTO "product_materials" VALUES(7,12);
INSERT INTO "product_materials" VALUES(8,13);
INSERT INTO "product_materials" VALUES(9,14);
INSERT INTO "product_materials" VALUES(9,15);
INSERT INTO "product_materials" VALUES(10,11);
INSERT INTO "product_materials" VALUES(10,12);
INSERT INTO "product_materials" VALUES(11,16);
INSERT INTO "product_materials" VALUES(11,17);
INSERT INTO "product_materials" VALUES(12,18);
INSERT INTO "product_materials" VALUES(12,19);
INSERT INTO "product_materials" VALUES(13,20);
INSERT INTO "product_materials" VALUES(13,21);
INSERT INTO "product_materials" VALUES(14,18);
INSERT INTO "product_materials" VALUES(14,21);
INSERT INTO "product_materials" VALUES(15,22);
INSERT INTO "product_materials" VALUES(15,23);
INSERT INTO "product_materials" VALUES(16,24);
INSERT INTO "product_materials" VALUES(16,21);
INSERT INTO "product_materials" VALUES(17,25);
INSERT INTO "product_materials" VALUES(17,26);
INSERT INTO "product_materials" VALUES(18,27);
INSERT INTO "product_materials" VALUES(18,28);
INSERT INTO "product_materials" VALUES(19,29);
INSERT INTO "product_materials" VALUES(20,30);
INSERT INTO "product_materials" VALUES(21,31);
INSERT INTO "product_materials" VALUES(21,32);
INSERT INTO "product_materials" VALUES(22,33);
INSERT INTO "product_materials" VALUES(22,34);
INSERT INTO "product_materials" VALUES(23,25);
INSERT INTO "product_materials" VALUES(23,35);
INSERT INTO "product_materials" VALUES(24,22);
INSERT INTO "product_materials" VALUES(24,36);
INSERT INTO "product_materials" VALUES(25,37);
INSERT INTO "product_materials" VALUES(25,38);
INSERT INTO "product_materials" VALUES(26,39);
INSERT INTO "product_materials" VALUES(26,40);
INSERT INTO "product_materials" VALUES(27,15);
INSERT INTO "product_materials" VALUES(28,33);
INSERT INTO "product_materials" VALUES(28,41);
INSERT INTO "product_materials" VALUES(29,42);
INSERT INTO "product_materials" VALUES(30,43);
INSERT INTO "product_materials" VALUES(31,41);
INSERT INTO "product_materials" VALUES(31,37);

INSERT INTO "variants" VALUES(1,'12 л');
INSERT INTO "variants" VALUES(2,'15 л');
INSERT INTO "variants" VALUES(3,'20 л');
INSERT INTO "variants" VALUES(4,'25 л');
INSERT INTO "variants" VALUES(5,'18 л');
INSERT INTO "variants" VALUES(6,'22 л');
INSERT INTO "variants" VALUES(7,'28 л');
INSERT INTO "variants" VALUES(8,'30 л');
INSERT INTO "variants" VALUES(9,'35 л');
INSERT INTO "variants" VALUES(10,'40 л');
INSERT INTO "variants" VALUES(11,'45 л');
INSERT INTO "variants" VALUES(12,'50 л');
INSERT INTO "variants" VALUES(13,'60 л');
INSERT INTO "variants" VALUES(14,'70 л');
INSERT INTO "variants" VALUES(15,'80 л');
INSERT INTO "variants" VALUES(16,'95 л');
INSERT INTO "variants" VALUES(17,'1 место');
INSERT INTO "variants" VALUES(18,'2 места');
INSERT INTO "variants" VALUES(19,'3 места');
INSERT INTO "variants" VALUES(20,'4 места');
INSERT INTO "variants" VALUES(21,'5 мест');
INSERT INTO "variants" VALUES(22,'6 мест');
INSERT INTO "variants" VALUES(23,'8 мест');
INSERT INTO "variants" VALUES(24,'10 мест');
INSERT INTO "variants" VALUES(25,'160 см');
INSERT INTO "variants" VALUES(26,'175 см');
INSERT INTO "variants" VALUES(27,'190 см');
INSERT INTO "variants" VALUES(28,'170 см');
INSERT INTO "variants" VALUES(29,'185 см');
INSERT INTO "variants" VALUES(30,'200 см');
INSERT INTO "variants" VALUES(31,'150 см');
INSERT INTO "variants" VALUES(32,'165 см');
INSERT INTO "variants" VALUES(33,'180 см');
INSERT INTO "variants" VALUES(34,'195 см');
INSERT INTO "variants" VALUES(35,'210 см');

INSERT INTO "stock_items" VALUES(1,1,1,0);
INSERT INTO "stock_items" VALUES(2,1,2,0);
INSERT INTO "stock_items" VALUES(3,1,3,0);
INSERT INTO "stock_items" VALUES(4,2,2,0);
INSERT INTO "stock_items" VALUES(5,2,3,1);
INSERT INTO "stock_items" VALUES(6,2,4,2);
INSERT INTO "stock_items" VALUES(7,3,5,0);
INSERT INTO "stock_items" VALUES(8,3,6,2);
INSERT INTO "stock_items" VALUES(9,3,7,1);
INSERT INTO "stock_items" VALUES(10,4,3,1);
INSERT INTO "stock_items" VALUES(11,4,4,1);
INSERT INTO "stock_items" VALUES(12,4,8,2);
INSERT INTO "stock_items" VALUES(13,5,6,1);
INSERT INTO "stock_items" VALUES(14,5,7,2);
INSERT INTO "stock_items" VALUES(15,5,8,2);
INSERT INTO "stock_items" VALUES(16,6,9,1);
INSERT INTO "stock_items" VALUES(17,6,10,2);
INSERT INTO "stock_items" VALUES(18,6,11,3);
INSERT INTO "stock_items" VALUES(19,7,12,5);
INSERT INTO "stock_items" VALUES(20,7,13,4);
INSERT INTO "stock_items" VALUES(21,7,14,2);
INSERT INTO "stock_items" VALUES(22,8,10,2);
INSERT INTO "stock_items" VALUES(23,8,12,1);
INSERT INTO "stock_items" VALUES(24,8,13,8);
INSERT INTO "stock_items" VALUES(25,9,13,3);
INSERT INTO "stock_items" VALUES(26,9,14,9);
INSERT INTO "stock_items" VALUES(27,9,15,5);
INSERT INTO "stock_items" VALUES(28,10,14,4);
INSERT INTO "stock_items" VALUES(29,10,15,7);
INSERT INTO "stock_items" VALUES(30,10,16,8);
INSERT INTO "stock_items" VALUES(31,11,17,2);
INSERT INTO "stock_items" VALUES(32,11,18,4);
INSERT INTO "stock_items" VALUES(33,11,19,6);
INSERT INTO "stock_items" VALUES(34,12,18,0);
INSERT INTO "stock_items" VALUES(35,12,19,1);
INSERT INTO "stock_items" VALUES(36,12,20,0);
INSERT INTO "stock_items" VALUES(37,13,17,8);
INSERT INTO "stock_items" VALUES(38,13,18,6);
INSERT INTO "stock_items" VALUES(39,13,19,5);
INSERT INTO "stock_items" VALUES(40,14,18,3);
INSERT INTO "stock_items" VALUES(41,14,19,1);
INSERT INTO "stock_items" VALUES(42,14,20,2);
INSERT INTO "stock_items" VALUES(43,15,20,1);
INSERT INTO "stock_items" VALUES(44,15,21,3);
INSERT INTO "stock_items" VALUES(45,15,22,2);
INSERT INTO "stock_items" VALUES(46,16,18,12);
INSERT INTO "stock_items" VALUES(47,16,19,2);
INSERT INTO "stock_items" VALUES(48,16,20,1);
INSERT INTO "stock_items" VALUES(49,17,18,4);
INSERT INTO "stock_items" VALUES(50,17,20,2);
INSERT INTO "stock_items" VALUES(51,17,22,7);
INSERT INTO "stock_items" VALUES(52,18,20,0);
INSERT INTO "stock_items" VALUES(53,18,22,2);
INSERT INTO "stock_items" VALUES(54,18,23,0);
INSERT INTO "stock_items" VALUES(55,19,20,4);
INSERT INTO "stock_items" VALUES(56,19,22,1);
INSERT INTO "stock_items" VALUES(57,19,23,7);
INSERT INTO "stock_items" VALUES(58,20,17,2);
INSERT INTO "stock_items" VALUES(59,20,18,0);
INSERT INTO "stock_items" VALUES(60,20,19,4);
INSERT INTO "stock_items" VALUES(61,21,22,1);
INSERT INTO "stock_items" VALUES(62,21,23,4);
INSERT INTO "stock_items" VALUES(63,21,24,3);
INSERT INTO "stock_items" VALUES(64,22,25,4);
INSERT INTO "stock_items" VALUES(65,22,26,5);
INSERT INTO "stock_items" VALUES(66,22,27,3);
INSERT INTO "stock_items" VALUES(67,23,28,0);
INSERT INTO "stock_items" VALUES(68,23,29,1);
INSERT INTO "stock_items" VALUES(69,23,30,3);
INSERT INTO "stock_items" VALUES(70,24,31,10);
INSERT INTO "stock_items" VALUES(71,24,32,6);
INSERT INTO "stock_items" VALUES(72,24,33,2);
INSERT INTO "stock_items" VALUES(73,25,26,1);
INSERT INTO "stock_items" VALUES(74,25,34,7);
INSERT INTO "stock_items" VALUES(75,25,35,5);
INSERT INTO "stock_items" VALUES(76,26,33,2);
INSERT INTO "stock_items" VALUES(77,26,30,1);
INSERT INTO "stock_items" VALUES(78,26,35,0);
INSERT INTO "stock_items" VALUES(79,27,25,4);
INSERT INTO "stock_items" VALUES(80,27,33,6);
INSERT INTO "stock_items" VALUES(81,27,30,2);
INSERT INTO "stock_items" VALUES(82,28,32,3);
INSERT INTO "stock_items" VALUES(83,28,29,6);
INSERT INTO "stock_items" VALUES(84,28,30,2);
INSERT INTO "stock_items" VALUES(85,29,28,2);
INSERT INTO "stock_items" VALUES(86,29,27,8);
INSERT INTO "stock_items" VALUES(87,29,35,7);
INSERT INTO "stock_items" VALUES(88,30,31,2);
INSERT INTO "stock_items" VALUES(89,30,26,9);
INSERT INTO "stock_items" VALUES(90,30,34,5);
INSERT INTO "stock_items" VALUES(91,31,33,3);
INSERT INTO "stock_items" VALUES(92,31,30,7);

INSERT INTO "orders" VALUES(1,12,7001,'2027-04-12');
INSERT INTO "orders" VALUES(2,13,7002,'2027-04-30');
INSERT INTO "orders" VALUES(3,14,7003,'2027-05-01');
INSERT INTO "orders" VALUES(4,15,7004,'2027-05-04');
INSERT INTO "orders" VALUES(5,16,7005,'2027-05-10');
INSERT INTO "orders" VALUES(6,17,7006,'2027-05-16');
INSERT INTO "orders" VALUES(7,18,7007,'2027-05-24');
INSERT INTO "orders" VALUES(8,19,7008,'2027-05-31');
INSERT INTO "orders" VALUES(9,20,7009,'2027-06-01');
INSERT INTO "orders" VALUES(10,12,7010,'2027-06-01');

INSERT INTO "order_items" VALUES(1,1,1,1,349000);
INSERT INTO "order_items" VALUES(2,1,32,2,1120000);
INSERT INTO "order_items" VALUES(3,1,81,1,189000);
INSERT INTO "order_items" VALUES(4,2,8,2,386000);
INSERT INTO "order_items" VALUES(5,2,54,1,568000);
INSERT INTO "order_items" VALUES(6,2,70,1,593000);
INSERT INTO "order_items" VALUES(7,3,6,1,428000);
INSERT INTO "order_items" VALUES(8,3,16,1,888000);
INSERT INTO "order_items" VALUES(9,3,38,2,2249000);
INSERT INTO "order_items" VALUES(10,4,10,1,512000);
INSERT INTO "order_items" VALUES(11,4,29,2,1485000);
INSERT INTO "order_items" VALUES(12,4,69,1,895000);
INSERT INTO "order_items" VALUES(13,5,32,2,1120000);
INSERT INTO "order_items" VALUES(14,5,42,1,1356000);
INSERT INTO "order_items" VALUES(15,5,49,1,420000);
INSERT INTO "order_items" VALUES(16,6,21,1,1249000);
INSERT INTO "order_items" VALUES(17,6,43,1,2690000);
INSERT INTO "order_items" VALUES(18,6,65,2,768000);
INSERT INTO "order_items" VALUES(19,7,25,1,1376000);
INSERT INTO "order_items" VALUES(20,7,56,2,648000);
INSERT INTO "order_items" VALUES(21,7,84,1,497000);
INSERT INTO "order_items" VALUES(22,8,17,2,888000);
INSERT INTO "order_items" VALUES(23,8,63,1,982000);
INSERT INTO "order_items" VALUES(24,8,73,1,928000);
INSERT INTO "order_items" VALUES(25,9,15,1,356250);
INSERT INTO "order_items" VALUES(26,9,34,1,1188000);
INSERT INTO "order_items" VALUES(27,9,89,2,99000);
INSERT INTO "order_items" VALUES(28,10,22,1,823500);
INSERT INTO "order_items" VALUES(29,10,59,2,387750);
INSERT INTO "order_items" VALUES(30,10,78,1,468000);

COMMIT;
