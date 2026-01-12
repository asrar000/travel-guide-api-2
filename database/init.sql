-- Create flights table
CREATE TABLE IF NOT EXISTS flights (
    id SERIAL PRIMARY KEY,
    flight_name VARCHAR(255) NOT NULL,
    flight_number VARCHAR(50),
    airline_code VARCHAR(10),
    departure_airport VARCHAR(255) NOT NULL,
    arrival_airport VARCHAR(255) NOT NULL,
    departure_time TIMESTAMP NOT NULL,
    arrival_time TIMESTAMP NOT NULL,
    flight_logo TEXT,
    fare DECIMAL(10, 2),
    currency VARCHAR(10) DEFAULT 'USD',
    location_country VARCHAR(100),
    city VARCHAR(100),
    airport_id VARCHAR(100),
    flight_token TEXT,
    duration_minutes INTEGER,
    stops INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create attractions table
CREATE TABLE IF NOT EXISTS attractions (
    id SERIAL PRIMARY KEY,
    attraction_name VARCHAR(255) NOT NULL,
    attraction_slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    additional_info JSONB,
    cancellation_policy TEXT,
    images TEXT[],
    price DECIMAL(10, 2),
    currency VARCHAR(10) DEFAULT 'USD',
    whats_includes TEXT[],
    country VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address TEXT,
    rating DECIMAL(3, 2),
    total_reviews INTEGER DEFAULT 0,
    location_slug VARCHAR(255),
    categories TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX idx_flights_location ON flights(location_country, city);
CREATE INDEX idx_flights_dates ON flights(departure_time, arrival_time);
CREATE INDEX idx_attractions_location ON attractions(country, city);
CREATE INDEX idx_attractions_slug ON attractions(attraction_slug);
CREATE INDEX idx_flights_departure ON flights(departure_airport);
CREATE INDEX idx_flights_arrival ON flights(arrival_airport);
