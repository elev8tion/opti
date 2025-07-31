-- OPTI Database Schema for Supabase
-- Run this SQL in your Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create employees table
CREATE TABLE IF NOT EXISTS employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT NOT NULL,
    profile_image_url TEXT,
    hourly_rate DECIMAL(10,2) NOT NULL DEFAULT 15.00,
    skills TEXT[] DEFAULT '{}',
    preferred_shifts TEXT[] DEFAULT '{}',
    max_hours_per_week INTEGER DEFAULT 40,
    role TEXT NOT NULL,
    department TEXT NOT NULL,
    join_date TIMESTAMP NOT NULL DEFAULT NOW(),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create shifts table
CREATE TABLE IF NOT EXISTS shifts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    type TEXT NOT NULL,
    required_skills TEXT[] DEFAULT '{}',
    required_staff INTEGER DEFAULT 1,
    location TEXT NOT NULL,
    department TEXT NOT NULL,
    is_overtime BOOLEAN DEFAULT false,
    notes TEXT,
    bonus_rate DECIMAL(3,2) DEFAULT 1.0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create shift_assignments table
CREATE TABLE IF NOT EXISTS shift_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    shift_id UUID NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    status TEXT DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'confirmed', 'completed', 'cancelled')),
    check_in_time TIMESTAMP,
    check_out_time TIMESTAMP,
    check_in_location POINT,
    check_out_location POINT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(shift_id, employee_id)
);

-- Create employee_unavailability table
CREATE TABLE IF NOT EXISTS employee_unavailability (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    reason TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Create shift_swap_requests table
CREATE TABLE IF NOT EXISTS shift_swap_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    requester_id UUID NOT NULL REFERENCES employees(id),
    requested_shift_id UUID NOT NULL REFERENCES shift_assignments(id),
    offered_shift_id UUID REFERENCES shift_assignments(id),
    target_employee_id UUID REFERENCES employees(id),
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled')),
    reason TEXT,
    manager_notes TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create schedule_templates table
CREATE TABLE IF NOT EXISTS schedule_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    department TEXT,
    shifts JSONB NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    data JSONB,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Create chat_messages table
CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    sender_id UUID NOT NULL REFERENCES employees(id),
    recipient_id UUID REFERENCES employees(id),
    channel_id TEXT,
    message TEXT NOT NULL,
    attachments JSONB,
    is_edited BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_shifts_start_time ON shifts(start_time);
CREATE INDEX idx_shifts_department ON shifts(department);
CREATE INDEX idx_shift_assignments_employee ON shift_assignments(employee_id);
CREATE INDEX idx_shift_assignments_shift ON shift_assignments(shift_id);
CREATE INDEX idx_employee_unavailability_employee ON employee_unavailability(employee_id);
CREATE INDEX idx_notifications_employee ON notifications(employee_id, is_read);
CREATE INDEX idx_chat_messages_sender ON chat_messages(sender_id);
CREATE INDEX idx_chat_messages_recipient ON chat_messages(recipient_id);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at triggers
CREATE TRIGGER update_employees_updated_at BEFORE UPDATE ON employees
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shifts_updated_at BEFORE UPDATE ON shifts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shift_assignments_updated_at BEFORE UPDATE ON shift_assignments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shift_swap_requests_updated_at BEFORE UPDATE ON shift_swap_requests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_schedule_templates_updated_at BEFORE UPDATE ON schedule_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security
ALTER TABLE employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE shift_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE employee_unavailability ENABLE ROW LEVEL SECURITY;
ALTER TABLE shift_swap_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for employees table
CREATE POLICY "Employees can view all employees" ON employees
    FOR SELECT USING (true);

CREATE POLICY "Employees can update their own profile" ON employees
    FOR UPDATE USING (auth.uid()::text = id::text);

-- Create RLS policies for shifts table
CREATE POLICY "Everyone can view shifts" ON shifts
    FOR SELECT USING (true);

CREATE POLICY "Managers can create shifts" ON shifts
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM employees 
            WHERE id::text = auth.uid()::text 
            AND role IN ('Manager', 'Admin', 'Shift Manager')
        )
    );

-- Create RLS policies for shift_assignments
CREATE POLICY "Employees can view their assignments" ON shift_assignments
    FOR SELECT USING (
        employee_id::text = auth.uid()::text OR
        EXISTS (
            SELECT 1 FROM employees 
            WHERE id::text = auth.uid()::text 
            AND role IN ('Manager', 'Admin', 'Shift Manager')
        )
    );

-- Create RLS policies for notifications
CREATE POLICY "Employees can view their notifications" ON notifications
    FOR SELECT USING (employee_id::text = auth.uid()::text);

CREATE POLICY "Employees can update their notifications" ON notifications
    FOR UPDATE USING (employee_id::text = auth.uid()::text);

-- Insert demo data
INSERT INTO employees (id, name, email, phone, hourly_rate, skills, preferred_shifts, role, department) VALUES
    ('11111111-1111-1111-1111-111111111111', 'Sarah Johnson', 'sarah@example.com', '555-0101', 22.50, ARRAY['customer_service', 'cashier', 'management'], ARRAY['morning', 'afternoon'], 'Shift Manager', 'Front Desk'),
    ('22222222-2222-2222-2222-222222222222', 'Mike Chen', 'mike@example.com', '555-0102', 18.00, ARRAY['customer_service', 'inventory'], ARRAY['afternoon', 'evening'], 'Sales Associate', 'Sales'),
    ('33333333-3333-3333-3333-333333333333', 'Emily Rodriguez', 'emily@example.com', '555-0103', 19.50, ARRAY['customer_service', 'cashier'], ARRAY['morning'], 'Cashier', 'Front Desk'),
    ('44444444-4444-4444-4444-444444444444', 'James Wilson', 'james@example.com', '555-0104', 17.00, ARRAY['inventory', 'stocking'], ARRAY['evening', 'night'], 'Stock Associate', 'Warehouse'),
    ('55555555-5555-5555-5555-555555555555', 'Lisa Anderson', 'lisa@example.com', '555-0105', 21.00, ARRAY['customer_service', 'sales', 'cashier'], ARRAY['morning', 'afternoon'], 'Sales Lead', 'Sales');

-- Grant necessary permissions
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO anon;