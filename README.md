# delivery-database-system
Automated Food Delivery Database System built with PostgreSQL. Features advanced PL/pgSQL triggers for inventory management, age-restricted sales safety, and universal audit logging.


```mermaid
    erDiagram
    USERS ||--o{ ORDERS : places
    USERS ||--o{ RESTAURANT_STARS : rates
    USERS ||--o{ ITEM_STARS : rates
    
    DRIVERS ||--o{ ORDERS : delivers
    
    RESTAURANTS ||--o{ ITEMS : sells
    RESTAURANTS ||--o{ STOCK : manages
    RESTAURANTS ||--o{ ORDERS : fulfills
    RESTAURANTS ||--o{ RESTAURANT_STARS : receives
    
    ITEMS ||--o{ ORDER_ITEMS : "included in"
    ITEMS ||--o{ ITEM_STARS : "rated in"
    ITEMS ||--|| STOCK : "tracks level"
    
    ORDERS ||--o{ ORDER_ITEMS : contains
    ORDERS ||--|| ORDERS_STATUS : tracks
    ORDERS ||--|| PAYMENTS : "paid via"
    ORDERS ||--o{ RESTAURANT_STARS : "reviewed in"
    ORDERS ||--o{ ITEM_STARS : "reviewed in"

    USERS {
        int id PK
        string first_name
        string username UK
        int age
        string city
    }

    DRIVERS {
        int id PK
        string first_name
        string username UK
        string city
    }

    RESTAURANTS {
        int id PK
        string restaurant_name
        string city
    }

    ITEMS {
        int id PK
        int restaurant_id FK
        food_category category
        string item
        decimal price
    }

    ORDERS {
        int id PK
        int restaurant_id FK
        int user_id FK
        int driver_id FK
    }

    ORDER_ITEMS {
        int order_id PK, FK
        int item_id PK, FK
        int quantity
        decimal price_at_time_of_order
    }

    STOCK {
        int id PK
        int restaurant_id FK
        int item_id FK
        int quantity
    }

    ORDERS_STATUS {
        int id PK
        int order_id FK
        varchar order_status
        timestamp order_received
    }

    PAYMENTS {
        int id PK
        int order_id FK
        decimal amount
        varchar payment_status
    }

    RESTAURANT_STARS {
        int id PK
        int restaurant_id FK
        int stars
    }

    ITEM_STARS {
        int id PK
        int item_id FK
        int stars
    }

    AUDIT_LOGS {
        int audit_id PK
        string table_name
        text old_value
        text new_value
    }
