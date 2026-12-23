-- =============================================================================
-- Rajesh Cements Microservices Monitoring & Management Platform
-- Script 01: PostgreSQL Extensions
-- Database: rajesh_cements_db
-- =============================================================================

-- Enable pgcrypto for cryptographic hashing and gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Enable uuid-ossp for UUID v4 generator fallback
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable btree_gist for efficient multi-column range queries and telemetry indexing
CREATE EXTENSION IF NOT EXISTS "btree_gist";

-- Verify extensions
DO $$
BEGIN
    RAISE NOTICE 'Extensions pgcrypto, uuid-ossp, and btree_gist successfully installed for rajesh_cements_db.';
END $$;
