-- Index creation
CREATE INDEX idx_customer_name ON customers (name);

-- Query using the index
SELECT * FROM customers WHERE name = 'John Doe';

-- Composite index
CREATE INDEX idx_customer on customers (name, age);

-- Left most prefix rule
SELECT * FROM customers WHERE name = 'John Doe' AND age = 22;

-- Index scan (Index alone was not sufficient for query execution so heap was scanned) vs index only scan

-- Partial index
CREATE INDEX idx_active_customer ON customers (name) where status = 'active';

-- Expression Index
CREATE INDEX idx_lower_customer_name ON customers(LOWER(name));
-- Then
SELECT * FROM customers where LOWER(email) = 'subham'