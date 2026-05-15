-- In this SQL file, write (and comment!) the typical SQL queries users will run on your database
-- Buscar todos os itens de um restaurante específico (ex: Restaurante ID 1)
-- Aqui usamos o ENUM 'food_category' para organizar o menu
SELECT item,
    category,
    price
FROM items
WHERE restaurant_id = 1
ORDER BY category,
    item;
-- Verificar o status atual e o rastreamento de um pedido específico
-- Mostra o ciclo de vida que definimos na tabela orders_status
SELECT order_status,
    order_received,
    preparing_date,
    order_oncoming_date
FROM orders_status
WHERE order_id = 5;
-- Listar o histórico de pedidos de um usuário com o total pago
-- Fazemos um JOIN entre orders e payments
SELECT o.id AS order_num,
    p.amount,
    p.payment_status,
    o.restaurant_id
FROM orders o
    JOIN payments p ON o.id = p.order_id
WHERE o.user_id = 10;
-- Ver os restaurantes melhor avaliados pelos usuários
-- Usando a View: top_stars_restaurants
SELECT *
FROM top_stars_restaurants;
-- Identificar o item mais vendido em toda a plataforma
-- Usando a View: most_ordered_item
SELECT *
FROM most_ordered_item
LIMIT 1;
-- Encontrar motoristas e usuários que moram na mesma cidade
-- Isso valida a importância do nosso índice idx_users_state_city
SELECT u.first_name AS user,
    d.first_name AS driver,
    u.city
FROM users u
    JOIN drivers d ON u.city = d.city;
-- Tentar inserir um item no pedido (Isso dispara o Trigger: menage_inventory)
-- Se a quantidade for maior que o estoque, o Postgres retornará o erro
INSERT INTO order_items (
        order_id,
        item_id,
        quantity,
        price_at_time_of_order
    )
VALUES (1, 5, 2, 25.00);
-- Tentar comprar álcool sendo menor de idade (Dispara o Trigger: alcohool_security)
-- Essa query deve falhar se o user_id vinculado ao order_id tiver age < 18
INSERT INTO order_items (
        order_id,
        item_id,
        quantity,
        price_at_time_of_order
    )
VALUES (2, 10, 1, 15.00);
-- Supondo que item_id 10 é categoria 'Alcoholic Drinks'
-- Atualizar o status de um pedido e verificar o log de auditoria
-- Isso dispara o Trigger: update_logs
UPDATE orders_status
SET order_status = 'Preparing',
    preparing_date = CURRENT_TIMESTAMP
WHERE order_id = 1;
-- Consultar o rastro de auditoria para ver o "antes" e "depois" em JSON
SELECT *
FROM audit_logs
WHERE table_name = 'orders';