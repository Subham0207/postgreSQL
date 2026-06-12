-- Generalized Inverted Index
-- JSONB
-- Arrays
-- Full text search

-- JSONB
    -- Inserting into JSONB
    -- Product table has two columns (productname, metadata)
    INSERT INTO products VALUES(
        "wireless mouse",
        jsonb_build_object(
            'brand': 'logitech',
            'dpis': jsonb_build_array(800,16000)
        )
    )

    -- jsonb_ops: Index on entire JSON structure. Good for deep queries (default)
    CREATE INDEX idx_metadata USING GIN on products (metadata);

        -- Query - two values in indexes brand, logitech
        SELECT * FROM products WHERE metadata @> '{"brand": "logitech"}';

    -- jsonb_path_ops: best for strict path queries
        CREATE INDEX idx_products_metadata_path ON products USING gin (metadata jsonb_path_ops);
        
        -- Query - only 1 value in index '{"category": "Books"}'
        SELECT * FROM products WHERE metadata @> '{"brand": "logitech"}'
