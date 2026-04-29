-- ============================================================
-- FOYA DISTRICT IMMIGRATION MANAGEMENT SYSTEM
-- Database: foya_immigration
-- Import this file in phpMyAdmin (XAMPP)
-- ============================================================

CREATE DATABASE IF NOT EXISTS foya_immigration CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE foya_immigration;

-- ============================================================
-- BORDERS TABLE
-- ============================================================
CREATE TABLE borders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(20) NOT NULL UNIQUE,
    location VARCHAR(200),
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO borders (name, code, location) VALUES
('Sorlumba Border', 'SORLUMBA', 'Sorlumba, Foya District'),
('Mandagoma Border', 'MANDAGOMA', 'Mandagoma, Foya District'),
('Kuudu Border', 'KUUDU', 'Kuudu, Foya District');

-- ============================================================
-- USERS TABLE (All system users)
-- ============================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    username VARCHAR(80) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('main_admin','border_admin','border_officer') NOT NULL,
    border_id INT NULL,
    email VARCHAR(150),
    phone VARCHAR(20),
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE SET NULL
);

-- Default main admin (password: Admin@1234)
INSERT INTO users (full_name, username, password, role, border_id) VALUES
('Main Administrator', 'main_admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'main_admin', NULL),
('Sorlumba Admin', 'sorlumba_admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'border_admin', 1),
('Mandagoma Admin', 'mandagoma_admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'border_admin', 2),
('Kuudu Admin', 'kuudu_admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'border_admin', 3);

-- ============================================================
-- OFFICERS TABLE (Main system)
-- ============================================================
CREATE TABLE officers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    badge_number VARCHAR(30) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    gender ENUM('Male','Female') NOT NULL,
    date_of_birth DATE,
    nationality VARCHAR(80) DEFAULT 'Liberian',
    phone VARCHAR(20),
    email VARCHAR(150),
    rank VARCHAR(80),
    department VARCHAR(100),
    border_id INT,
    photo VARCHAR(255),
    status ENUM('active','on_leave','suspended','retired') DEFAULT 'active',
    date_joined DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE SET NULL
);

-- ============================================================
-- ASSIGNMENTS TABLE
-- ============================================================
CREATE TABLE assignments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    officer_id INT NOT NULL,
    border_id INT NOT NULL,
    assigned_by INT NOT NULL,
    assignment_date DATE NOT NULL,
    end_date DATE,
    duty_post VARCHAR(150),
    shift ENUM('Morning','Afternoon','Night') DEFAULT 'Morning',
    notes TEXT,
    status ENUM('active','completed','cancelled') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (officer_id) REFERENCES officers(id) ON DELETE CASCADE,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- LAISSER-PASSER BOOK DISTRIBUTION TABLE
-- ============================================================
CREATE TABLE lp_books (
    id INT AUTO_INCREMENT PRIMARY KEY,
    book_serial VARCHAR(50) NOT NULL UNIQUE,
    book_number VARCHAR(50) NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    border_id INT NOT NULL,
    issued_by INT NOT NULL,
    issued_date DATE NOT NULL,
    received_by VARCHAR(150),
    start_serial VARCHAR(50),
    end_serial VARCHAR(50),
    used_count INT DEFAULT 0,
    remaining INT DEFAULT 0,
    status ENUM('active','exhausted','returned') DEFAULT 'active',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (issued_by) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- MESSAGES TABLE (Main admin <-> Border admin communication)
-- ============================================================
CREATE TABLE messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sender_id INT NOT NULL,
    receiver_id INT,
    border_id INT,
    subject VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    is_broadcast TINYINT(1) DEFAULT 0,
    is_read TINYINT(1) DEFAULT 0,
    parent_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE SET NULL,
    FOREIGN KEY (parent_id) REFERENCES messages(id) ON DELETE SET NULL
);

-- ============================================================
-- MAIN REPORTS TABLE (Aggregated from borders)
-- ============================================================
CREATE TABLE main_reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    border_id INT NOT NULL,
    report_type ENUM('daily','weekly','monthly','yearly') NOT NULL,
    report_date DATE NOT NULL,
    week_number INT,
    month INT,
    year INT NOT NULL,
    total_crossings INT DEFAULT 0,
    total_males INT DEFAULT 0,
    total_females INT DEFAULT 0,
    total_lp_issued INT DEFAULT 0,
    total_officers_on_duty INT DEFAULT 0,
    incidents TEXT,
    remarks TEXT,
    submitted_by INT,
    status ENUM('pending','approved','rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (submitted_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================
-- BORDER PERSONS TABLE (People crossing the border)
-- ============================================================
CREATE TABLE border_persons (
    id INT AUTO_INCREMENT PRIMARY KEY,
    border_id INT NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    gender ENUM('Male','Female','Other') NOT NULL,
    nationality VARCHAR(80),
    date_of_birth DATE,
    passport_number VARCHAR(50),
    lp_number VARCHAR(50),
    document_type ENUM('Passport','Laisser-Passer','National ID','Other') DEFAULT 'Passport',
    purpose_of_travel VARCHAR(200),
    destination VARCHAR(150),
    crossing_type ENUM('Entry','Exit') NOT NULL,
    crossing_date DATETIME NOT NULL,
    officer_id INT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (officer_id) REFERENCES officers(id) ON DELETE SET NULL
);

-- ============================================================
-- BORDER CROSSINGS TABLE
-- ============================================================
CREATE TABLE border_crossings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    border_id INT NOT NULL,
    person_id INT NOT NULL,
    officer_id INT,
    crossing_type ENUM('Entry','Exit') NOT NULL,
    crossing_date DATETIME NOT NULL,
    vehicle_number VARCHAR(50),
    vehicle_type VARCHAR(80),
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (person_id) REFERENCES border_persons(id) ON DELETE CASCADE,
    FOREIGN KEY (officer_id) REFERENCES officers(id) ON DELETE SET NULL
);

-- ============================================================
-- ATTENDANCE TABLE (Border officers attendance)
-- ============================================================
CREATE TABLE attendance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    officer_id INT NOT NULL,
    border_id INT NOT NULL,
    attendance_date DATE NOT NULL,
    check_in TIME,
    check_out TIME,
    shift ENUM('Morning','Afternoon','Night') DEFAULT 'Morning',
    status ENUM('present','absent','on_leave','late') DEFAULT 'present',
    remarks VARCHAR(255),
    recorded_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (officer_id) REFERENCES officers(id) ON DELETE CASCADE,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (recorded_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================
-- BORDER DAILY REPORTS TABLE
-- ============================================================
CREATE TABLE border_daily_reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    border_id INT NOT NULL,
    report_date DATE NOT NULL,
    total_entries INT DEFAULT 0,
    total_exits INT DEFAULT 0,
    total_males INT DEFAULT 0,
    total_females INT DEFAULT 0,
    lp_issued INT DEFAULT 0,
    officers_on_duty INT DEFAULT 0,
    incidents TEXT,
    remarks TEXT,
    submitted_by INT,
    sent_to_main TINYINT(1) DEFAULT 0,
    status ENUM('draft','submitted','approved') DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (border_id) REFERENCES borders(id) ON DELETE CASCADE,
    FOREIGN KEY (submitted_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================
-- NOTIFICATIONS TABLE
-- ============================================================
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    is_read TINYINT(1) DEFAULT 0,
    type ENUM('info','warning','success','danger') DEFAULT 'info',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================
CREATE INDEX idx_officers_border ON officers(border_id);
CREATE INDEX idx_assignments_officer ON assignments(officer_id);
CREATE INDEX idx_crossings_border_date ON border_crossings(border_id, crossing_date);
CREATE INDEX idx_attendance_date ON attendance(attendance_date, border_id);
CREATE INDEX idx_reports_border_date ON border_daily_reports(border_id, report_date);
CREATE INDEX idx_messages_receiver ON messages(receiver_id, is_read);
