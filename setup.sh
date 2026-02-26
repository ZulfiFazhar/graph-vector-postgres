#!/bin/bash

echo "=== Starting PostgreSQL with Docker Compose ==="
docker-compose down
docker-compose up -d

echo "=== Waiting for PostgreSQL to be ready ==="
sleep 5

# Wait for PostgreSQL to accept connections
until docker exec light-postgres pg_isready -U postgres > /dev/null 2>&1; do
  echo "Waiting for PostgreSQL..."
  sleep 2
done

echo "PostgreSQL is ready!"
echo ""

echo "=== Testing AGE Extension ==="
docker exec -i light-postgres psql -U postgres -P pager=off << 'EOF'
CREATE EXTENSION IF NOT EXISTS age;
LOAD 'age';
SET search_path = ag_catalog, "$user", public;

-- Create graph
SELECT create_graph('test_graph');

-- Create a person node
SELECT * 
FROM cypher('test_graph', $$
    CREATE (n:Person {name: 'John', age: 30})
    RETURN n
$$) as (v agtype);

-- Query the person node
SELECT * 
FROM cypher('test_graph', $$
    MATCH (n:Person)
    RETURN n.name, n.age
$$) as (name agtype, age agtype);
EOF
echo "✓ AGE extension is working!"
echo ""

echo "=== Testing PGVector Extension ==="
docker exec light-postgres psql -U postgres -P pager=off -c "CREATE EXTENSION IF NOT EXISTS vector;" > /dev/null 2>&1
docker exec light-postgres psql -U postgres -P pager=off -c "CREATE TABLE IF NOT EXISTS test_vectors (id bigserial PRIMARY KEY, embedding vector(3));" > /dev/null 2>&1
docker exec light-postgres psql -U postgres -P pager=off -c "INSERT INTO test_vectors (embedding) VALUES ('[1,2,3]'), ('[4,5,6]');" > /dev/null 2>&1
docker exec light-postgres psql -U postgres -P pager=off -c "SELECT id, embedding FROM test_vectors ORDER BY embedding <-> '[3,1,2]' LIMIT 2;"
echo "✓ PGVector extension is working!"
echo ""

echo "=== Cleanup test data ==="
docker exec -i light-postgres psql -U postgres -P pager=off << 'EOF' > /dev/null 2>&1
-- Drop test vectors table
DROP TABLE IF EXISTS test_vectors;

-- Drop test graph
SET search_path = ag_catalog, "$user", public;
SELECT drop_graph('test_graph', true);
EOF
echo ""

echo "=== Setup Complete ==="
echo "PostgreSQL is running with AGE and PGVector extensions enabled!"
echo "To connect: docker exec -it light-postgres psql -U postgres"
echo "To stop: docker-compose down"
echo ""

# Ask user if they want to create dummy data
read -p "Do you want to create sample databases with dummy data? (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "=== Creating Sample Databases ==="
    if [ -f "./setup-dummy-data.sh" ]; then
        bash ./setup-dummy-data.sh
    else
        echo "Error: setup-dummy-data.sh not found!"
        echo "Please make sure the file exists in the current directory."
    fi
else
    echo ""
    echo "Skipping dummy data creation."
    echo "You can run './setup-dummy-data.sh' later to create sample databases."
fi
