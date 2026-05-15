# Design Document

By RAFAEL LAURENTINO DA SILVA
![Entity Relationship Diagram](er_Diagram.png)

Video overview: <https://youtu.be/ZhyG09wruOM>

## Scope

In this section you should answer the following questions:

* What is the purpose of your database?
The purpose of this database is to provide a highly reliable and automated inventory management system for an e-commerce platform. Unlike a simple storage system, this database is designed to be "self-aware," using internal logic to prevent data inconsistencies, such as overselling products or losing track of administrative changes.


* Which people, places, things, etc. are you including in the scope of your database?
Entities: Users, Products, Stock, Orders, restaurants and Order Items.
Automated Auditing: A specialized system that captures every row modification for security and accountability.
Stock Integrity: A gatekeeping mechanism that validates transactions before they are finalized.


* Which people, places, things, etc. are *outside* the scope of your database?
Payment Processing: Sensitive credit card data and gateway handshakes are handled by external APIs.
Shipping Logistics: Tracking of physical movement through third-party carriers is not represented here.

## Functional Requirements

In this section you should answer the following questions:

* What should a user be able to do with your database?
Place Orders: Users can insert new records into the order_items table.
Track Status: Users can view the real-time status of their orders (e.g., 'Preparing').
Reliability: Users are guaranteed that if an order is confirmed, the stock was physically available at that exact millisecond.



* What's beyond the scope of what a user should be able to do with your database?
Direct Audit Manipulation: Users cannot edit or delete records in the audit_logs table; this table is strictly managed by system-level triggers to ensure an untampered history.
## Representation

### Entities

In this section you should answer the following questions:

* Which entities will you choose to represent in your database?
Orders: Represents the parent transaction.
Order_Items: Represents the individual products within a transaction.
Stock: Tracks current inventory levels.
Audit_Logs: Stores the history of changes.


* What attributes will those entities have?
User & Driver Management (users, drivers): These store identity and authentication data. I chose VARCHAR(255) for passwords specifically to accommodate hashed strings, as plain text storage is a security failure. I also included last_time_logged to allow for future data science modules to analyze user retention patterns.

The Marketplace (restaurants, items, stock): This is the core of the app. The items table uses a custom food_category ENUM. I chose an ENUM over a simple text field to prevent "dirty data"—for example, it prevents one restaurant from entering "Pizza" and another from entering "pizzas," which would break the search filters.

The Transaction Loop (orders, order_items, orders_status, payments):

orders: Acts as the "parent" that joins the user, the restaurant, and the driver.

order_items: This uses a Composite Primary Key (order_id, item_id). I chose this because an id SERIAL column is redundant here; the combination of an order and an item is already unique.

orders_status: This is a high-resolution tracking table. Instead of one "status" column, it has four distinct timestamps (order_received through order_deliver_date) to allow for calculating KPIs like "Average Prep Time."

Feedback Loop (restaurant_stars, item_stars): These allow for granular ratings. I chose to separate them because a user might love the restaurant's service but hate a specific dish.

## Optimizations
### Indexes: Regional & Search Performance
I didn't just use default Primary Key indexes. I implemented Composite Indexes to match how people actually use apps:

idx_users_state_city: In a delivery app, queries are almost always filtered by location. This index ensures that when we search for "Users in São Paulo," the database doesn't have to scan every user in the country.

idx_item_category_item: This speeds up the "Menu" view. When a user clicks the "Burgers" category, this index allows the database to jump straight to those rows.

### Views: Data Abstraction
I created three views to simplify complex business questions.

most_ordered_item: This abstracts a complex GROUP BY and JOIN query. It allows the restaurant owner to see their "Bestsellers" with a simple SELECT, hiding the underlying complexity of the order_items and items relationship.

## Logic & Automation (Triggers)
This is the most "rigorous" part of the design. I moved the business logic into the database so it can't be bypassed by the frontend.

The Alcohol Safety Gate (alcohool_security): This is my most complex logic. It performs a three-table "handshake" (Orders -> Users -> Items). It checks the user's age against the food_category ENUM. If a minor tries to buy an item labeled 'Alcoholic Drinks', the database kills the transaction before it ever reaches the payment stage.

Stock Integrity (menage_inventory): This ensures we never have a "negative" stock. It validates the stock table against the NEW.quantity being requested.

Financial Synchronization (update_payment_total): This is a "living" calculation. If a user adds or removes an item from their order_items, the payments table updates its amount automatically. This prevents "Ghost Totals" where the customer is charged the wrong amount because the app forgot to update the total.

Security Auditing (update_logs): By using row_to_json(OLD) and row_to_json(NEW), I’ve created a "Time Machine." We can see exactly what an order looked like before and after a change, which is vital for resolving customer disputes or identifying fraud.

* Why did you choose the types you did?
In this design, I prioritized data integrity and future-proofing over generic storage.

TEXT for Audit Logs: I initially considered VARCHAR, but after encountering a "value too long" error when serializing complex row data into JSON, I transitioned to the TEXT type. This ensures the auditing system remains resilient regardless of how many columns are added to the monitored tables in the future.

DECIMAL(10,2) for Financials: I chose DECIMAL instead of FLOAT or REAL for all price and amount columns. In a delivery system, rounding errors in floating-point math can lead to financial discrepancies. DECIMAL provides the exact precision required for currency.

Custom ENUM for Categories: I implemented a custom food_category type to categorize menu items. This prevents "dirty data" (like different spellings of the same category) and optimizes storage, as PostgreSQL handles ENUMs internally as small integers rather than repeating long strings.

SERIAL and BIGSERIAL: I used SERIAL for most Primary Keys to automate unique identification, but acknowledged the use of BIGSERIAL for high-volume entities. This choice ensures the database can scale to billions of records without needing a schema refactor.




* Why did you choose the constraints you did?
Constraints were chosen to act as the "first line of defense" for the data, ensuring the database remains a "source of truth" even if the application layer fails.

UNIQUE NOT NULL on Usernames: This ensures that every account identity is distinct and searchable. By enforcing this at the database level, I also allow the system to automatically generate unique indexes, which speeds up the login process significantly.

CHECK (stars BETWEEN 0 AND 5): On rating tables, I used a CHECK constraint to prevent invalid data entry. This ensures that the analytical views I created (like top_stars_restaurants) never produce skewed or impossible results due to a user entering an out-of-range value.

FOREIGN KEY with Referential Integrity: I implemented strict foreign key constraints across all 12 tables. This ensures that an order cannot exist for a restaurant that has been deleted, and a payment cannot be orphaned from its parent order, maintaining a perfectly linked transaction history.

Trigger-Based "Soft" Constraints: For complex logic, such as the underage alcohol check, I chose to use a Trigger rather than a simple constraint. This allows the database to perform cross-table lookups (User Age vs. Item Category) and provide a descriptive error message to the user, which a standard CHECK constraint cannot do.

### Relationships

In this section you should include your entity relationship diagram and describe the relationships between the entities in your database.

This database uses a relational structure designed to handle the multi-sided nature of a delivery marketplace (Users, Restaurants, and Drivers).
One-to-Many: Restaurants to Items — Each restaurant manages its own menu. This is reflected in the items table, which links back to a specific restaurant_id.
Many-to-Many: Orders to Items — An order can contain multiple items, and an item can appear in many orders. I resolved this using the order_items join table.
One-to-One (Logical): Orders to Orders_Status — While technically a one-to-many relationship in the schema to allow for status history, the initialize_order_status trigger creates a direct tracking link for every unique order.
Many-to-One: Orders to Users/Drivers/Restaurants — The orders table acts as the central hub, connecting three different primary entities to a single transaction ID.

## Optimizations

In this section you should answer the following questions:

* Which optimizations (e.g., indexes, views) did you create? Why?
Composite Indexes for Regional Queries: I created idx_users_state_city and idx_drivers_state_city. In a delivery context, the application layer frequently filters users and drivers by their current location to calculate delivery windows. A composite index is significantly more efficient than two individual indexes for these "State + City" lookups.

Materialized Logic via Views: I implemented views like top_food_stars and most_ordered_item. These optimize the "Discovery" phase of the user experience by pre-calculating popular items. This prevents the application from having to run heavy COUNT and JOIN operations every time a user opens the app home screen.

ENUM Types for Data Integrity: By creating the food_category ENUM, I optimized both storage and search. ENUMs are stored more efficiently than plain text strings in PostgreSQL, and they ensure that category-based indexes (idx_item_category_item) remain clean and fast.

Automated Payment Totals: The trg_update_payment trigger optimizes the user experience by ensuring the payments table is updated in real-time as items are added. This removes the need for the application to re-calculate totals and perform manual "save" operations on every change.

## Limitations

In this section you should answer the following questions:

* What are the limitations of your design?
Storage Scalability of Audit Logs: The audit_logs table records every UPDATE on order statuses. While this is great for security, in a high-volume system (thousands of orders per hour), this table will eventually become the largest part of the database. A production version would likely need a strategy for archiving old logs to a different storage engine.

Linear Order Status: The orders_status table assumes a linear progression (Received -> Preparing -> Delivered). It does not easily account for edge cases like "Partial Returns" or "Redelivery" where an order might need to jump backward in the status chain.


* What might your database not be able to represent very well?
Dynamic Pricing/Discounts: The current design captures the price_at_time_of_order, which is good for history, but it doesn't represent why a price changed (e.g., a "Happy Hour" discount vs. a "Holiday Surcharge"). There is no dedicated table for promotional logic.

Multiple Warehouse/Branch Stock: The stock table assumes a restaurant has one inventory. If a restaurant chain has multiple locations or separate kitchens for different categories, the current relationship between restaurant_id and item_id would need to be more granular to represent which physical "shelf" the item is being pulled from.
