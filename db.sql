-- ========================================
-- Hostel Management System Database Schema
-- ========================================

-- Create Database
CREATE DATABASE IF NOT EXISTS hostel_management;
USE hostel_management;

-- ========================================
-- Table: admin
-- Stores admin user credentials
-- ========================================
CREATE TABLE IF NOT EXISTS admin (
    admin_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    passrue VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default admin user (username: admin, password: admin123)
INSERT INTO admin (username, passrue, password) VALUES 
('admin', 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi');
-- Password is hashed using password_hash('admin123', PASSWORD_DEFAULT)

-- ========================================
-- Table: student
-- Stores student information
-- ========================================
CREATE TABLE IF NOT EXISTS student (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    department VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_department (department),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: hostel
-- Stores hostel information
-- ========================================
CREATE TABLE IF NOT EXISTS hostel (
    hostel_id INT PRIMARY KEY AUTO_INCREMENT,
    hostel_name VARCHAR(100) NOT NULL,
    type ENUM('Boys', 'Girls', 'Co-ed') NOT NULL,
    total_rooms INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_type (type),
    INDEX idx_name (hostel_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: room
-- Stores room information with hostel reference
-- ========================================
CREATE TABLE IF NOT EXISTS room (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    hostel_id INT NOT NULL,
    room_number VARCHAR(20) NOT NULL,
    capacity INT NOT NULL,
    current_occupancy INT DEFAULT 0,
    status ENUM('Available', 'Occupied', 'Maintenance') DEFAULT 'Available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hostel_id) REFERENCES hostel(hostel_id) ON DELETE CASCADE,
    UNIQUE KEY unique_room (hostel_id, room_number),
    INDEX idx_status (status),
    INDEX idx_hostel (hostel_id),
    CHECK (current_occupancy <= capacity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: allotment
-- Stores room allotments to students
-- ========================================
CREATE TABLE IF NOT EXISTS allotment (
    allotment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    room_id INT NOT NULL,
    date_of_allotment DATE NOT NULL,
    date_of_checkout DATE NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES room(room_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_room (room_id),
    INDEX idx_dates (date_of_allotment, date_of_checkout)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: payment
-- Stores payment records
-- ========================================
CREATE TABLE IF NOT EXISTS payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    amount_date DATE NOT NULL,
    payment_date DATE NOT NULL,
    payment_type ENUM('Cash', 'Card', 'Online', 'Bank Transfer') NOT NULL,
    payment_status ENUM('Pending', 'Completed', 'Failed') DEFAULT 'Pending',
    receipt_number VARCHAR(50) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_status (payment_status),
    INDEX idx_payment_date (payment_date),
    INDEX idx_receipt (receipt_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: staff
-- Stores hostel staff information
-- ========================================
CREATE TABLE IF NOT EXISTS staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    assigned_hostel INT NULL,
    salary DECIMAL(10, 2) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (assigned_hostel) REFERENCES hostel(hostel_id) ON DELETE SET NULL,
    INDEX idx_email (email),
    INDEX idx_hostel (assigned_hostel),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: entryexitlog
-- Stores entry/exit logs for students
-- ========================================
CREATE TABLE IF NOT EXISTS entryexitlog (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    timestphp DATETIME NOT NULL,
    event_type ENUM('Entry', 'Exit') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_timestamp (timestphp),
    INDEX idx_event_type (event_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Sample Data for Testing
-- ========================================

-- Insert sample hostels
INSERT INTO hostel (hostel_name, type, total_rooms) VALUES
('Sunrise Hostel', 'Boys', 50),
('Moonlight Hostel', 'Girls', 40),
('Golden Heights', 'Co-ed', 60),
('Silver Palace', 'Boys', 45);

-- Insert sample students
INSERT INTO student (name, gender, department, phone, email) VALUES
('John Doe', 'Male', 'Computer Science', '9876543210', 'john.doe@example.com'),
('Jane Smith', 'Female', 'Electronics', '9876543211', 'jane.smith@example.com'),
('Robert Johnson', 'Male', 'Mechanical Engineering', '9876543212', 'robert.j@example.com'),
('Emily Davis', 'Female', 'Information Technology', '9876543213', 'emily.d@example.com'),
('Michael Brown', 'Male', 'Civil Engineering', '9876543214', 'michael.b@example.com'),
('Sarah Wilson', 'Female', 'Computer Science', '9876543215', 'sarah.w@example.com'),
('David Lee', 'Male', 'Electrical Engineering', '9876543216', 'david.l@example.com'),
('Lisa Anderson', 'Female', 'Biotechnology', '9876543217', 'lisa.a@example.com');

-- Insert sample rooms
INSERT INTO room (hostel_id, room_number, capacity, current_occupancy, status) VALUES
(1, '101', 3, 2, 'Occupied'),
(1, '102', 3, 0, 'Available'),
(1, '103', 3, 3, 'Occupied'),
(1, '104', 2, 0, 'Available'),
(1, '105', 3, 1, 'Occupied'),
(2, '201', 2, 2, 'Occupied'),
(2, '202', 2, 0, 'Available'),
(2, '203', 2, 1, 'Occupied'),
(2, '204', 3, 0, 'Available'),
(2, '205', 2, 0, 'Maintenance'),
(3, '301', 4, 3, 'Occupied'),
(3, '302', 4, 0, 'Available'),
(3, '303', 2, 0, 'Available'),
(4, '401', 3, 2, 'Occupied'),
(4, '402', 3, 0, 'Available');

-- Insert sample allotments
INSERT INTO allotment (student_id, room_id, date_of_allotment, date_of_checkout) VALUES
(1, 1, '2024-01-15', NULL),
(3, 1, '2024-01-15', NULL),
(2, 6, '2024-01-20', NULL),
(4, 6, '2024-01-20', NULL),
(5, 3, '2024-02-01', NULL),
(6, 8, '2024-02-05', NULL),
(7, 11, '2024-02-10', NULL),
(8, 14, '2024-02-15', NULL);

-- Insert sample payments
INSERT INTO payment (student_id, amount, amount_date, payment_date, payment_type, payment_status, receipt_number) VALUES
(1, 5000.00, '2024-01-01', '2024-01-05', 'Online', 'Completed', 'RCP001'),
(2, 5000.00, '2024-01-01', '2024-01-06', 'Cash', 'Completed', 'RCP002'),
(3, 5000.00, '2024-01-01', '2024-01-07', 'Card', 'Completed', 'RCP003'),
(4, 5000.00, '2024-01-01', '2024-01-08', 'Bank Transfer', 'Completed', 'RCP004'),
(5, 5000.00, '2024-02-01', '2024-02-03', 'Online', 'Completed', 'RCP005'),
(6, 5000.00, '2024-02-01', '2024-02-04', 'Cash', 'Completed', 'RCP006'),
(7, 5000.00, '2024-02-01', NULL, 'Online', 'Pending', NULL),
(8, 5000.00, '2024-02-01', '2024-02-05', 'Card', 'Completed', 'RCP007');

-- Insert sample staff
INSERT INTO staff (name, role, phone, email, assigned_hostel, salary) VALUES
('Robert Wilson', 'Warden', '9876543220', 'robert.w@hostel.com', 1, 30000.00),
('Patricia Martinez', 'Warden', '9876543221', 'patricia.m@hostel.com', 2, 30000.00),
('James Taylor', 'Supervisor', '9876543222', 'james.t@hostel.com', 1, 25000.00),
('Linda Garcia', 'Supervisor', '9876543223', 'linda.g@hostel.com', 2, 25000.00),
('William Rodriguez', 'Security Guard', '9876543224', 'william.r@hostel.com', 3, 20000.00),
('Mary Hernandez', 'Cleaner', '9876543225', 'mary.h@hostel.com', 1, 15000.00);

-- Insert sample entry/exit logs
INSERT INTO entryexitlog (student_id, timestphp, event_type) VALUES
(1, '2024-12-07 08:30:00', 'Exit'),
(1, '2024-12-07 17:45:00', 'Entry'),
(2, '2024-12-07 09:00:00', 'Exit'),
(2, '2024-12-07 18:30:00', 'Entry'),
(3, '2024-12-07 08:45:00', 'Exit'),
(4, '2024-12-07 09:15:00', 'Exit'),
(5, '2024-12-07 08:00:00', 'Exit'),
(5, '2024-12-07 19:00:00', 'Entry');

-- ========================================
-- Useful Views
-- ========================================

-- View: Student Allotment Details
CREATE OR REPLACE VIEW view_student_allotments AS
SELECT 
    s.student_id,
    s.name AS student_name,
    s.department,
    h.hostel_name,
    r.room_number,
    a.date_of_allotment,
    a.date_of_checkout
FROM student s
LEFT JOIN allotment a ON s.student_id = a.student_id
LEFT JOIN room r ON a.room_id = r.room_id
LEFT JOIN hostel h ON r.hostel_id = h.hostel_id;

-- View: Room Occupancy Summary
CREATE OR REPLACE VIEW view_room_occupancy AS
SELECT 
    h.hostel_name,
    COUNT(r.room_id) AS total_rooms,
    SUM(CASE WHEN r.status = 'Available' THEN 1 ELSE 0 END) AS available_rooms,
    SUM(CASE WHEN r.status = 'Occupied' THEN 1 ELSE 0 END) AS occupied_rooms,
    SUM(CASE WHEN r.status = 'Maintenance' THEN 1 ELSE 0 END) AS maintenance_rooms,
    SUM(r.capacity) AS total_capacity,
    SUM(r.current_occupancy) AS current_occupancy
FROM hostel h
LEFT JOIN room r ON h.hostel_id = r.hostel_id
GROUP BY h.hostel_id, h.hostel_name;

-- View: Payment Summary by Student
CREATE OR REPLACE VIEW view_payment_summary AS
SELECT 
    s.student_id,
    s.name AS student_name,
    COUNT(p.payment_id) AS total_payments,
    SUM(p.amount) AS total_amount,
    SUM(CASE WHEN p.payment_status = 'Completed' THEN p.amount ELSE 0 END) AS paid_amount,
    SUM(CASE WHEN p.payment_status = 'Pending' THEN p.amount ELSE 0 END) AS pending_amount
FROM student s
LEFT JOIN payment p ON s.student_id = p.student_id
GROUP BY s.student_id, s.name;

-- ========================================
-- Stored Procedures
-- ========================================

-- Procedure: Get Available Rooms in a Hostel
DELIMITER //
CREATE PROCEDURE GetAvailableRooms(IN hostel_id_param INT)
BEGIN
    SELECT 
        r.room_id,
        r.room_number,
        r.capacity,
        r.current_occupancy,
        (r.capacity - r.current_occupancy) AS available_beds
    FROM room r
    WHERE r.hostel_id = hostel_id_param
    AND r.status = 'Available'
    AND r.current_occupancy < r.capacity
    ORDER BY r.room_number;
END //
DELIMITER ;

-- Procedure: Get Student Payment History
DELIMITER //
CREATE PROCEDURE GetStudentPaymentHistory(IN student_id_param INT)
BEGIN
    SELECT 
        p.payment_id,
        p.amount,
        p.amount_date,
        p.payment_date,
        p.payment_type,
        p.payment_status,
        p.receipt_number
    FROM payment p
    WHERE p.student_id = student_id_param
    ORDER BY p.payment_date DESC;
END //
DELIMITER ;

-- ========================================
-- Triggers
-- ========================================

-- Trigger: Update room occupancy when allotment is created
DELIMITER //
CREATE TRIGGER after_allotment_insert
AFTER INSERT ON allotment
FOR EACH ROW
BEGIN
    UPDATE room 
    SET current_occupancy = current_occupancy + 1,
        status = CASE 
            WHEN current_occupancy + 1 >= capacity THEN 'Occupied'
            ELSE 'Available'
        END
    WHERE room_id = NEW.room_id;
END //-- ========================================
-- Hostel Management System Database Schema
-- ========================================

-- Create Database
CREATE DATABASE IF NOT EXISTS hostel_management;
USE hostel_management;

-- ========================================
-- Table: admin
-- Stores admin user credentials
-- ========================================
CREATE TABLE IF NOT EXISTS admin (
    admin_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    passrue VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default admin user (username: admin, password: admin123)
INSERT INTO admin (username, passrue, password) VALUES 
('admin', 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi');
-- Password is hashed using password_hash('admin123', PASSWORD_DEFAULT)

-- ========================================
-- Table: student
-- Stores student information
-- ========================================
CREATE TABLE IF NOT EXISTS student (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    department VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_department (department),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: hostel
-- Stores hostel information
-- ========================================
CREATE TABLE IF NOT EXISTS hostel (
    hostel_id INT PRIMARY KEY AUTO_INCREMENT,
    hostel_name VARCHAR(100) NOT NULL,
    type ENUM('Boys', 'Girls', 'Co-ed') NOT NULL,
    total_rooms INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_type (type),
    INDEX idx_name (hostel_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: room
-- Stores room information with hostel reference
-- ========================================
CREATE TABLE IF NOT EXISTS room (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    hostel_id INT NOT NULL,
    room_number VARCHAR(20) NOT NULL,
    capacity INT NOT NULL,
    current_occupancy INT DEFAULT 0,
    status ENUM('Available', 'Occupied', 'Maintenance') DEFAULT 'Available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hostel_id) REFERENCES hostel(hostel_id) ON DELETE CASCADE,
    UNIQUE KEY unique_room (hostel_id, room_number),
    INDEX idx_status (status),
    INDEX idx_hostel (hostel_id),
    CHECK (current_occupancy <= capacity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: allotment
-- Stores room allotments to students
-- ========================================
CREATE TABLE IF NOT EXISTS allotment (
    allotment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    room_id INT NOT NULL,
    date_of_allotment DATE NOT NULL,
    date_of_checkout DATE NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES room(room_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_room (room_id),
    INDEX idx_dates (date_of_allotment, date_of_checkout)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: payment
-- Stores payment records
-- ========================================
CREATE TABLE IF NOT EXISTS payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    amount_date DATE NOT NULL,
    payment_date DATE NOT NULL,
    payment_type ENUM('Cash', 'Card', 'Online', 'Bank Transfer') NOT NULL,
    payment_status ENUM('Pending', 'Completed', 'Failed') DEFAULT 'Pending',
    receipt_number VARCHAR(50) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_status (payment_status),
    INDEX idx_payment_date (payment_date),
    INDEX idx_receipt (receipt_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: staff
-- Stores hostel staff information
-- ========================================
CREATE TABLE IF NOT EXISTS staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    assigned_hostel INT NULL,
    salary DECIMAL(10, 2) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (assigned_hostel) REFERENCES hostel(hostel_id) ON DELETE SET NULL,
    INDEX idx_email (email),
    INDEX idx_hostel (assigned_hostel),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: entryexitlog
-- Stores entry/exit logs for students
-- ========================================
CREATE TABLE IF NOT EXISTS entryexitlog (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    timestphp DATETIME NOT NULL,
    event_type ENUM('Entry', 'Exit') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_timestamp (timestphp),
    INDEX idx_event_type (event_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Sample Data for Testing
-- ========================================

-- Insert sample hostels
INSERT INTO hostel (hostel_name, type, total_rooms) VALUES
('Sunrise Hostel', 'Boys', 50),
('Moonlight Hostel', 'Girls', 40),
('Golden Heights', 'Co-ed', 60),
('Silver Palace', 'Boys', 45);

-- Insert sample students
INSERT INTO student (name, gender, department, phone, email) VALUES
('John Doe', 'Male', 'Computer Science', '9876543210', 'john.doe@example.com'),
('Jane Smith', 'Female', 'Electronics', '9876543211', 'jane.smith@example.com'),
('Robert Johnson', 'Male', 'Mechanical Engineering', '9876543212', 'robert.j@example.com'),
('Emily Davis', 'Female', 'Information Technology', '9876543213', 'emily.d@example.com'),
('Michael Brown', 'Male', 'Civil Engineering', '9876543214', 'michael.b@example.com'),
('Sarah Wilson', 'Female', 'Computer Science', '9876543215', 'sarah.w@example.com'),
('David Lee', 'Male', 'Electrical Engineering', '9876543216', 'david.l@example.com'),
('Lisa Anderson', 'Female', 'Biotechnology', '9876543217', 'lisa.a@example.com');

-- Insert sample rooms
INSERT INTO room (hostel_id, room_number, capacity, current_occupancy, status) VALUES
(1, '101', 3, 2, 'Occupied'),
(1, '102', 3, 0, 'Available'),
(1, '103', 3, 3, 'Occupied'),
(1, '104', 2, 0, 'Available'),
(1, '105', 3, 1, 'Occupied'),
(2, '201', 2, 2, 'Occupied'),
(2, '202', 2, 0, 'Available'),
(2, '203', 2, 1, 'Occupied'),
(2, '204', 3, 0, 'Available'),
(2, '205', 2, 0, 'Maintenance'),
(3, '301', 4, 3, 'Occupied'),
(3, '302', 4, 0, 'Available'),
(3, '303', 2, 0, 'Available'),
(4, '401', 3, 2, 'Occupied'),
(4, '402', 3, 0, 'Available');

-- Insert sample allotments
INSERT INTO allotment (student_id, room_id, date_of_allotment, date_of_checkout) VALUES
(1, 1, '2024-01-15', NULL),
(3, 1, '2024-01-15', NULL),
(2, 6, '2024-01-20', NULL),
(4, 6, '2024-01-20', NULL),
(5, 3, '2024-02-01', NULL),
(6, 8, '2024-02-05', NULL),
(7, 11, '2024-02-10', NULL),
(8, 14, '2024-02-15', NULL);

-- Insert sample payments
INSERT INTO payment (student_id, amount, amount_date, payment_date, payment_type, payment_status, receipt_number) VALUES
(1, 5000.00, '2024-01-01', '2024-01-05', 'Online', 'Completed', 'RCP001'),
(2, 5000.00, '2024-01-01', '2024-01-06', 'Cash', 'Completed', 'RCP002'),
(3, 5000.00, '2024-01-01', '2024-01-07', 'Card', 'Completed', 'RCP003'),
(4, 5000.00, '2024-01-01', '2024-01-08', 'Bank Transfer', 'Completed', 'RCP004'),
(5, 5000.00, '2024-02-01', '2024-02-03', 'Online', 'Completed', 'RCP005'),
(6, 5000.00, '2024-02-01', '2024-02-04', 'Cash', 'Completed', 'RCP006'),
(7, 5000.00, '2024-02-01', NULL, 'Online', 'Pending', NULL),
(8, 5000.00, '2024-02-01', '2024-02-05', 'Card', 'Completed', 'RCP007');

-- Insert sample staff
INSERT INTO staff (name, role, phone, email, assigned_hostel, salary) VALUES
('Robert Wilson', 'Warden', '9876543220', 'robert.w@hostel.com', 1, 30000.00),
('Patricia Martinez', 'Warden', '9876543221', 'patricia.m@hostel.com', 2, 30000.00),
('James Taylor', 'Supervisor', '9876543222', 'james.t@hostel.com', 1, 25000.00),
('Linda Garcia', 'Supervisor', '9876543223', 'linda.g@hostel.com', 2, 25000.00),
('William Rodriguez', 'Security Guard', '9876543224', 'william.r@hostel.com', 3, 20000.00),
('Mary Hernandez', 'Cleaner', '9876543225', 'mary.h@hostel.com', 1, 15000.00);

-- Insert sample entry/exit logs
INSERT INTO entryexitlog (student_id, timestphp, event_type) VALUES
(1, '2024-12-07 08:30:00', 'Exit'),
(1, '2024-12-07 17:45:00', 'Entry'),
(2, '2024-12-07 09:00:00', 'Exit'),
(2, '2024-12-07 18:30:00', 'Entry'),
(3, '2024-12-07 08:45:00', 'Exit'),
(4, '2024-12-07 09:15:00', 'Exit'),
(5, '2024-12-07 08:00:00', 'Exit'),
(5, '2024-12-07 19:00:00', 'Entry');

-- ========================================
-- Useful Views
-- ========================================

-- View: Student Allotment Details
CREATE OR REPLACE VIEW view_student_allotments AS
SELECT 
    s.student_id,
    s.name AS student_name,
    s.department,
    h.hostel_name,
    r.room_number,
    a.date_of_allotment,
    a.date_of_checkout
FROM student s
LEFT JOIN allotment a ON s.student_id = a.student_id
LEFT JOIN room r ON a.room_id = r.room_id
LEFT JOIN hostel h ON r.hostel_id = h.hostel_id;

-- View: Room Occupancy Summary
CREATE OR REPLACE VIEW view_room_occupancy AS
SELECT 
    h.hostel_name,
    COUNT(r.room_id) AS total_rooms,
    SUM(CASE WHEN r.status = 'Available' THEN 1 ELSE 0 END) AS available_rooms,
    SUM(CASE WHEN r.status = 'Occupied' THEN 1 ELSE 0 END) AS occupied_rooms,
    SUM(CASE WHEN r.status = 'Maintenance' THEN 1 ELSE 0 END) AS maintenance_rooms,
    SUM(r.capacity) AS total_capacity,
    SUM(r.current_occupancy) AS current_occupancy
FROM hostel h
LEFT JOIN room r ON h.hostel_id = r.hostel_id
GROUP BY h.hostel_id, h.hostel_name;

-- View: Payment Summary by Student
CREATE OR REPLACE VIEW view_payment_summary AS
SELECT 
    s.student_id,
    s.name AS student_name,
    COUNT(p.payment_id) AS total_payments,
    SUM(p.amount) AS total_amount,
    SUM(CASE WHEN p.payment_status = 'Completed' THEN p.amount ELSE 0 END) AS paid_amount,
    SUM(CASE WHEN p.payment_status = 'Pending' THEN p.amount ELSE 0 END) AS pending_amount
FROM student s
LEFT JOIN payment p ON s.student_id = p.student_id
GROUP BY s.student_id, s.name;

-- ========================================
-- Stored Procedures
-- ========================================

-- Procedure: Get Available Rooms in a Hostel
DELIMITER //
CREATE PROCEDURE GetAvailableRooms(IN hostel_id_param INT)
BEGIN
    SELECT 
        r.room_id,
        r.room_number,
        r.capacity,
        r.current_occupancy,
        (r.capacity - r.current_occupancy) AS available_beds
    FROM room r
    WHERE r.hostel_id = hostel_id_param
    AND r.status = 'Available'
    AND r.current_occupancy < r.capacity
    ORDER BY r.room_number;
END //
DELIMITER ;

-- Procedure: Get Student Payment History
DELIMITER //
CREATE PROCEDURE GetStudentPaymentHistory(IN student_id_param INT)
BEGIN
    SELECT 
        p.payment_id,
        p.amount,
        p.amount_date,
        p.payment_date,
        p.payment_type,
        p.payment_status,
        p.receipt_number
    FROM payment p
    WHERE p.student_id = student_id_param
    ORDER BY p.payment_date DESC;
END //
DELIMITER ;

-- ========================================
-- Triggers
-- ========================================

-- Trigger: Update room occupancy when allotment is created
DELIMITER //
CREATE TRIGGER after_allotment_insert
AFTER INSERT ON allotment
FOR EACH ROW
BEGIN
    UPDATE room 
    SET current_occupancy = current_occupancy + 1,
        status = CASE 
            WHEN current_occupancy + 1 >= capacity THEN 'Occupied'
            ELSE 'Available'
        END
    WHERE room_id = NEW.room_id;
END //
DELIMITER ;

-- Trigger: Update room occupancy when allotment is deleted
DELIMITER //
CREATE TRIGGER after_allotment_delete
AFTER DELETE ON allotment
FOR EACH ROW
BEGIN
    UPDATE room 
    SET current_occupancy = GREATEST(current_occupancy - 1, 0),
        status = CASE 
            WHEN current_occupancy - 1 <= 0 THEN 'Available'
            ELSE status
        END
    WHERE room_id = OLD.room_id;
END //
DELIMITER ;

-- ========================================
-- Indexes for Performance
-- ========================================

-- Additional composite indexes for common queries
CREATE INDEX idx_allotment_student_room ON allotment(student_id, room_id);
CREATE INDEX idx_payment_student_status ON payment(student_id, payment_status);
CREATE INDEX idx_log_student_timestamp ON entryexitlog(student_id, timestphp);

-- ========================================
-- Database Setup Complete
-- ========================================
DELIMITER ;

-- Trigger: Update room occupancy when allotment is deleted
DELIMITER //
CREATE TRIGGER after_allotment_delete
AFTER DELETE ON allotment
FOR EACH ROW
BEGIN
    UPDATE room 
    SET current_occupancy = GREATEST(current_occupancy - 1, 0),
        status = CASE 
            WHEN current_occupancy - 1 <= 0 THEN 'Available'
            ELSE status
        END
    WHERE room_id = OLD.room_id;
END //
DELIMITER ;

-- ========================================
-- Indexes for Performance
-- ========================================

-- Additional composite indexes for common queries
CREATE INDEX idx_allotment_student_room ON allotment(student_id, room_id);
CREATE INDEX idx_payment_student_status ON payment(student_id, payment_status);
CREATE INDEX idx_log_student_timestamp ON entryexitlog(student_id, timestphp);

-- ========================================
-- Database Setup Complete
-- ========================================