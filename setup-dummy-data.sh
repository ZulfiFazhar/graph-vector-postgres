#!/bin/bash

echo "=== Creating Dummy Databases ==="

# Create graph database and populate with data
echo "Creating 'graph' database with sample social network..."
docker exec -i light-postgres psql -U postgres -P pager=off << 'EOF'
-- Create graph database
CREATE DATABASE graph;
\c graph

-- Enable AGE extension
CREATE EXTENSION IF NOT EXISTS age;
LOAD 'age';
SET search_path = ag_catalog, "$user", public;

-- Create social network graph
SELECT create_graph('social_network');

-- Create users
SELECT * FROM cypher('social_network', $$
    CREATE (alice:User {name: 'Alice Johnson', age: 28, city: 'New York', interests: ['AI', 'Music', 'Travel']}),
           (bob:User {name: 'Bob Smith', age: 32, city: 'San Francisco', interests: ['Tech', 'Sports', 'Cooking']}),
           (charlie:User {name: 'Charlie Davis', age: 25, city: 'Seattle', interests: ['Gaming', 'Music', 'AI']}),
           (diana:User {name: 'Diana Martinez', age: 30, city: 'Austin', interests: ['Travel', 'Photography', 'Food']}),
           (eve:User {name: 'Eve Wilson', age: 27, city: 'Boston', interests: ['Books', 'AI', 'Yoga']})
    RETURN alice, bob, charlie, diana, eve
$$) as (alice agtype, bob agtype, charlie agtype, diana agtype, eve agtype);

-- Create posts
SELECT * FROM cypher('social_network', $$
    MATCH (alice:User {name: 'Alice Johnson'}),
          (bob:User {name: 'Bob Smith'}),
          (charlie:User {name: 'Charlie Davis'})
    CREATE (p1:Post {title: 'Introduction to Graph Databases', content: 'Graph databases are amazing!', likes: 15}),
           (p2:Post {title: 'My Trip to Paris', content: 'Just visited the Eiffel Tower', likes: 42}),
           (p3:Post {title: 'Gaming Tournament Win', content: 'Won my first esports tournament!', likes: 28}),
           (alice)-[:POSTED]->(p1),
           (alice)-[:POSTED]->(p2),
           (charlie)-[:POSTED]->(p3)
    RETURN p1, p2, p3
$$) as (p1 agtype, p2 agtype, p3 agtype);

-- Create relationships
SELECT * FROM cypher('social_network', $$
    MATCH (alice:User {name: 'Alice Johnson'}),
          (bob:User {name: 'Bob Smith'}),
          (charlie:User {name: 'Charlie Davis'}),
          (diana:User {name: 'Diana Martinez'}),
          (eve:User {name: 'Eve Wilson'})
    CREATE (alice)-[:FOLLOWS {since: '2024-01-15'}]->(bob),
           (alice)-[:FOLLOWS {since: '2024-02-20'}]->(charlie),
           (bob)-[:FOLLOWS {since: '2024-01-10'}]->(alice),
           (bob)-[:FOLLOWS {since: '2024-03-05'}]->(diana),
           (charlie)-[:FOLLOWS {since: '2024-02-25'}]->(alice),
           (charlie)-[:FOLLOWS {since: '2024-03-10'}]->(eve),
           (diana)-[:FOLLOWS {since: '2024-01-20'}]->(alice),
           (eve)-[:FOLLOWS {since: '2024-02-15'}]->(alice),
           (eve)-[:FOLLOWS {since: '2024-03-01'}]->(charlie)
$$) as (result agtype);

-- Create likes on posts
SELECT * FROM cypher('social_network', $$
    MATCH (bob:User {name: 'Bob Smith'}),
          (charlie:User {name: 'Charlie Davis'}),
          (diana:User {name: 'Diana Martinez'}),
          (p1:Post {title: 'Introduction to Graph Databases'}),
          (p2:Post {title: 'My Trip to Paris'})
    CREATE (bob)-[:LIKED {timestamp: '2024-03-15 10:30:00'}]->(p1),
           (charlie)-[:LIKED {timestamp: '2024-03-15 11:45:00'}]->(p1),
           (diana)-[:LIKED {timestamp: '2024-03-16 09:20:00'}]->(p2),
           (bob)-[:LIKED {timestamp: '2024-03-16 14:30:00'}]->(p2)
$$) as (result agtype);

EOF
echo "✓ Graph database created successfully!"
echo ""

# Create vector database and populate with data
echo "Creating 'vector' database with sample embeddings..."
docker exec -i light-postgres psql -U postgres -P pager=off << 'EOF'
-- Create vector database
CREATE DATABASE vector;
\c vector

-- Enable PGVector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Create documents table with embeddings
CREATE TABLE documents (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    content TEXT,
    category TEXT,
    embedding vector(5),  -- Using 5D vectors for demo
    created_at TIMESTAMP DEFAULT NOW()
);

-- Insert sample documents with embeddings
INSERT INTO documents (title, content, category, embedding) VALUES
    ('Machine Learning Basics', 'Introduction to supervised and unsupervised learning', 'AI', '[0.8, 0.9, 0.2, 0.1, 0.3]'),
    ('Deep Learning Guide', 'Neural networks and deep learning fundamentals', 'AI', '[0.85, 0.88, 0.25, 0.15, 0.28]'),
    ('Python Programming', 'Getting started with Python for beginners', 'Programming', '[0.3, 0.2, 0.9, 0.8, 0.1]'),
    ('JavaScript Essentials', 'Core concepts of JavaScript programming', 'Programming', '[0.25, 0.18, 0.92, 0.82, 0.12]'),
    ('Data Structures', 'Arrays, linked lists, trees, and graphs explained', 'Computer Science', '[0.5, 0.4, 0.7, 0.6, 0.3]'),
    ('Database Design', 'Principles of relational database design', 'Database', '[0.4, 0.3, 0.5, 0.5, 0.7]'),
    ('SQL Tutorial', 'Learn SQL from scratch', 'Database', '[0.38, 0.28, 0.52, 0.48, 0.72]'),
    ('Cloud Computing', 'Introduction to AWS, Azure, and GCP', 'Cloud', '[0.6, 0.5, 0.3, 0.2, 0.6]'),
    ('Docker Containers', 'Containerization with Docker', 'DevOps', '[0.55, 0.45, 0.4, 0.3, 0.65]'),
    ('AI Ethics', 'Ethical considerations in artificial intelligence', 'AI', '[0.75, 0.8, 0.15, 0.1, 0.4]');

-- Create products table with embeddings
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    price DECIMAL(10, 2),
    category TEXT,
    embedding vector(4),  -- 4D vectors for product features
    stock INTEGER
);

-- Insert sample products
INSERT INTO products (name, description, price, category, embedding, stock) VALUES
    ('Laptop Pro 15', '15-inch professional laptop with 16GB RAM', 1299.99, 'Electronics', '[0.9, 0.8, 0.2, 0.3]', 45),
    ('Wireless Mouse', 'Ergonomic wireless mouse with USB receiver', 29.99, 'Electronics', '[0.85, 0.75, 0.25, 0.35]', 120),
    ('USB-C Hub', '7-in-1 USB-C hub with HDMI and SD card reader', 49.99, 'Electronics', '[0.88, 0.78, 0.22, 0.32]', 78),
    ('Running Shoes', 'Comfortable running shoes for daily exercise', 89.99, 'Sports', '[0.2, 0.3, 0.9, 0.8]', 65),
    ('Yoga Mat', 'Non-slip yoga mat with carrying strap', 34.99, 'Sports', '[0.15, 0.25, 0.92, 0.85]', 92),
    ('Coffee Maker', 'Programmable coffee maker with thermal carafe', 79.99, 'Kitchen', '[0.3, 0.5, 0.3, 0.6]', 38),
    ('Blender', 'High-speed blender for smoothies and soups', 69.99, 'Kitchen', '[0.28, 0.48, 0.32, 0.62]', 54),
    ('Office Chair', 'Ergonomic office chair with lumbar support', 249.99, 'Furniture', '[0.5, 0.6, 0.4, 0.5]', 28),
    ('Standing Desk', 'Adjustable height standing desk', 399.99, 'Furniture', '[0.52, 0.58, 0.42, 0.48]', 15),
    ('Headphones', 'Noise-cancelling wireless headphones', 199.99, 'Electronics', '[0.87, 0.77, 0.23, 0.33]', 67);

-- Create users table for recommendations
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username TEXT NOT NULL,
    email TEXT,
    preference_vector vector(5),  -- User preference embedding
    created_at TIMESTAMP DEFAULT NOW()
);

-- Insert sample users with preference embeddings
INSERT INTO users (username, email, preference_vector) VALUES
    ('tech_enthusiast', 'tech@example.com', '[0.9, 0.8, 0.3, 0.2, 0.4]'),
    ('code_ninja', 'ninja@example.com', '[0.4, 0.3, 0.9, 0.85, 0.2]'),
    ('data_scientist', 'data@example.com', '[0.8, 0.7, 0.5, 0.4, 0.5]'),
    ('cloudmaster', 'cloud@example.com', '[0.6, 0.5, 0.4, 0.3, 0.7]'),
    ('ai_researcher', 'ai@example.com', '[0.85, 0.9, 0.2, 0.15, 0.35]');

-- Create indexes for faster similarity search
CREATE INDEX ON documents USING ivfflat (embedding vector_cosine_ops) WITH (lists = 10);
CREATE INDEX ON products USING ivfflat (embedding vector_cosine_ops) WITH (lists = 10);
CREATE INDEX ON users USING ivfflat (preference_vector vector_cosine_ops) WITH (lists = 5);

EOF
echo "✓ Vector database created successfully!"
echo ""

echo "=== Summary ==="
echo ""
echo "📊 Graph Database (social_network):"
echo "   - 5 Users (Alice, Bob, Charlie, Diana, Eve)"
echo "   - 3 Posts with content"
echo "   - FOLLOWS relationships between users"
echo "   - LIKED relationships on posts"
echo ""
echo "🔍 Vector Database Tables:"
echo "   - documents: 10 technical articles with 5D embeddings"
echo "   - products: 10 products with 4D embeddings"
echo "   - users: 5 users with preference vectors"
echo ""
echo "=== Connection Examples ==="
echo ""
echo "Connect to graph database:"
echo "  docker exec -it light-postgres psql -U postgres -d graph"
echo ""
echo "Connect to vector database:"
echo "  docker exec -it light-postgres psql -U postgres -d vector"
echo ""
