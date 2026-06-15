CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    info JSONB
);

INSERT INTO users (info) VALUES 
('{"name": "Alice", "age": 30, "tags": ["admin", "developer"], "location": {"city": "New York", "country": "USA"}}'),
('{"name": "Bob", "age": 25, "tags": ["designer"], "location": {"city": "London", "country": "UK"}}'),
('{"name": "Charlie", "age": 35, "tags": ["developer", "manager"], "location": {"city": "Paris", "country": "France"}}');


-- Extract names of all users
SELECT info->>'name' FROM users;
SELECT info FROM users;

-- Get city of Alice
SELECT info->'location'->>'city' FROM users where info->>'name' = 'Alice';
SELECT info #>> '{location, city}' as city FROM users where info->>'name' = 'Alice';

-- Get all users who live in the USA
SELECT * FROM users where info #>> '{location, country}' = 'USA';
SELECT * FROM users where info @> '{"location": {"country": "USA"}}';

-- Find users who have developer tag
SELECT * FROM users where info-> 'tags' @> '"developer"';

-- Updating JSONB data  -- jsonb_set(target, path, new_value, create_missing_boolean)
UPDATE users SET info = jsonb_set(info, '{age}', '26'::jsonb) where info->> 'name' = 'Bob';

--  Add new field verified true to Alice
UPDATE users SET info = jsonb_set(info, '{verified}', 'true'::jsonb, true) WHERE info ->> 'name' = 'Alice';


SELECT info ->> 'name' AS name, 
       jsonb_array_elements_text(info -> 'tags') AS tag
FROM users;

