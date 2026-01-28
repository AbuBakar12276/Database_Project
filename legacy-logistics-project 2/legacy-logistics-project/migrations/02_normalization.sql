DROP TABLE IF EXISTS shipments CASCADE;
DROP TABLE IF EXISTS truck_telemetry CASCADE;
DROP TABLE IF EXISTS finance_invoices CASCADE;
DROP TABLE IF EXISTS drivers CASCADE;
DROP TABLE IF EXISTS trucks CASCADE;
DROP TABLE IF EXISTS countries CASCADE;
DROP TABLE IF EXISTS shipment_status CASCADE;

CREATE TABLE countries (
    id SERIAL PRIMARY KEY,
    country_code VARCHAR(3) UNIQUE NOT NULL,
    country_name VARCHAR(100) NOT NULL
);

CREATE TABLE shipment_status (
    id SERIAL PRIMARY KEY,
    status_code VARCHAR(50) UNIQUE NOT NULL,
    status_description TEXT
);


CREATE TABLE drivers (
    id SERIAL PRIMARY KEY,
    driver_license_number VARCHAR(50) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_drivers_license ON drivers(driver_license_number);

CREATE TABLE trucks (
    id SERIAL PRIMARY KEY,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    make VARCHAR(50),
    model VARCHAR(50),
    year INT,
    vin VARCHAR(17) UNIQUE,
    capacity_kg INT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_trucks_license_plate ON trucks(license_plate);


CREATE TABLE shipments (
    id SERIAL PRIMARY KEY,
    tracking_uuid UUID UNIQUE NOT NULL DEFAULT gen_random_uuid(),

    driver_id INT REFERENCES drivers(id) ON DELETE SET NULL,
    truck_id INT REFERENCES trucks(id) ON DELETE SET NULL,
    origin_country_id INT REFERENCES countries(id) ON DELETE RESTRICT,
    destination_country_id INT REFERENCES countries(id) ON DELETE RESTRICT,
    status_id INT REFERENCES shipment_status(id) ON DELETE RESTRICT,
    
  
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    estimated_delivery TIMESTAMP,
    actual_delivery TIMESTAMP
);


CREATE INDEX idx_shipments_tracking_uuid ON shipments(tracking_uuid);
CREATE INDEX idx_shipments_created_at ON shipments(created_at);
CREATE INDEX idx_shipments_status_id ON shipments(status_id);
CREATE INDEX idx_shipments_driver_id ON shipments(driver_id);
CREATE INDEX idx_shipments_truck_id ON shipments(truck_id);


CREATE TABLE truck_telemetry (
    id BIGSERIAL PRIMARY KEY,
    truck_id INT NOT NULL REFERENCES trucks(id) ON DELETE CASCADE,
    
    
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    elevation INT,
    
  
    speed SMALLINT CHECK (speed >= 0 AND speed <= 300),
    engine_temp DECIMAL(5, 2),
    fuel_level DECIMAL(5, 2) CHECK (fuel_level >= 0 AND fuel_level <= 100),
    

    recorded_at TIMESTAMP NOT NULL DEFAULT NOW()
);


CREATE INDEX idx_telemetry_truck_time ON truck_telemetry(truck_id, recorded_at DESC);
CREATE INDEX idx_telemetry_recorded_at ON truck_telemetry(recorded_at DESC);

CREATE TABLE finance_invoices (
    id SERIAL PRIMARY KEY,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    shipment_id INT REFERENCES shipments(id) ON DELETE CASCADE,
    

    currency VARCHAR(3) DEFAULT 'USD',
    subtotal DECIMAL(12, 2) NOT NULL,
    tax_amount DECIMAL(12, 2) DEFAULT 0,
    total_amount DECIMAL(12, 2) NOT NULL,
    

    issued_date DATE NOT NULL,
    due_date DATE,
    paid_date DATE,
    
 
    payment_status VARCHAR(20) DEFAULT 'pending',
    
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_invoices_shipment_id ON finance_invoices(shipment_id);
CREATE INDEX idx_invoices_issued_date ON finance_invoices(issued_date);
CREATE INDEX idx_invoices_payment_status ON finance_invoices(payment_status);

CREATE TABLE invoice_line_items (
    id SERIAL PRIMARY KEY,
    invoice_id INT NOT NULL REFERENCES finance_invoices(id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    quantity DECIMAL(10, 2) DEFAULT 1,
    unit_price DECIMAL(12, 2) NOT NULL,
    line_total DECIMAL(12, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_line_items_invoice_id ON invoice_line_items(invoice_id);
--do normalization