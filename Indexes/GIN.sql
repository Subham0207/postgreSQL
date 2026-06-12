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

    -- Types of GIN index for JSONB
    -- 1. Default GIN jsonb_ops: Index on entire JSON structure. Good for deep queries. Can do key exists (?) query.
        CREATE INDEX idx_metadata ON products USING GIN (metadata);

        -- Query - two values in indexes brand, logitech
        SELECT * FROM products WHERE metadata @> '{"brand": "logitech"}';

    -- 2. Path GIN jsonb_path_ops: best for strict path queries. Cannot do key exists (?) query.
        CREATE INDEX idx_products_metadata_path ON products USING gin (metadata jsonb_path_ops);
        
        -- Query - only 1 value in index '{"category": "Books"}'
        SELECT * FROM products WHERE metadata @> '{"brand": "logitech"}'

    -- For Index on specific JSON key use Expression based B-Tree index - note double paranthesis is required
        CREATE INDEX idx_product_metadata_category ON products ((metadata->>'category'));

        -- Query
        SELECT * FROM products WHERE metadata->>'category' = 'Books';
        --  Note using GIN containment operator won't use the B-Tree index
        SELECT * FROM products WHERE metadata @> '{"category": "Books"}';

    -- Index specific key USING GIN
        CREATE INDEX idx_product_metadata_category ON products USING GIN ((metadata->'specs'));