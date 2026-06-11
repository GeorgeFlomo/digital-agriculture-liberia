-- =============================================
-- DIGITAL AGRICULTURE LIBERIA - POSTGRESQL SCHEMA
-- =============================================

-- Create database (run separately in pgAdmin)
-- CREATE DATABASE liberia_agriculture;

-- Connect to database
-- \c liberia_agriculture;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- CORE TABLES
-- =============================================

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
    role VARCHAR(50) DEFAULT 'farmer' CHECK (role IN ('farmer', 'extension_agent', 'moa_staff', 'partner', 'admin')),
    county VARCHAR(100),
    district VARCHAR(100),
    village VARCHAR(100),
    profile_image VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Farmers extended profile
CREATE TABLE IF NOT EXISTS farmers (
    id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    national_id VARCHAR(50) UNIQUE,
    cooperative VARCHAR(100),
    farm_size DECIMAL(10, 2),
    farm_size_unit VARCHAR(10) DEFAULT 'hectares' CHECK (farm_size_unit IN ('hectares', 'acres')),
    main_crops JSONB,
    livestock JSONB,
    bank_account VARCHAR(50),
    bank_name VARCHAR(100),
    extension_agent_id INTEGER REFERENCES users(id),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    registration_date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Commodities catalog
CREATE TABLE IF NOT EXISTS commodities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    sub_category VARCHAR(50),
    unit VARCHAR(20) DEFAULT 'kg',
    typical_price_range_min DECIMAL(10, 2),
    typical_price_range_max DECIMAL(10, 2),
    growing_season_start VARCHAR(20),
    growing_season_end VARCHAR(20),
    days_to_maturity INTEGER,
    description TEXT,
    image_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Market centers
CREATE TABLE IF NOT EXISTS market_centers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    county_id INTEGER,
    county_name VARCHAR(100),
    district VARCHAR(100),
    location VARCHAR(255),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    contact_phone VARCHAR(20),
    contact_email VARCHAR(100),
    operating_hours VARCHAR(100),
    days_of_operation VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Market prices
CREATE TABLE IF NOT EXISTS market_prices (
    id SERIAL PRIMARY KEY,
    market_id INTEGER NOT NULL REFERENCES market_centers(id) ON DELETE CASCADE,
    commodity_id INTEGER NOT NULL REFERENCES commodities(id) ON DELETE CASCADE,
    price_per_unit DECIMAL(10, 2) NOT NULL,
    unit VARCHAR(20) DEFAULT 'kg',
    wholesale_price DECIMAL(10, 2),
    retail_price DECIMAL(10, 2),
    reporter_name VARCHAR(100),
    reporter_phone VARCHAR(20),
    reporter_type VARCHAR(20) CHECK (reporter_type IN ('trader', 'extension_agent', 'moa_staff', 'farmer')),
    notes TEXT,
    recorded_date DATE NOT NULL,
    recorded_time TIME,
    reported_by INTEGER REFERENCES users(id),
    is_verified BOOLEAN DEFAULT FALSE,
    verified_by INTEGER REFERENCES users(id),
    verified_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- PRODUCTION MANAGEMENT
-- =============================================

-- Crop planting records
CREATE TABLE IF NOT EXISTS crop_planting (
    id SERIAL PRIMARY KEY,
    farmer_id INTEGER NOT NULL REFERENCES farmers(id),
    commodity_id INTEGER NOT NULL REFERENCES commodities(id),
    planting_date DATE NOT NULL,
    planted_area_hectares DECIMAL(10, 2),
    seed_quantity_kg DECIMAL(10, 2),
    seed_source VARCHAR(100),
    seed_variety VARCHAR(100),
    planting_method VARCHAR(50),
    spacing_rows_cm INTEGER,
    spacing_plants_cm INTEGER,
    fertilizer_type VARCHAR(100),
    fertilizer_quantity_kg DECIMAL(10, 2),
    fertilizer_application_date DATE,
    irrigation_method VARCHAR(50),
    irrigation_frequency VARCHAR(50),
    pesticide_used VARCHAR(100),
    pesticide_application_date DATE,
    expected_harvest_date DATE,
    expected_yield_per_ha DECIMAL(10, 2),
    actual_yield_kg DECIMAL(10, 2),
    harvest_date DATE,
    post_harvest_loss_kg DECIMAL(10, 2),
    loss_percentage DECIMAL(5, 2),
    notes TEXT,
    status VARCHAR(20) DEFAULT 'planted' CHECK (status IN ('planned', 'planted', 'growing', 'harvested', 'failed')),
    recorded_by INTEGER REFERENCES users(id),
    recorded_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- PEST & DISEASE MANAGEMENT
-- =============================================

-- Pest/Disease outbreaks
CREATE TABLE IF NOT EXISTS pest_outbreaks (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(20) DEFAULT 'pest' CHECK (type IN ('pest', 'disease', 'weed')),
    severity VARCHAR(20) DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'severe')),
    affected_crops JSONB,
    affected_area_hectares DECIMAL(10, 2),
    county VARCHAR(100),
    district VARCHAR(100),
    village VARCHAR(100),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    description TEXT,
    symptoms TEXT,
    image_url VARCHAR(255),
    reported_by INTEGER REFERENCES users(id),
    reported_by_phone VARCHAR(20),
    reported_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'contained', 'resolved')),
    contained_date DATE,
    resolved_date DATE
);

-- =============================================
-- WEATHER & CLIMATE
-- =============================================

-- Weather data
CREATE TABLE IF NOT EXISTS weather_data (
    id SERIAL PRIMARY KEY,
    county VARCHAR(100),
    district VARCHAR(100),
    recorded_date DATE,
    temperature_max DECIMAL(5, 2),
    temperature_min DECIMAL(5, 2),
    rainfall_mm DECIMAL(8, 2),
    humidity INTEGER,
    wind_speed DECIMAL(5, 2),
    wind_direction VARCHAR(10),
    solar_radiation DECIMAL(8, 2),
    atmospheric_pressure DECIMAL(8, 2),
    weather_condition VARCHAR(50),
    source VARCHAR(50),
    recorded_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Weather forecasts table (FIXED: was missing)
CREATE TABLE IF NOT EXISTS weather_forecasts (
    id SERIAL PRIMARY KEY,
    county VARCHAR(100),
    forecast_date DATE,
    temperature_max DECIMAL(5, 2),
    temperature_min DECIMAL(5, 2),
    rainfall_mm DECIMAL(8, 2),
    humidity INTEGER,
    wind_speed DECIMAL(5, 2),
    weather_condition VARCHAR(50),
    advisory_message TEXT,
    confidence_level DECIMAL(3, 2),
    source VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Climate advisories table (FIXED: was missing)
CREATE TABLE IF NOT EXISTS climate_advisories (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200),
    message TEXT,
    advisory_type VARCHAR(20) CHECK (advisory_type IN ('drought', 'flood', 'heat', 'rain', 'wind', 'general')),
    severity VARCHAR(20) CHECK (severity IN ('info', 'warning', 'alert', 'emergency')),
    affected_counties JSONB,
    start_date DATE,
    end_date DATE,
    recommended_actions TEXT,
    created_by INTEGER REFERENCES users(id),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- =============================================
-- SUBSIDY MANAGEMENT
-- =============================================

-- Subsidy programs
CREATE TABLE IF NOT EXISTS subsidy_programs (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    program_type VARCHAR(20) CHECK (program_type IN ('fertilizer', 'seed', 'equipment', 'training', 'insurance')),
    description TEXT,
    eligibility_criteria JSONB,
    application_start_date DATE,
    application_end_date DATE,
    budget_amount DECIMAL(15, 2),
    allocated_amount DECIMAL(15, 2),
    max_per_farmer DECIMAL(10, 2),
    is_active BOOLEAN DEFAULT TRUE,
    created_by INTEGER REFERENCES users(id),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Subsidy applications
CREATE TABLE IF NOT EXISTS subsidy_applications (
    id SERIAL PRIMARY KEY,
    program_id INTEGER NOT NULL REFERENCES subsidy_programs(id),
    farmer_id INTEGER NOT NULL REFERENCES farmers(id),
    requested_amount DECIMAL(10, 2),
    requested_items JSONB,
    farm_size DECIMAL(10, 2),
    previous_participation BOOLEAN DEFAULT FALSE,
    bank_account VARCHAR(50),
    bank_name VARCHAR(100),
    supporting_documents JSONB,
    application_date DATE DEFAULT CURRENT_DATE,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'disbursed')),
    reviewed_by INTEGER REFERENCES users(id),
    review_date DATE,
    review_notes TEXT,
    disbursement_date DATE,
    disbursement_reference VARCHAR(100)
);

-- Fertilizer distribution table (FIXED: was missing)
CREATE TABLE IF NOT EXISTS fertilizer_distribution (
    id SERIAL PRIMARY KEY,
    farmer_id INTEGER NOT NULL REFERENCES farmers(id),
    fertilizer_type VARCHAR(100),
    quantity_kg DECIMAL(10, 2),
    distribution_center VARCHAR(100),
    distribution_date DATE,
    batch_number VARCHAR(50),
    expiry_date DATE,
    distributed_by INTEGER REFERENCES users(id),
    received_by VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- EQUIPMENT MANAGEMENT (FIXED: completely missing)
-- =============================================

-- Agricultural equipment
CREATE TABLE IF NOT EXISTS agricultural_equipment (
    id SERIAL PRIMARY KEY,
    equipment_type VARCHAR(50),
    brand VARCHAR(100),
    model VARCHAR(100),
    year_manufactured INTEGER,
    capacity VARCHAR(50),
    fuel_type VARCHAR(20),
    hourly_rate DECIMAL(10, 2),
    daily_rate DECIMAL(10, 2),
    owner_type VARCHAR(20) CHECK (owner_type IN ('individual', 'cooperative', 'government')),
    owner_id INTEGER,
    location_latitude DECIMAL(10, 8),
    location_longitude DECIMAL(11, 8),
    purchase_date DATE,
    purchase_price DECIMAL(12, 2),
    registration_date DATE,
    last_maintenance_date DATE,
    next_maintenance_due DATE,
    status VARCHAR(20) DEFAULT 'available' CHECK (status IN ('available', 'hired', 'maintenance', 'retired')),
    registered_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Equipment hire requests
CREATE TABLE IF NOT EXISTS equipment_hire_requests (
    id SERIAL PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES agricultural_equipment(id),
    requester_id INTEGER NOT NULL REFERENCES users(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    purpose TEXT,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'completed', 'cancelled')),
    request_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_by INTEGER REFERENCES users(id),
    approval_date TIMESTAMP,
    completed_date DATE,
    rating INTEGER,
    feedback TEXT
);

-- =============================================
-- EXTENSION SERVICES (FIXED: was missing)
-- =============================================

-- Extension reports
CREATE TABLE IF NOT EXISTS extension_reports (
    id SERIAL PRIMARY KEY,
    agent_id INTEGER NOT NULL REFERENCES users(id),
    farmer_id INTEGER REFERENCES farmers(id),
    visit_date DATE,
    report_type VARCHAR(50),
    topics_covered JSONB,
    recommendations TEXT,
    farmer_feedback TEXT,
    photos JSONB,
    location_latitude DECIMAL(10, 8),
    location_longitude DECIMAL(11, 8),
    report_content TEXT,
    status VARCHAR(20) DEFAULT 'submitted' CHECK (status IN ('draft', 'submitted', 'approved')),
    submitted_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_by INTEGER REFERENCES users(id),
    approval_date TIMESTAMP
);

-- Training sessions
CREATE TABLE IF NOT EXISTS training_sessions (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200),
    description TEXT,
    training_type VARCHAR(50),
    trainer_name VARCHAR(100),
    venue VARCHAR(255),
    county VARCHAR(100),
    district VARCHAR(100),
    start_date TIMESTAMP,
    end_date TIMESTAMP,
    capacity INTEGER,
    registered_count INTEGER DEFAULT 0,
    materials JSONB,
    cost DECIMAL(10, 2),
    is_free BOOLEAN DEFAULT TRUE,
    created_by INTEGER REFERENCES users(id),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Training registrations
CREATE TABLE IF NOT EXISTS training_registrations (
    id SERIAL PRIMARY KEY,
    training_id INTEGER NOT NULL REFERENCES training_sessions(id),
    farmer_id INTEGER NOT NULL REFERENCES farmers(id),
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    attendance_status VARCHAR(20) DEFAULT 'registered' CHECK (attendance_status IN ('registered', 'attended', 'absent', 'cancelled')),
    certificate_issued BOOLEAN DEFAULT FALSE,
    feedback_rating INTEGER,
    feedback_text TEXT,
    UNIQUE(training_id, farmer_id)
);

-- =============================================
-- FOOD SECURITY (FIXED: was missing)
-- =============================================

-- Food security assessments
CREATE TABLE IF NOT EXISTS food_security_assessments (
    id SERIAL PRIMARY KEY,
    household_id INTEGER NOT NULL REFERENCES users(id),
    assessment_date DATE,
    household_size INTEGER,
    food_consumption_score INTEGER,
    food_consumption_category VARCHAR(20) CHECK (food_consumption_category IN ('poor', 'borderline', 'acceptable')),
    coping_strategy_index INTEGER,
    months_inadequate_food INTEGER,
    dietary_diversity_score INTEGER,
    children_under_five INTEGER,
    children_malnourished INTEGER,
    pregnant_women_count INTEGER,
    pregnant_women_malnourished INTEGER,
    food_stocks_months DECIMAL(3, 1),
    meal_frequency_per_day INTEGER,
    security_level VARCHAR(30) CHECK (security_level IN ('secure', 'moderately_insecure', 'severely_insecure')),
    recommendations TEXT,
    assessed_by INTEGER REFERENCES users(id),
    next_assessment_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Food relief distributions
CREATE TABLE IF NOT EXISTS food_relief_distributions (
    id SERIAL PRIMARY KEY,
    beneficiary_id INTEGER NOT NULL REFERENCES users(id),
    distribution_date DATE,
    food_items JSONB,
    total_kg DECIMAL(10, 2),
    distribution_center VARCHAR(100),
    program_name VARCHAR(100),
    distributed_by INTEGER REFERENCES users(id),
    received_by_signature VARCHAR(255),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- TRAINING CONTENT (FIXED: was missing)
-- =============================================

-- Training content library
CREATE TABLE IF NOT EXISTS training_content (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    category VARCHAR(50),
    sub_category VARCHAR(50),
    content_type VARCHAR(20) CHECK (content_type IN ('video', 'document', 'audio', 'interactive', 'infographic')),
    difficulty_level VARCHAR(20) CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')),
    language VARCHAR(20) DEFAULT 'English',
    duration_minutes INTEGER,
    file_url VARCHAR(255),
    thumbnail_url VARCHAR(255),
    view_count INTEGER DEFAULT 0,
    like_count INTEGER DEFAULT 0,
    is_published BOOLEAN DEFAULT TRUE,
    published_date DATE,
    uploaded_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User content progress
CREATE TABLE IF NOT EXISTS user_content_progress (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    content_id INTEGER NOT NULL REFERENCES training_content(id),
    progress_percentage INTEGER DEFAULT 0,
    completed BOOLEAN DEFAULT FALSE,
    completed_date TIMESTAMP,
    last_accessed TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, content_id)
);

-- =============================================
-- NOTIFICATIONS (FIXED: added missing tables)
-- =============================================

-- System notifications
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    title VARCHAR(200),
    message TEXT,
    type VARCHAR(50),
    related_id INTEGER,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP
);

-- SMS subscriptions
CREATE TABLE IF NOT EXISTS sms_subscriptions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    phone VARCHAR(20) NOT NULL,
    commodity_id INTEGER REFERENCES commodities(id),
    market_id INTEGER REFERENCES market_centers(id),
    subscription_type VARCHAR(20) CHECK (subscription_type IN ('price_alert', 'weather_alert', 'pest_alert', 'training_alert')),
    frequency VARCHAR(20) DEFAULT 'daily' CHECK (frequency IN ('daily', 'weekly', 'instant')),
    is_active BOOLEAN DEFAULT TRUE,
    subscribed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    unsubscribed_at TIMESTAMP
);

-- =============================================
-- AUDIT & STATISTICS (FIXED: added missing tables)
-- =============================================

-- System audit logs
CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    action VARCHAR(100),
    entity_type VARCHAR(50),
    entity_id INTEGER,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Daily statistics
CREATE TABLE IF NOT EXISTS daily_statistics (
    id SERIAL PRIMARY KEY,
    stat_date DATE UNIQUE,
    total_users INTEGER,
    total_farmers INTEGER,
    total_market_prices INTEGER,
    avg_market_price DECIMAL(10, 2),
    total_crop_plantings INTEGER,
    total_pest_reports INTEGER,
    total_extension_visits INTEGER,
    total_training_attendees INTEGER,
    food_insecurity_rate DECIMAL(5, 2),
    calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- CREATE INDEXES FOR PERFORMANCE
-- =============================================

CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_county ON users(county);
CREATE INDEX IF NOT EXISTS idx_farmers_user_id ON farmers(user_id);
CREATE INDEX IF NOT EXISTS idx_market_prices_date ON market_prices(recorded_date);
CREATE INDEX IF NOT EXISTS idx_crop_planting_farmer ON crop_planting(farmer_id);
CREATE INDEX IF NOT EXISTS idx_pest_outbreaks_location ON pest_outbreaks(county, district);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications(user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_subsidy_applications_status ON subsidy_applications(status);
CREATE INDEX IF NOT EXISTS idx_weather_data_date ON weather_data(recorded_date);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at);

-- =============================================
-- CREATE TRIGGER FOR updated_at
-- =============================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_crop_planting_updated_at ON crop_planting;
CREATE TRIGGER update_crop_planting_updated_at BEFORE UPDATE ON crop_planting
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================
-- INSERT SAMPLE DATA (FIXED: corrected syntax)
-- =============================================

-- Insert commodities (FIXED: removed ON CONFLICT as it needs unique constraint)
INSERT INTO commodities (name, category, sub_category, unit, growing_season_start, growing_season_end, days_to_maturity)
SELECT * FROM (VALUES
    ('Rice', 'Cereal', 'Rain-fed', 'kg', 'May', 'November', 120),
    ('Cassava', 'Root Crop', 'Staple', 'kg', 'March', 'December', 360),
    ('Maize', 'Cereal', 'Grain', 'kg', 'April', 'October', 90),
    ('Plantain', 'Fruit', 'Staple', 'bunch', 'Year-round', 'Year-round', 365),
    ('Cocoa', 'Cash Crop', 'Export', 'kg', 'April', 'June', 1095),
    ('Coffee', 'Cash Crop', 'Export', 'kg', 'September', 'December', 730),
    ('Palm Oil', 'Oil', 'Cash Crop', 'liter', 'Year-round', 'Year-round', 1095),
    ('Tomatoes', 'Vegetable', 'High-value', 'kg', 'September', 'February', 65),
    ('Onions', 'Vegetable', 'High-value', 'kg', 'October', 'March', 120),
    ('Peppers', 'Vegetable', 'High-value', 'kg', 'September', 'February', 70)
) AS v(name, category, sub_category, unit, growing_season_start, growing_season_end, days_to_maturity)
WHERE NOT EXISTS (SELECT 1 FROM commodities WHERE commodities.name = v.name);

-- Insert market centers (FIXED: removed ON CONFLICT)
INSERT INTO market_centers (name, county_name, district, location, operating_hours, days_of_operation)
SELECT * FROM (VALUES
    ('Red Light Market', 'Montserrado', 'Paynesville', 'Paynesville City', '6:00-20:00', 'Monday-Sunday'),
    ('Duala Market', 'Montserrado', 'Central Monrovia', 'Duala', '5:00-21:00', 'Monday-Sunday'),
    ('Waterside Market', 'Montserrado', 'Central Monrovia', 'Waterside', '4:00-22:00', 'Monday-Sunday'),
    ('Gbarnga Market', 'Bong', 'Gbarnga City', 'Gbarnga', '6:00-19:00', 'Monday-Saturday'),
    ('Kakata Market', 'Margibi', 'Kakata', 'Kakata City', '6:00-19:00', 'Monday-Saturday')
) AS v(name, county_name, district, location, operating_hours, days_of_operation)
WHERE NOT EXISTS (SELECT 1 FROM market_centers WHERE market_centers.name = v.name);

-- Insert subsidy programs (FIXED: INTERVAL syntax)
INSERT INTO subsidy_programs (name, program_type, description, application_start_date, application_end_date, budget_amount, allocated_amount, max_per_farmer)
SELECT * FROM (VALUES
    ('Fertilizer Subsidy 2025', 'fertilizer', '50% subsidy on NPK and Urea fertilizer for rice farmers', 
     CURRENT_DATE, CURRENT_DATE + INTERVAL '90 days', 5000000, 2500000, 1000),
    ('Improved Seed Distribution', 'seed', 'High-yield rice and vegetable seeds',
     CURRENT_DATE, CURRENT_DATE + INTERVAL '60 days', 3000000, 1500000, 500)
) AS v(name, program_type, description, application_start_date, application_end_date, budget_amount, allocated_amount, max_per_farmer)
WHERE NOT EXISTS (SELECT 1 FROM subsidy_programs WHERE subsidy_programs.name = v.name);

-- Insert sample weather data (FIXED: added)
INSERT INTO weather_data (county, recorded_date, temperature_max, temperature_min, rainfall_mm, humidity, weather_condition)
SELECT * FROM (VALUES
    ('Montserrado', CURRENT_DATE, 32.5, 23.5, 5.2, 75, 'Partly Cloudy'),
    ('Bong', CURRENT_DATE, 30.0, 22.0, 8.5, 80, 'Light Rain'),
    ('Lofa', CURRENT_DATE, 29.5, 21.5, 12.0, 85, 'Rainy'),
    ('Nimba', CURRENT_DATE, 31.0, 22.5, 3.0, 70, 'Sunny')
) AS v(county, recorded_date, temperature_max, temperature_min, rainfall_mm, humidity, weather_condition)
WHERE NOT EXISTS (SELECT 1 FROM weather_data WHERE weather_data.county = v.county AND weather_data.recorded_date = v.recorded_date);

-- Verify all tables were created
DO $$
DECLARE
    table_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO table_count 
    FROM information_schema.tables 
    WHERE table_schema = 'public';
    
    RAISE NOTICE '✅ Created % tables successfully!', table_count;
END $$;