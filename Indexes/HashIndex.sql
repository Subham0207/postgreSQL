-- Creating a hash index
CREATE INDEX idx_customer_name ON customers USING HASH (name)