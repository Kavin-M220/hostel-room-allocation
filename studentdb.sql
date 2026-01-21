-- ========================================
-- Student Portal Additional Tables
-- Run this after the main database.sql
-- ========================================

USE hostel_management;

-- ========================================
-- Table: complaint
-- Stores student complaints and issues
-- ========================================
CREATE TABLE IF NOT EXISTS complaint (
    complaint_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    category ENUM('Maintenance', 'Cleanliness', 'Food', 'Security', 'Facilities', 'Other') NOT NULL,
    subject VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    priority ENUM('Low', 'Medium', 'High', 'Urgent') DEFAULT 'Medium',
    status ENUM('Pending', 'In Progress', 'Resolved', 'Closed') DEFAULT 'Pending',
    submission_date DATE NOT NULL,
    resolution_date DATE NULL,
    admin_response TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_status (status),
    INDEX idx_priority (priority),
    INDEX idx_category (category),
    INDEX idx_submission_date (submission_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: notice
-- Stores hostel notices and announcements
-- ========================================
CREATE TABLE IF NOT EXISTS notice (
    notice_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    category ENUM('General', 'Important', 'Urgent', 'Event', 'Maintenance') DEFAULT 'General',
    is_active BOOLEAN DEFAULT 1,
    target_hostel INT NULL,
    created_by INT NULL,
    valid_from DATE NULL,
    valid_until DATE NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (target_hostel) REFERENCES hostel(hostel_id) ON DELETE SET NULL,
    FOREIGN KEY (created_by) REFERENCES admin(admin_id) ON DELETE SET NULL,
    INDEX idx_active (is_active),
    INDEX idx_category (category),
    INDEX idx_validity (valid_from, valid_until)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: student_password
-- Stores hashed passwords for student login
-- ========================================
CREATE TABLE IF NOT EXISTS student_password (
    student_id INT PRIMARY KEY,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: visitor_log
-- Tracks visitors for students
-- ========================================
CREATE TABLE IF NOT EXISTS visitor_log (
    visitor_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    visitor_name VARCHAR(100) NOT NULL,
    visitor_phone VARCHAR(15) NOT NULL,
    relation VARCHAR(50) NOT NULL,
    purpose VARCHAR(200) NOT NULL,
    entry_time DATETIME NOT NULL,
    exit_time DATETIME NULL,
    approved_by INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by) REFERENCES staff(staff_id) ON DELETE SET NULL,
    INDEX idx_student (student_id),
    INDEX idx_entry_time (entry_time),
    INDEX idx_exit_time (exit_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Table: leave_request
-- Manages student leave applications
-- ========================================
CREATE TABLE IF NOT EXISTS leave_request (
    leave_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    leave_type ENUM('Home', 'Medical', 'Personal', 'Emergency', 'Other') NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NOT NULL,
    reason TEXT NOT NULL,
    emergency_contact VARCHAR(15) NULL,
    status ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
    approved_by INT NULL,
    approval_date DATE NULL,
    remarks TEXT NULL,
    submission_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by) REFERENCES staff(staff_id) ON DELETE SET NULL,
    INDEX idx_student (student_id),
    INDEX idx_status (status),
    INDEX idx_dates (from_date, to_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Sample Data for Testing
-- ========================================

-- Insert default passwords for existing students (password: password123)
-- Password hash for 'password123': $2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi
INSERT INTO student_password (student_id, password) VALUES
(1, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(2, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(3, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(4, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(5, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(6, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(7, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(8, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi');

-- Insert sample complaints
INSERT INTO complaint (student_id, category, subject, description, priority, status, submission_date) VALUES
(1, 'Maintenance', 'Broken window in room', 'The window in my room is broken and needs immediate repair. It is affecting ventilation.', 'High', 'In Progress', '2024-12-01'),
(1, 'Cleanliness', 'Bathroom needs cleaning', 'The common bathroom on our floor has not been cleaned for two days.', 'Medium', 'Resolved', '2024-11-28'),
(2, 'Facilities', 'Wi-Fi not working', 'Internet connection is very slow in our room for the past week.', 'High', 'Pending', '2024-12-05'),
(3, 'Food', 'Poor food quality', 'The food quality has deteriorated in the last few days. Need improvement.', 'Medium', 'In Progress', '2024-12-03'),
(4, 'Security', 'Broken lock on main door', 'The main entrance door lock is not working properly.', 'Urgent', 'In Progress', '2024-12-06');

-- Insert sample notices
INSERT INTO notice (title, content, category, is_active, valid_from, valid_until) VALUES
('Hostel Maintenance Schedule', 'The hostel will undergo routine maintenance on December 15th. Please cooperate with the staff.', 'Important', 1, '2024-12-01', '2024-12-15'),
('Christmas Holiday Notice', 'The hostel will remain open during Christmas holidays. Students planning to leave should inform the warden.', 'General', 1, '2024-12-10', '2024-12-26'),
('Electricity Maintenance', 'Power will be shut down for maintenance from 10 AM to 2 PM on December 12th.', 'Urgent', 1, '2024-12-10', '2024-12-12'),
('New Year Celebration', 'New Year celebration will be organized in the hostel common area on December 31st at 8 PM.', 'Event', 1, '2024-12-20', '2024-12-31'),
('Room Inspection', 'Monthly room inspection will be conducted on December 18th. Please keep your rooms clean.', 'Important', 1, '2024-12-15', '2024-12-18');

-- Insert sample visitor logs
INSERT INTO visitor_log (student_id, visitor_name, visitor_phone, relation, purpose, entry_time, exit_time) VALUES
(1, 'Mr. John Doe Sr.', '9876543200', 'Father', 'Family visit', '2024-12-05 14:00:00', '2024-12-05 17:30:00'),
(2, 'Mrs. Jane Smith', '9876543201', 'Mother', 'Bringing supplies', '2024-12-06 11:00:00', '2024-12-06 13:00:00'),
(3, 'Robert Johnson Jr.', '9876543202', 'Brother', 'Personal visit', '2024-12-07 10:00:00', NULL);

-- Insert sample leave requests
INSERT INTO leave_request (student_id, leave_type, from_date, to_date, reason, emergency_contact, status, submission_date) VALUES
(1, 'Home', '2024-12-20', '2024-12-25', 'Going home for Christmas', '9876543200', 'Approved', '2024-12-01'),
(2, 'Medical', '2024-12-08', '2024-12-10', 'Medical checkup in hometown', '9876543201', 'Approved', '2024-12-05'),
(3, 'Personal', '2024-12-15', '2024-12-16', 'Family function', '9876543202', 'Pending', '2024-12-07'),
(4, 'Emergency', '2024-12-09', '2024-12-11', 'Family emergency', '9876543203', 'Approved', '2024-12-08');

-- ========================================
-- Additional Views for Student Portal
-- ========================================

-- View: Student Dashboard Summary
CREATE OR REPLACE VIEW view_student_dashboard AS
SELECT 
    s.student_id,
    s.name,
    s.email,
    h.hostel_name,
    r.room_number,
    a.date_of_allotment,
    a.date_of_checkout,
    COUNT(DISTINCT p.payment_id) as total_payments,
    SUM(CASE WHEN p.payment_status = 'Completed' THEN p.amount ELSE 0 END) as total_paid,
    SUM(CASE WHEN p.payment_status = 'Pending' THEN p.amount ELSE 0 END) as pending_amount,
    COUNT(DISTINCT c.complaint_id) as total_complaints,
    SUM(CASE WHEN c.status != 'Resolved' AND c.status != 'Closed' THEN 1 ELSE 0 END) as active_complaints
FROM student s
LEFT JOIN allotment a ON s.student_id = a.student_id 
    AND (a.date_of_checkout IS NULL OR a.date_of_checkout >= CURRENT_DATE())
LEFT JOIN room r ON a.room_id = r.room_id
LEFT JOIN hostel h ON r.hostel_id = h.hostel_id
LEFT JOIN payment p ON s.student_id = p.student_id
LEFT JOIN complaint c ON s.student_id = c.student_id
GROUP BY s.student_id, s.name, s.email, h.hostel_name, r.room_number, a.date_of_allotment, a.date_of_checkout;

-- View: Active Complaints Summary
CREATE OR REPLACE VIEW view_active_complaints AS
SELECT 
    c.*,
    s.name as student_name,
    s.email as student_email,
    h.hostel_name,
    r.room_number
FROM complaint c
JOIN student s ON c.student_id = s.student_id
LEFT JOIN allotment a ON s.student_id = a.student_id 
    AND (a.date_of_checkout IS NULL OR a.date_of_checkout >= CURRENT_DATE())
LEFT JOIN room r ON a.room_id = r.room_id
LEFT JOIN hostel h ON r.hostel_id = h.hostel_id
WHERE c.status != 'Closed'
ORDER BY 
    CASE c.priority 
        WHEN 'Urgent' THEN 1
        WHEN 'High' THEN 2
        WHEN 'Medium' THEN 3
        WHEN 'Low' THEN 4
    END,
    c.submission_date;

-- ========================================
-- Stored Procedures for Student Portal
-- ========================================

-- Procedure: Get Student Complete Profile
DELIMITER //
CREATE PROCEDURE GetStudentCompleteProfile(IN student_id_param INT)
BEGIN
    -- Student basic info
    SELECT * FROM student WHERE student_id = student_id_param;
    
    -- Room details
    SELECT 
        a.*,
        r.room_number,
        r.capacity,
        r.current_occupancy,
        h.hostel_name,
        h.type as hostel_type
    FROM allotment a
    LEFT JOIN room r ON a.room_id = r.room_id
    LEFT JOIN hostel h ON r.hostel_id = h.hostel_id
    WHERE a.student_id = student_id_param
    AND (a.date_of_checkout IS NULL OR a.date_of_checkout >= CURRENT_DATE())
    ORDER BY a.date_of_allotment DESC
    LIMIT 1;
    
    -- Payment summary
    SELECT 
        COUNT(*) as total_payments,
        SUM(amount) as total_amount,
        SUM(CASE WHEN payment_status = 'Completed' THEN amount ELSE 0 END) as paid_amount,
        SUM(CASE WHEN payment_status = 'Pending' THEN amount ELSE 0 END) as pending_amount
    FROM payment
    WHERE student_id = student_id_param;
    
    -- Complaint summary
    SELECT 
        COUNT(*) as total_complaints,
        SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) as resolved_complaints,
        SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) as pending_complaints
    FROM complaint
    WHERE student_id = student_id_param;
END //
DELIMITER ;

-- Procedure: Record Entry/Exit with Auto-Validation
DELIMITER //
CREATE PROCEDURE RecordEntryExit(
    IN student_id_param INT,
    IN event_type_param VARCHAR(10)
)
BEGIN
    DECLARE last_event VARCHAR(10);
    
    -- Get last event type
    SELECT event_type INTO last_event
    FROM entryexitlog
    WHERE student_id = student_id_param
    ORDER BY timestphp DESC
    LIMIT 1;
    
    -- Validate: Entry after Exit, Exit after Entry
    IF (last_event = 'Entry' AND event_type_param = 'Exit') OR
       (last_event = 'Exit' AND event_type_param = 'Entry') OR
       (last_event IS NULL) THEN
        
        INSERT INTO entryexitlog (student_id, timestphp, event_type)
        VALUES (student_id_param, NOW(), event_type_param);
        
        SELECT 'Success' as status, 'Log recorded successfully' as message;
    ELSE
        SELECT 'Error' as status, CONCAT('Cannot record ', event_type_param, ' after ', last_event) as message;
    END IF;
END //
DELIMITER ;

-- ========================================
-- Triggers for Student Portal
-- ========================================

-- Trigger: Automatically update complaint status based on resolution
DELIMITER //
CREATE TRIGGER after_complaint_resolution
BEFORE UPDATE ON complaint
FOR EACH ROW
BEGIN
    IF NEW.admin_response IS NOT NULL AND OLD.admin_response IS NULL THEN
        SET NEW.status = 'In Progress';
    END IF;
    
    IF NEW.resolution_date IS NOT NULL AND OLD.resolution_date IS NULL THEN
        SET NEW.status = 'Resolved';
    END IF;
END //
DELIMITER ;

-- Trigger: Send notification when leave is approved (placeholder - implement with actual notification system)
DELIMITER //
CREATE TRIGGER after_leave_approval
AFTER UPDATE ON leave_request
FOR EACH ROW
BEGIN
    IF NEW.status = 'Approved' AND OLD.status = 'Pending' THEN
        -- Placeholder for notification logic
        -- INSERT INTO notifications (student_id, message, type) 
        -- VALUES (NEW.student_id, 'Your leave request has been approved', 'leave_approval');
        SET @notification = CONCAT('Leave approved for student ', NEW.student_id);
    END IF;
END //
DELIMITER ;

-- ========================================
-- Indexes for Performance Optimization
-- ========================================

-- Additional indexes for faster queries
CREATE INDEX idx_complaint_student_status ON complaint(student_id, status);
CREATE INDEX idx_notice_active_category ON notice(is_active, category);
CREATE INDEX idx_leave_student_status ON leave_request(student_id, status);
CREATE INDEX idx_visitor_student_entry ON visitor_log(student_id, entry_time);

-- ========================================
-- Student Portal Database Setup Complete
-- ========================================