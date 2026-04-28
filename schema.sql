-- Estructura Definitiva BetterLife
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE UserAccount (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    is_member BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE UserProfile (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES UserAccount(id) ON DELETE CASCADE,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    date_of_birth DATE
);

CREATE TABLE BodyMetrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES UserAccount(id) ON DELETE CASCADE,
    weight DECIMAL(5,2),
    body_fat_pct DECIMAL(4,2),
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Injury (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES UserAccount(id),
    body_part VARCHAR(100),
    severity INT CHECK (severity BETWEEN 1 AND 10),
    start_date DATE
);