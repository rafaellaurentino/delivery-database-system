-- In this SQL file, write (and comment!) the schema of your database, including the CREATE TABLE, CREATE INDEX, CREATE VIEW, etc. statements that compose it
--THIS IS THE USER TABLES WHERE IT STORES ALL THE USERS INFORMATIONS
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    -- THERE´S ALSO A DIFFERENT TYPE FOR AUTOINCREMENT DATA TYPE, THAT IS, BIGSERIAL. IT IS USED FOR STORING DATA UP TO 9 QUINTILHÕES,
    first_name VARCHAR(10) NOT NULL,
    last_name VARCHAR(30) NOT NULL,
    username VARCHAR(20) UNIQUE NOT NULL,
    -- EVERY USERNAME HAS TO BE UNIQUE, IN THAT WAY WE CAN SPEED UP OUR QUERY WITH INDEXES.
    created_account DATE NOT NULL,
    last_time_logged DATE NOT NULL,
    --I ADDED THOSE TWO COLUMNS CAUSE SOMEONE MIGHT WANT TO KNOW WHEN THE USER CREATED THEIR ACCOUNT AND THEIR LAST TIME LOGGED IN TO ANAYLIZE ANY PATTERNS
    password VARCHAR(255) NOT NULL,
    -- PASSWORDS ARE NEVER STORED AS PLAIN TEXT, AS THE COURSE EXPLAINED, THEY ARE HASHED INTO A LONG CHAIN OF CHARACTERS. I ALSO COULD USE THE TEXT DATATYPE
    age INTEGER NOT NULL,
    account VARCHAR(50) NOT NULL,
    state VARCHAR(20) NOT NULL,
    city VARCHAR(25) NOT NULL,
    address VARCHAR(100) NOT NULL
);
CREATE INDEX idx_users_state_city ON users (state, city);
-- I DECIDED USE A COMPOSE INDEX OVER A INDIVIDUAL INDEX TYPE ´CAUSE USUALLY SOMEONE WANTS TO FIND NO ONLY THE USERNAME BUT ALSO WHERE THEY ARE FROM FOR LIKE WHAT´S THE MOST CITY WITH MORE ORDERS
-- THE RESTAURANT TABLE TO STORE ALL THE RESTAURANTS
CREATE TABLE restaurants (
    id SERIAL PRIMARY KEY,
    restaurant_name VARCHAR(100) NOT NULL,
    state VARCHAR(20) NOT NULL,
    city VARCHAR(25) NOT NULL,
    address VARCHAR(100) NOT NULL
);
CREATE INDEX idx_restaurant_name_state_city ON restaurants (restaurant_name, state, city);
-- THE SAME APPLIES FOR THIS ONE
-- THE DRIVER TABLE
CREATE TABLE drivers (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(10) NOT NULL,
    last_name VARCHAR(30) NOT NULL,
    username VARCHAR(20) UNIQUE NOT NULL,
    created_account DATE NOT NULL,
    last_time_logged DATE NOT NULL,
    password VARCHAR(255) NOT NULL,
    state VARCHAR(20) NOT NULL,
    city VARCHAR(20) NOT NULL
);
-- HERE WE CREATED A ENUM TYPE FOR STORING ALL THE FOOD TYPE POSSIBILITIES
CREATE TYPE food_category AS ENUM (
    -- Main Meals & Cuisines
    'Burgers',
    'Pizza',
    'Sushi',
    'Chinese',
    'Italian',
    'Mexican',
    'Brazilian',
    'Healthy',
    'Vegetarian',
    'Steakhouse',
    'Sandwiches',
    'Pastry',
    -- Snacks & Sides
    'French Fries',
    'Appetizers',
    'Dessert',
    'Ice Cream',
    -- Drinks
    'Soda',
    'Juice',
    'Alcoholic Drinks',
    'Coffee & Tea',
    'Water'
);
CREATE INDEX idx_drivers_state_city ON drivers (state, city);
CREATE TABLE items (
    id SERIAL PRIMARY KEY,
    restaurant_id INTEGER,
    category food_category NOT NULL,
    item VARCHAR(20) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY(restaurant_id) REFERENCES restaurants(id)
);
CREATE INDEX idx_item_category_item ON items (category, item);
CREATE TABLE stock (
    id SERIAL PRIMARY KEY,
    restaurant_id INTEGER,
    item_id INTEGER,
    quantity INTEGER,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id),
    FOREIGN KEY (item_id) REFERENCES items(id)
);
-- THIS IS THE ORDERS TABLE TO STORE AND LINK THE USER´S INFORMATION, RESTAURANT´S INFORMATION AND WHO´S DELIVERING IT
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    restaurant_id INTEGER,
    user_id INTEGER,
    driver_id INTEGER,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (driver_id) REFERENCES drivers(id)
);
-- I DECIDED TO CREATE THIS TABLE TO STORE THE USER´S RATE
CREATE TABLE restaurant_stars (
    id SERIAL PRIMARY KEY,
    restaurant_id INTEGER NOT NULL,
    user_id INTEGER,
    order_id INTEGER,
    stars INTEGER CHECK (
        stars BETWEEN 0 AND 5
    ),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (order_id) REFERENCES orders(id)
);
-- THE SAME APLLIES TO ITEM STARS
CREATE TABLE item_stars (
    id SERIAL PRIMARY KEY,
    item_id INTEGER,
    user_id INTEGER,
    order_id INTEGER,
    stars INTEGER CHECK (
        stars BETWEEN 0 AND 5
    ),
    -- THIS COLUMN I COULD ADD THE CLAUSE NOT TO BE NULL VALUES BUT THE USER MIGHT OR NOT MIGHT WANT TO GIVE A RATE
    FOREIGN KEY (item_id) REFERENCES items(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (order_id) REFERENCES orders(id)
);
--THIS TABLE IS TO LINK THE ITEMS AND ITS QUANTITY THAT ARE BEING DELIVERED TO A SPECIFIC USER
CREATE TABLE order_items (
    order_id INTEGER,
    item_id INTEGER,
    quantity INTEGER NOT NULL,
    price_at_time_of_order DECIMAL(10, 2) NOT NULL,
    -- A RESTAURANT MIGHT RAISE THEIR FOOD PRICES SO WE NEED TO RECORD THE PRICE THAT IT WAS IN THEIR ORDER IN THAT SPECIFIC TIME.
    PRIMARY KEY (order_id, item_id),
    -- WE DON´T NEED TO CREATE A PRIMARY KEY FOR A INDIVIDUAL LINE LIKE USING id, IN THIS CASE WE JUST A COMBINATION WITH order_id and item_id AS OUR PRIMARY KEY
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (item_id) REFERENCES items(id)
);
-- HERE ARE THE STATUS OF THE DELIVERY
CREATE TABLE orders_status(
    id SERIAL PRIMARY KEY,
    order_id INTEGER,
    order_status VARCHAR(15),
    order_received TIMESTAMP,
    preparing_date TIMESTAMP,
    order_oncoming_date TIMESTAMP,
    order_deliver_date TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);
--THE PAYMENT METHOD
CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    order_id INTEGER,
    payment_method VARCHAR(40),
    amount DECIMAL(10, 2),
    payment_status VARCHAR(40),
    payment_time TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);
-- THIS TABLE ARE THE LOGS FROM THE ORDERS, KEEPING TRACK AND STORING ALL CHANGES AND IT´S FED BY A TRIGGER
CREATE TABLE audit_logs (
    audit_id SERIAL PRIMARY KEY,
    table_name VARCHAR(15),
    record_id INTEGER,
    action VARCHAR(255),
    old_value TEXT,
    new_value TEXT,
    changed_by VARCHAR(10),
    changed_at TIMESTAMP
);
-- THIS IS A VIEW TO SEE THE TOP RESTAURANTS ABOUT STARS
CREATE VIEW top_stars_restaurants AS (
    SELECT restaurant_name,
        stars
    FROM restaurants AS r
        JOIN restaurant_stars AS s ON s.restaurant_id = r.id
    ORDER BY s.stars DESC
);
-- THE SAME APPLIES TO FOOD
CREATE VIEW top_food_stars AS (
    SELECT item,
        stars
    FROM items AS i
        JOIN item_stars AS ist ON i.id = ist.item_id
    ORDER BY ist.stars DESC
);
-- AND THIS TABLE TO SEE THE MOST ORDERED FOOD
CREATE VIEW most_ordered_item AS (
    SELECT i.item,
        COUNT(oi.order_id)
    FROM order_items AS oi
        JOIN items AS i ON oi.item_id = i.id
    GROUP BY i.item
    ORDER BY COUNT(oi.order_id) DESC
);
-- THIS IS A TRIGGER TO KEEP TRACK OS CHANGES OF order_status IN audit_logs
CREATE OR REPLACE FUNCTION update_logs() RETURNS TRIGGER AS $$ BEGIN
INSERT INTO audit_logs (
        table_name,
        record_id,
        action,
        old_value,
        new_value,
        changed_by,
        changed_at
    )
VALUES (
        'orders',
        NEW.id,
        TG_OP,
        -- THIS ONLY TELL US WHICH OPARATION WAS TRIGGED LIKE: INSERT, UPDATE, DELETE OR TRUNCATE.
        row_to_json(OLD),
        row_to_json(NEW),
        'system_user',
        --'system_user' is a hard-coded string used as a placeholder to identify who or what made the change to the database.
        CURRENT_TIMESTAMP
    );
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_audit_orders BEFORE
UPDATE ON orders_status FOR EACH ROW EXECUTE FUNCTION update_logs();
-- THIS TRIGGER IS RESPONSIBLE TO CHECK IF THERE´S STOCK FOR A SPECIFIC ITEM AND IF NOT IT RAISES AN ERROR
CREATE OR REPLACE FUNCTION menage_inventory() RETURNS TRIGGER AS $$
DECLARE current_stock_level INTEGER;
BEGIN
SELECT quantity INTO current_stock_level
FROM stock
WHERE item_id = NEW.item_id;
IF current_stock_level >= NEW.quantity THEN
UPDATE stock
SET quantity = quantity - NEW.quantity
WHERE item_id = NEW.item_id;
RETURN NEW;
ELSE RAISE EXCEPTION 'Insufficient stock for product ID %. Available: %, Requested: %',
NEW.item_id,
current_stock_level,
NEW.quantity;
END IF;
END;
$$ LANGUAGE plpgsql;
-- THIS IS A TRIGGER WHERE IT PREVENTS A USER FROM ORDERING ALCOHOOL IF THEY ARE UNDER 18.
CREATE TRIGGER trg_check_stock BEFORE
INSERT ON order_items FOR EACH ROW EXECUTE FUNCTION menage_inventory();
CREATE OR REPLACE FUNCTION alcohool_security() RETURNS TRIGGER AS $$
DECLARE age_user INTEGER;
item_category food_category;
buyer_id INTEGER;
--variable to hold the user's ID
BEGIN -- First, find the user_id from the orders table
SELECT user_id INTO buyer_id
FROM orders
WHERE id = NEW.order_id;
-- Now you can check their age!
SELECT age INTO age_user
FROM users
WHERE id = buyer_id;
SELECT category INTO item_category
FROM items
WHERE id = NEW.item_id;
--checking if the user´s age is above or equals 18
IF age_user < 18
AND item_category = 'Alcoholic Drinks' THEN RAISE EXCEPTION 'User is under 18 and cannot purchase alcohol.';
END IF;
-- If the check passes, allow the insert to continue
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_check_userage BEFORE
INSERT on order_items FOR EACH ROW EXECUTE FUNCTION alcohool_security();
CREATE OR REPLACE FUNCTION initialize_order_status() RETURNS TRIGGER AS $$ BEGIN
INSERT INTO orders_status (order_id, order_received)
VALUES (NEW.id, CURRENT_TIMESTAMP);
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_init_status
AFTER
INSERT ON orders FOR EACH ROW EXECUTE FUNCTION initialize_order_status();
CREATE OR REPLACE FUNCTION update_payment_total() RETURNS TRIGGER AS $$ BEGIN IF (TG_OP = 'INSERT') THEN
UPDATE payments
SET amount = amount + (NEW.quantity * NEW.price_at_time_of_order)
WHERE order_id = NEW.order_id;
RETURN NEW;
ELSIF (TG_OP = 'DELETE') THEN -- We subtract using the OLD record
UPDATE payments
SET amount = amount - (OLD.quantity * OLD.price_at_time_of_order)
WHERE order_id = OLD.order_id;
RETURN OLD;
END IF;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_update_payment
AFTER
INSERT
    OR DELETE ON order_items FOR EACH ROW EXECUTE FUNCTION update_payment_total();