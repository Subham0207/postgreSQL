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
    -- 1. Default GIN operator class jsonb_ops: Index on entire JSON structure. Good for deep queries. Can do key exists (?) query.
        CREATE INDEX idx_metadata ON products USING GIN (metadata);

        -- Query - two values in indexes brand, logitech
        SELECT * FROM products WHERE metadata @> '{"brand": "logitech"}';

    -- 2. Path GIN operator class jsonb_path_ops: best for strict path queries. Cannot do key exists (?) query.
        CREATE INDEX idx_products_metadata_path ON products USING gin (metadata jsonb_path_ops);
        
        -- Query - only 1 value in index '{"category": "Books"}'
        SELECT * FROM products WHERE metadata @> '{"brand": "logitech"}'

    -- For Index on specific JSON key use Expression based B-Tree index - note double paranthesis is required
        CREATE INDEX idx_product_metadata_category ON products ((metadata->>'category'));

        -- Query
        SELECT * FROM products WHERE metadata->>'category' = 'Books';
        --  Note using GIN containment operator won't use the B-Tree index
        SELECT * FROM products WHERE metadata @> '{"category": "Books"}';

    -- Index by specific key USING GIN
        CREATE INDEX idx_product_metadata_category ON products USING GIN ((metadata->'specs'));

-- Arrays
    -- GIN index stored this way ( inverted list )
        'cooking' -> Rows: 1, 3
        'gaming'  -> Rows: 2
        'running' -> Rows: 1, 2
    -- Index - default operator class: array_ops
    CREATE INDEX idx_product_tags ON products USING GIN (tags);
    -- contains @>
    SELECT * FROM products where tags @> ARRAY['Hat'];

-- Fulltext search (tsvector column)
    -- Table
    CREATE TABLE artices(
        id SERIAL PRIMARY KEY,
        title text,
        body text,
        search_vector tsvector
    );
    -- Index - default operator class: tsvector_ops
    CREATE INDEX idx_articles_search ON articles USING gin (search_vector);

    -- Query
    SELECT title FROM articles
    WHERE search_vector @@ to_tsquery('english', 'code & fast');

    -- Operator classes and storage parameters
    -- second argument Operator classes
    -- For Arrays using intarray extension to create smaller index
    CREATE INDEX idx_user_idx ON users USING gin(user_ids gin__int_ops);

    -- For Full text search: using gin_trgm_ops operator class for partial matches and type tolerance
    CREATE INDEX idx_artices_title ON articles USING gin (title gin_trgm_ops);

    -- Storage parameters ( WITH clause )
    -- fastupdate: enable or disable fast update
    -- gin_pending_list_limit: max size of fastupdate pending list buffer before flush to main index.
    CREATE INDEX idx_name ON table_name USING gin (column_name) WITH (fastupdate = off, gin_pending_list_limit = 4096);