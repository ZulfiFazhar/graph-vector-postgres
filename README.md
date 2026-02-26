# Light PostgreSQL with AGE & PGVector

A lightweight PostgreSQL Docker image with pre-installed extensions for graph database (AGE) and vector similarity search (PGVector).

## 🚀 Main Features

This PostgreSQL image (`zulfifazhar/light-postgres:latest`) comes with two powerful extensions:

### 1. **Apache AGE (A Graph Extension)**

- Graph database functionality in PostgreSQL
- Cypher query language support (Neo4j compatible)
- Create nodes, relationships, and complex graph patterns
- Ideal for social networks, knowledge graphs, recommendation systems

### 2. **PGVector**

- Vector similarity search capabilities
- Store and query high-dimensional vectors
- Support for cosine distance, L2 distance, and inner product
- Perfect for AI/ML applications, embeddings, and semantic search

## 📋 Prerequisites

- Docker installed on your system
- Docker Compose v3.8 or higher
- Git Bash or WSL (for Windows users to run bash scripts)

## 🛠️ Quick Start

### 1. Start the Database

Run the setup script to start PostgreSQL and verify extensions:

```bash
# On Linux/Mac or Git Bash/WSL on Windows
./setup.sh
```

Or manually with Docker Compose:

```powershell
# Start the container
docker-compose up -d

# Check if running
docker ps
```

### 2. Create Sample Databases (Optional)

Create pre-populated `graph` and `vector` databases with dummy data:

```bash
# Run the dummy data setup script
./setup-dummy-data.sh
```

This creates:

- **Graph Database**: Social network with users, posts, follows, and likes
- **Vector Database**: Documents, products, and users with embeddings

See [example-queries.md](example-queries.md) for sample queries.

### 3. Connect to PostgreSQL

```bash
# Using Docker exec
docker exec -it light-postgres psql -U postgres

# Using psql client (if installed locally)
psql -h localhost -p 5442 -U postgres
```

**Connection Details:**

- **Host:** localhost
- **Port:** 5442
- **User:** postgres
- **Password:** postgres_root
- **Database:** postgres

## 📖 Usage Examples

### AGE Extension - Graph Database

#### 1. Load AGE Extension

```sql
-- Create and load the extension
CREATE EXTENSION IF NOT EXISTS age;
LOAD 'age';
SET search_path = ag_catalog, "$user", public;
```

#### 2. Create a Graph

```sql
-- Create a new graph
SELECT * FROM ag_catalog.create_graph('social_network');
```

#### 3. Insert Nodes and Relationships

```sql
-- Create users (nodes)
SELECT * FROM cypher('social_network', $$
    CREATE (u1:User {name: 'Alice', age: 25}),
           (u2:User {name: 'Bob', age: 30}),
           (u3:User {name: 'Charlie', age: 28})
    RETURN u1, u2, u3
$$) as (u1 agtype, u2 agtype, u3 agtype);

-- Create relationships
SELECT * FROM cypher('social_network', $$
    MATCH (u1:User {name: 'Alice'}), (u2:User {name: 'Bob'})
    CREATE (u1)-[:FOLLOWS]->(u2)
$$) as (result agtype);
```

#### 4. Query Graph Data

```sql
-- Find all users
SELECT * FROM cypher('social_network', $$
    MATCH (u:User)
    RETURN u.name, u.age
$$) as (name agtype, age agtype);

-- Find relationships
SELECT * FROM cypher('social_network', $$
    MATCH (u1:User)-[:FOLLOWS]->(u2:User)
    RETURN u1.name, u2.name
$$) as (follower agtype, following agtype);

-- Complex pattern matching
SELECT * FROM cypher('social_network', $$
    MATCH (u:User)-[:FOLLOWS*1..2]->(friend:User)
    WHERE u.name = 'Alice'
    RETURN DISTINCT friend.name
$$) as (friend_name agtype);
```

#### 5. Delete Graph

```sql
-- Drop the graph (cascade removes all data)
SELECT * FROM ag_catalog.drop_graph('social_network', true);
```

### PGVector Extension - Vector Similarity Search

#### 1. Enable PGVector

```sql
-- Create the extension
CREATE EXTENSION IF NOT EXISTS vector;
```

#### 2. Create Table with Vector Column

```sql
-- Create table for storing embeddings
CREATE TABLE documents (
    id BIGSERIAL PRIMARY KEY,
    title TEXT,
    content TEXT,
    embedding vector(1536)  -- OpenAI embedding size
);

-- Create index for faster similarity search
CREATE INDEX ON documents USING ivfflat (embedding vector_cosine_ops);
```

#### 3. Insert Vector Data

```sql
-- Insert sample embeddings
INSERT INTO documents (title, content, embedding) VALUES
    ('AI Introduction', 'Machine learning basics', '[0.1, 0.2, 0.3, ...]'),
    ('Database Guide', 'PostgreSQL tutorial', '[0.4, 0.5, 0.6, ...]'),
    ('Graph Theory', 'Network analysis', '[0.2, 0.3, 0.4, ...]');

-- Simple 3D vectors for testing
CREATE TABLE test_vectors (
    id BIGSERIAL PRIMARY KEY,
    name TEXT,
    embedding vector(3)
);

INSERT INTO test_vectors (name, embedding) VALUES
    ('Point A', '[1, 2, 3]'),
    ('Point B', '[4, 5, 6]'),
    ('Point C', '[1, 1, 1]');
```

#### 4. Similarity Search

```sql
-- Find nearest neighbors using cosine distance
SELECT name, embedding <=> '[2, 2, 2]' AS distance
FROM test_vectors
ORDER BY distance
LIMIT 3;

-- L2 distance (Euclidean)
SELECT name, embedding <-> '[2, 2, 2]' AS distance
FROM test_vectors
ORDER BY distance
LIMIT 3;

-- Inner product
SELECT name, embedding <#> '[2, 2, 2]' AS distance
FROM test_vectors
ORDER BY distance
LIMIT 3;
```

#### 5. Distance Operators

- `<->` - L2 distance (Euclidean)
- `<#>` - Inner product
- `<=>` - Cosine distance

## 🔧 Management Commands

### Container Management

```bash
# Start container
docker-compose up -d

# Stop container
docker-compose down

# View logs
docker logs light-postgres

# Restart container
docker-compose restart

# Remove container and volumes
docker-compose down -v
```

### Database Backup & Restore

```bash
# Backup database
docker exec light-postgres pg_dump -U postgres > backup.sql

# Restore database
docker exec -i light-postgres psql -U postgres < backup.sql

# Backup specific database
docker exec light-postgres pg_dump -U postgres -d mydb > mydb_backup.sql
```

## 🧪 Testing Extensions

Run the included setup script to automatically test both extensions:

```bash
./setup.sh
```

The script will:

1. Start the PostgreSQL container
2. Wait for database to be ready
3. Test AGE extension with sample graph operations
4. Test PGVector with sample vector operations
5. Clean up test data
6. Display connection information

## 🎯 Sample Databases

Two pre-configured databases with realistic dummy data are available for testing and learning.

### Graph Database - Social Network

A complete social network graph with:

**Nodes:**

- 5 Users with profiles (name, age, city, interests)
- 3 Posts with content and engagement metrics

**Relationships:**

- `FOLLOWS` - User connections with timestamps
- `POSTED` - User-to-Post authorship
- `LIKED` - Post engagement tracking

**Example Queries:**

```bash
# Connect to graph database
docker exec -it light-postgres psql -U postgres -d graph
```

```sql
-- Setup
LOAD 'age';
SET search_path = ag_catalog, "$user", public;

-- Find Alice's followers
SELECT *
FROM cypher('social_network', $$
    MATCH (u:User)-[:FOLLOWS]->(alice:User {name: 'Alice Johnson'})
    RETURN u.name, u.city
$$) as (follower agtype, city agtype);
```

### Vector Database - Content & Products

Three tables with embeddings for similarity search:

**Tables:**

1. **Documents** (10 articles)
   - Technical content with 5D embeddings
   - Categories: AI, Programming, Database, Cloud, DevOps
   - Full-text content and metadata

2. **Products** (10 items)
   - E-commerce products with 4D feature vectors
   - Categories: Electronics, Sports, Kitchen, Furniture
   - Price, stock, and descriptions

3. **Users** (5 profiles)
   - User preference vectors (5D)
   - Matched to documents for personalized recommendations

**Example Queries:**

```bash
# Connect to vector database
docker exec -it light-postgres psql -U postgres -d vector
```

```sql
-- Find similar documents using cosine similarity
SELECT
    title,
    category,
    embedding <=> '[0.85, 0.9, 0.2, 0.1, 0.25]' as similarity
FROM documents
ORDER BY similarity
LIMIT 5;

-- Product recommendations based on user preferences
SELECT
    u.username,
    p.name,
    p.price,
    u.preference_vector <=> p.embedding as match_score
FROM users u
CROSS JOIN products p
WHERE u.username = 'tech_enthusiast'
ORDER BY match_score
LIMIT 5;
```

**Setup:**

```bash
./setup-dummy-data.sh
```

**Detailed Query Examples:**
See [example-queries.md](example-queries.md) for 30+ ready-to-use queries including:

- Social network analytics
- Friend recommendations
- Document similarity search
- Product recommendations
- User preference matching
- Advanced aggregations

## 📊 Use Cases

### AGE Extension

- Social networks and friend recommendations
- Fraud detection networks
- Knowledge graphs and semantic networks
- Recommendation engines
- Network topology analysis
- Supply chain management

### PGVector Extension

- Semantic search and document similarity
- AI-powered recommendation systems
- Image similarity search
- Chatbot and RAG (Retrieval Augmented Generation)
- Anomaly detection
- Clustering and classification

## 🐛 Troubleshooting

### Container won't start

```bash
# Check if port 5442 is already in use
netstat -an | findstr 5442  # Windows
lsof -i :5442               # Linux/Mac

# Change port in docker-compose.yaml if needed
```

### Extension not found

```sql
-- List available extensions
SELECT * FROM pg_available_extensions WHERE name IN ('age', 'vector');

-- Check installed extensions
\dx
```

### Connection refused

```bash
# Check container status
docker ps -a

# Check logs for errors
docker logs light-postgres

# Verify PostgreSQL is ready
docker exec light-postgres pg_isready -U postgres
```

### AGE queries not working

```sql
-- Make sure to load AGE and set search path
LOAD 'age';
SET search_path = ag_catalog, "$user", public;
```

## 📚 Additional Resources

- [Apache AGE Documentation](https://age.apache.org/age-manual/master/index.html)
- [PGVector GitHub](https://github.com/pgvector/pgvector)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Cypher Query Language](https://neo4j.com/docs/cypher-manual/current/)

## 📝 Configuration

### Environment Variables

You can customize the database by editing `docker-compose.yaml`:

```yaml
environment:
  POSTGRES_USER: postgres # Change default user
  POSTGRES_PASSWORD: postgres_root # Change password
  POSTGRES_DB: mydb # Create specific database
```

### Port Mapping

Current mapping: `5442:5432` (host:container)

To change the host port, edit the `docker-compose.yaml`:

```yaml
ports:
  - "5433:5432" # Use port 5433 on host
```

## ⚠️ Security Notes

- **Change default password** in production environments
- Use **environment files** (.env) for sensitive data
- Enable **SSL/TLS** for remote connections
- Implement **network policies** for container isolation
- Regular **security updates** and patches

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This setup is provided as-is for development and testing purposes.

---

**Happy Coding!** 🎉
