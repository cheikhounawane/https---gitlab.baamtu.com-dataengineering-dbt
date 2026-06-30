-- ============================================================
-- SEED DATA — Données réalistes pour 2 ans d'historique
-- ~500 clients, ~5000 commandes, comportement e-commerce réel
-- ============================================================

-- ============================================================
-- CUSTOMERS (120 enregistrements)
-- ============================================================
INSERT INTO raw_data.customers (email, first_name, last_name, phone, city, country_code, segment, registered_at, updated_at)
SELECT
    'client' || n || '@example.com',
    (ARRAY['Amadou','Fatou','Ibrahim','Mariama','Oumar','Awa','Moussa','Aissatou','Cheikh','Rokhaya',
            'Thomas','Marie','Pierre','Sophie','Lucas','Emma','Antoine','Chloe','Nicolas','Julie',
            'Ahmed','Zineb','Karim','Sara','Mohamed','Leila','Youssef','Nadia','Omar','Samira',
            'James','Emily','Michael','Sarah','David','Jessica','Chris','Amanda','Ryan','Lisa'])[((n-1) % 40) + 1],
    (ARRAY['Diallo','Fall','Ndiaye','Sow','Gueye','Ba','Sarr','Diop','Mbaye','Thiam',
            'Dupont','Martin','Bernard','Petit','Moreau','Simon','Laurent','Michel','Robert','Thomas',
            'Benali','Khelif','Mansouri','Chraibi','Tazi','Berrada','Alaoui','Idrissi','Hajji','Fassi',
            'Smith','Johnson','Williams','Brown','Jones','Davis','Miller','Wilson','Moore','Taylor'])[((n-1) % 40) + 1],
    '+33 6 ' || LPAD((RANDOM() * 99999999)::INTEGER::TEXT, 8, '0'),
    (ARRAY['Paris','Dakar','Casablanca','Lyon','Marseille','Abidjan','Tunis','Montreal','Bruxelles','Geneve',
            'Bordeaux','Toulouse','Nice','Nantes','Strasbourg','Lille','Rennes','Reims','Saint-Etienne','Toulon'])[((n-1) % 20) + 1],
    (ARRAY['FR','SN','MA','FR','FR','CI','TN','CA','BE','CH',
            'FR','FR','FR','FR','FR','FR','FR','FR','FR','FR'])[((n-1) % 20) + 1],
    (ARRAY['B2C','B2C','B2C','B2C','B2B','VIP','B2C','B2C','B2B','VIP'])[((n-1) % 10) + 1],
    NOW() - (RANDOM() * INTERVAL '730 days'),
    NOW() - (RANDOM() * INTERVAL '30 days')
FROM generate_series(1, 120) AS n;

-- ============================================================
-- PRODUCTS (40 produits e-commerce réalistes)
-- ============================================================
INSERT INTO raw_data.products (sku, name, category, subcategory, brand, unit_cost, unit_price, is_active)
VALUES
('TECH-001','MacBook Pro 14"','Electronique','Ordinateurs','Apple',800.00,1499.00,true),
('TECH-002','iPhone 15 Pro','Electronique','Smartphones','Apple',700.00,1199.00,true),
('TECH-003','Samsung Galaxy S24','Electronique','Smartphones','Samsung',500.00,899.00,true),
('TECH-004','AirPods Pro 2','Electronique','Audio','Apple',120.00,279.00,true),
('TECH-005','Sony WH-1000XM5','Electronique','Audio','Sony',140.00,349.00,true),
('TECH-006','iPad Air 5','Electronique','Tablettes','Apple',400.00,699.00,true),
('TECH-007','Dell XPS 15','Electronique','Ordinateurs','Dell',700.00,1299.00,true),
('TECH-008','Logitech MX Master 3','Electronique','Accessoires','Logitech',35.00,99.00,true),
('VETEMENTS-001','Nike Air Max 270','Mode','Chaussures','Nike',55.00,149.00,true),
('VETEMENTS-002','Adidas Ultraboost 23','Mode','Chaussures','Adidas',60.00,179.00,true),
('VETEMENTS-003','Veste North Face','Mode','Manteaux','The North Face',80.00,229.00,true),
('VETEMENTS-004','Jean Levi 501','Mode','Jeans','Levis',30.00,99.00,true),
('VETEMENTS-005','T-shirt Ralph Lauren','Mode','T-shirts','Ralph Lauren',20.00,79.00,true),
('MAISON-001','Dyson V15 Detect','Maison','Aspirateurs','Dyson',200.00,699.00,true),
('MAISON-002','Robot Roomba j7+','Maison','Aspirateurs','iRobot',250.00,599.00,true),
('MAISON-003','Nespresso Vertuo','Maison','Cuisine','Nespresso',80.00,199.00,true),
('MAISON-004','Philips Airfryer XXL','Maison','Cuisine','Philips',70.00,199.00,true),
('MAISON-005','Kindle Paperwhite','Loisirs','Lecture','Amazon',80.00,149.00,true),
('MAISON-006','Nintendo Switch OLED','Loisirs','Jeux video','Nintendo',200.00,349.00,true),
('BEAUTE-001','La Roche-Posay SPF50','Beaute','Soin','La Roche-Posay',8.00,28.00,true),
('BEAUTE-002','Dyson Airwrap','Beaute','Coiffure','Dyson',160.00,499.00,true),
('SPORT-001','Velo Decathlon B Twin','Sport','Cyclisme','B Twin',120.00,299.00,true),
('SPORT-002','Tapis yoga Lululemon','Sport','Yoga','Lululemon',25.00,88.00,true),
('TECH-009','Ecran LG 27" 4K','Electronique','Ecrans','LG',180.00,399.00,true),
('TECH-010','Clavier Keychron Q1','Electronique','Accessoires','Keychron',60.00,169.00,true),
('TECH-011','Disque SSD Samsung 2TB','Electronique','Stockage','Samsung',50.00,139.00,true),
('TECH-012','Webcam Logitech 4K','Electronique','Accessoires','Logitech',80.00,199.00,true),
('VETEMENTS-006','Sneakers New Balance 574','Mode','Chaussures','New Balance',45.00,119.00,true),
('VETEMENTS-007','Hoodie Patagonia','Mode','Pulls','Patagonia',60.00,149.00,true),
('MAISON-007','Bougie Diptyque','Maison','Decoration','Diptyque',12.00,55.00,true),
('MAISON-008','Cafetiere Breville','Maison','Cuisine','Breville',120.00,299.00,true),
('SPORT-003','Montre Garmin Forerunner','Sport','Montres','Garmin',150.00,349.00,true),
('SPORT-004','Resistance bands set','Sport','Fitness','Decathlon',8.00,25.00,true),
('BEAUTE-003','Masque Glamglow','Beaute','Soin','Glamglow',15.00,45.00,true),
('TECH-013','Raspberry Pi 5','Electronique','DIY','Raspberry Pi',50.00,79.00,true),
('TECH-014','GoPro HERO12','Electronique','Cameras','GoPro',200.00,449.00,true),
('MAISON-009','Lampe Philips Hue','Maison','Eclairage','Philips',30.00,89.00,true),
('MAISON-010','Air purifier Dyson','Maison','Air','Dyson',250.00,599.00,true),
('VETEMENTS-008','Casquette Supreme Box','Mode','Accessoires','Supreme',15.00,89.00,false),
('TECH-015','Surface Pro 9','Electronique','Tablettes','Microsoft',600.00,1299.00,true);

-- ============================================================
-- ORDERS + ITEMS + PAYMENTS (génération sur 2 ans)
-- ============================================================
DO $$
DECLARE
    v_order_id INTEGER;
    v_customer_id INTEGER;
    v_status VARCHAR;
    v_channel VARCHAR;
    v_created_at TIMESTAMP;
    v_subtotal NUMERIC;
    v_discount NUMERIC;
    v_shipping NUMERIC;
    v_total NUMERIC;
    v_n_items INTEGER;
    v_product_id INTEGER;
    v_qty INTEGER;
    v_unit_price NUMERIC;
    v_item_total NUMERIC;
    v_payment_method VARCHAR;
    v_payment_status VARCHAR;
    v_i INTEGER;
BEGIN
    FOR order_num IN 1..4800 LOOP
        -- Sélectionner un client aléatoire
        SELECT id INTO v_customer_id FROM raw_data.customers ORDER BY RANDOM() LIMIT 1;
        
        -- Statut réaliste (80% completed, 10% cancelled, 5% refunded, 5% processing)
        v_status := (ARRAY['completed','completed','completed','completed','completed',
                           'completed','completed','completed','cancelled','cancelled',
                           'refunded','refunded','processing','pending','shipped'])[FLOOR(RANDOM()*15+1)];
        
        -- Canal de vente
        v_channel := (ARRAY['web','web','web','mobile','mobile','marketplace','retail','partner'])[FLOOR(RANDOM()*8+1)];
        
        -- Date dans les 2 dernières années (avec tendance croissante)
        v_created_at := NOW() - (RANDOM() * INTERVAL '730 days');
        
        -- Calculer les montants
        v_n_items := FLOOR(RANDOM() * 3 + 1)::INTEGER;
        v_subtotal := 0;
        
        -- Discount coupon (20% des commandes)
        v_discount := CASE WHEN RANDOM() < 0.2 THEN ROUND((RANDOM() * 30 + 5)::NUMERIC, 2) ELSE 0 END;
        v_shipping := CASE WHEN v_channel = 'retail' THEN 0 ELSE ROUND((RANDOM() * 10 + 2.5)::NUMERIC, 2) END;
        
        -- Insérer la commande (total provisoire)
        INSERT INTO raw_data.orders (customer_id, status, channel, discount_amount, shipping_cost, subtotal, total_amount, created_at, updated_at, shipped_at, delivered_at)
        VALUES (
            v_customer_id, v_status, v_channel, v_discount, v_shipping,
            0, 0,  -- sera mis à jour
            v_created_at,
            v_created_at + (RANDOM() * INTERVAL '48 hours'),
            CASE WHEN v_status IN ('completed','shipped') THEN v_created_at + INTERVAL '2 days' ELSE NULL END,
            CASE WHEN v_status = 'completed' THEN v_created_at + INTERVAL '5 days' ELSE NULL END
        ) RETURNING id INTO v_order_id;
        
        -- Insérer les items
        FOR v_i IN 1..v_n_items LOOP
            SELECT id, unit_price INTO v_product_id, v_unit_price
            FROM raw_data.products WHERE is_active = true ORDER BY RANDOM() LIMIT 1;
            
            v_qty := FLOOR(RANDOM() * 3 + 1)::INTEGER;
            v_item_total := ROUND((v_unit_price * v_qty)::NUMERIC, 2);
            v_subtotal := v_subtotal + v_item_total;
            
            INSERT INTO raw_data.order_items (order_id, product_id, quantity, unit_price, total_price, created_at)
            VALUES (v_order_id, v_product_id, v_qty, v_unit_price, v_item_total, v_created_at);
        END LOOP;
        
        v_total := ROUND((v_subtotal - v_discount + v_shipping)::NUMERIC, 2);
        
        -- Mettre à jour les totaux de la commande
        UPDATE raw_data.orders SET subtotal = v_subtotal, total_amount = v_total WHERE id = v_order_id;
        
        -- Insérer le paiement
        v_payment_method := (ARRAY['card','card','card','card','paypal','paypal','bank_transfer','crypto'])[FLOOR(RANDOM()*8+1)];
        v_payment_status := CASE 
            WHEN v_status = 'completed' THEN 'succeeded'
            WHEN v_status = 'refunded' THEN 'refunded'
            WHEN v_status = 'cancelled' THEN (ARRAY['failed','succeeded'])[FLOOR(RANDOM()*2+1)]
            ELSE 'pending'
        END;
        
        INSERT INTO raw_data.payments (order_id, method, provider, status, amount, paid_at, created_at)
        VALUES (
            v_order_id,
            v_payment_method,
            CASE v_payment_method WHEN 'card' THEN 'stripe' WHEN 'paypal' THEN 'paypal' ELSE 'bank' END,
            v_payment_status,
            v_total,
            CASE WHEN v_payment_status = 'succeeded' THEN v_created_at + INTERVAL '10 minutes' ELSE NULL END,
            v_created_at
        );
        
    END LOOP;
END $$;

-- ============================================================
-- SESSIONS (comportement web — ~8000 sessions)
-- ============================================================
INSERT INTO raw_data.sessions (session_id, customer_id, source, medium, campaign, device_type, country_code, pages_viewed, duration_seconds, converted, started_at, ended_at)
SELECT
    md5(random()::text || n::text),
    CASE WHEN RANDOM() < 0.6 THEN (SELECT id FROM raw_data.customers ORDER BY RANDOM() LIMIT 1) ELSE NULL END,
    (ARRAY['google','google','google','facebook','facebook','instagram','direct','direct','newsletter','bing'])[FLOOR(RANDOM()*10+1)],
    (ARRAY['organic','cpc','organic','paid','paid','paid','(none)','(none)','email','cpc'])[FLOOR(RANDOM()*10+1)],
    CASE WHEN RANDOM() < 0.3 THEN 'campaign_' || FLOOR(RANDOM()*5+1)::TEXT ELSE NULL END,
    (ARRAY['desktop','desktop','mobile','mobile','tablet'])[FLOOR(RANDOM()*5+1)],
    (ARRAY['FR','FR','FR','FR','SN','MA','BE','CA','CH','TN'])[FLOOR(RANDOM()*10+1)],
    FLOOR(RANDOM()*12+1)::INTEGER,
    FLOOR(RANDOM()*600+30)::INTEGER,
    RANDOM() < 0.04,  -- 4% taux de conversion
    NOW() - (RANDOM() * INTERVAL '730 days'),
    NOW() - (RANDOM() * INTERVAL '729 days')
FROM generate_series(1, 8000) AS n;

-- Stats finales
SELECT 
    'customers' AS table_name, COUNT(*) AS rows FROM raw_data.customers
UNION ALL SELECT 'products', COUNT(*) FROM raw_data.products
UNION ALL SELECT 'orders', COUNT(*) FROM raw_data.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM raw_data.order_items
UNION ALL SELECT 'payments', COUNT(*) FROM raw_data.payments
UNION ALL SELECT 'sessions', COUNT(*) FROM raw_data.sessions;
