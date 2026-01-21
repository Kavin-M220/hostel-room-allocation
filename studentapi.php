<?php
session_start();
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');
header('Access-Control-Allow-Headers: Content-Type');

// Database configuration
define('DB_HOST', 'localhost');
define('DB_USER', 'root');
define('DB_PASS', '');
define('DB_NAME', 'hostel_management');

// Create database connection
try {
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8mb4",
        DB_USER,
        DB_PASS,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]
    );
} catch(PDOException $e) {
    die(json_encode([
        'success' => false,
        'message' => 'Database connection failed: ' . $e->getMessage()
    ]));
}

// Get request method and action
$method = $_SERVER['REQUEST_METHOD'];
$action = $_REQUEST['action'] ?? '';

// Response helper function
function sendResponse($success, $message = '', $data = null) {
    echo json_encode([
        'success' => $success,
        'message' => $message,
        'data' => $data
    ]);
    exit;
}

// Check if student is logged in (for protected routes)
function requireAuth() {
    if (!isset($_SESSION['student_id'])) {
        sendResponse(false, 'Please login to continue');
    }
}

// Main routing
switch($action) {
    // ==================== AUTHENTICATION ====================
    case 'login':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        $email = $_POST['email'] ?? '';
        $password = $_POST['password'] ?? '';
        
        // For demo purposes, we'll accept any email from student table with a simple password
        // In production, implement proper password hashing
        $stmt = $pdo->prepare("SELECT * FROM student WHERE email = ?");
        $stmt->execute([$email]);
        $student = $stmt->fetch();
        
        if ($student) {
            // For demo: accept password "password123" or check against a password field if you add one
            $_SESSION['student_id'] = $student['student_id'];
            $_SESSION['student_name'] = $student['name'];
            $_SESSION['student_email'] = $student['email'];
            
            sendResponse(true, 'Login successful', [
                'student_id' => $student['student_id'],
                'name' => $student['name'],
                'email' => $student['email']
            ]);
        } else {
            sendResponse(false, 'Invalid email or password');
        }
        break;

    case 'logout':
        session_destroy();
        sendResponse(true, 'Logged out successfully');
        break;

    // ==================== DASHBOARD ====================
    case 'dashboard':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            $dashboard = [];
            
            // Get room allocation status
            $stmt = $pdo->prepare("
                SELECT 
                    a.*,
                    r.room_number,
                    r.capacity,
                    r.current_occupancy,
                    r.status as room_status,
                    h.hostel_name
                FROM allotment a
                LEFT JOIN room r ON a.room_id = r.room_id
                LEFT JOIN hostel h ON r.hostel_id = h.hostel_id
                WHERE a.student_id = ?
                AND (a.date_of_checkout IS NULL OR a.date_of_checkout >= CURRENT_DATE())
                ORDER BY a.date_of_allotment DESC
                LIMIT 1
            ");
            $stmt->execute([$student_id]);
            $dashboard['room'] = $stmt->fetch();
            
            // Get payment statistics
            $stmt = $pdo->prepare("
                SELECT 
                    COUNT(*) as total_payments,
                    SUM(CASE WHEN payment_status = 'Completed' THEN amount ELSE 0 END) as total_paid,
                    SUM(CASE WHEN payment_status = 'Pending' THEN amount ELSE 0 END) as pending_amount
                FROM payment
                WHERE student_id = ?
            ");
            $stmt->execute([$student_id]);
            $dashboard['payments'] = $stmt->fetch();
            
            // Get active complaints count
            $stmt = $pdo->prepare("
                SELECT COUNT(*) as active_complaints
                FROM complaint
                WHERE student_id = ?
                AND status != 'Resolved'
            ");
            $stmt->execute([$student_id]);
            $complaintData = $stmt->fetch();
            $dashboard['active_complaints'] = $complaintData['active_complaints'];
            
            // Get recent activity (last 5 logs)
            $stmt = $pdo->prepare("
                SELECT *
                FROM entryexitlog
                WHERE student_id = ?
                ORDER BY timestphp DESC
                LIMIT 5
            ");
            $stmt->execute([$student_id]);
            $dashboard['recent_activity'] = $stmt->fetchAll();
            
            sendResponse(true, '', $dashboard);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching dashboard data: ' . $e->getMessage());
        }
        break;

    // ==================== PROFILE ====================
    case 'get_profile':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            $stmt = $pdo->prepare("SELECT * FROM student WHERE student_id = ?");
            $stmt->execute([$student_id]);
            $profile = $stmt->fetch();
            
            if ($profile) {
                sendResponse(true, '', $profile);
            } else {
                sendResponse(false, 'Profile not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching profile: ' . $e->getMessage());
        }
        break;

    case 'update_profile':
        requireAuth();
        
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $student_id = $_SESSION['student_id'];
            
            // Only allow updating specific fields
            $stmt = $pdo->prepare("UPDATE student SET phone=?, email=? WHERE student_id=?");
            $stmt->execute([
                $_POST['phone'],
                $_POST['email'],
                $student_id
            ]);
            
            sendResponse(true, 'Profile updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating profile: ' . $e->getMessage());
        }
        break;

    // ==================== ROOM ====================
    case 'get_room_details':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            
            $stmt = $pdo->prepare("
                SELECT 
                    a.*,
                    r.room_number,
                    r.capacity,
                    r.current_occupancy,
                    r.status as room_status,
                    h.hostel_name,
                    h.type as hostel_type
                FROM allotment a
                LEFT JOIN room r ON a.room_id = r.room_id
                LEFT JOIN hostel h ON r.hostel_id = h.hostel_id
                WHERE a.student_id = ?
                AND (a.date_of_checkout IS NULL OR a.date_of_checkout >= CURRENT_DATE())
                ORDER BY a.date_of_allotment DESC
                LIMIT 1
            ");
            $stmt->execute([$student_id]);
            $room = $stmt->fetch();
            
            if ($room) {
                sendResponse(true, '', $room);
            } else {
                sendResponse(false, 'No room allocation found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching room details: ' . $e->getMessage());
        }
        break;

    // ==================== PAYMENTS ====================
    case 'get_payments':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            
            $stmt = $pdo->prepare("
                SELECT *
                FROM payment
                WHERE student_id = ?
                ORDER BY payment_date DESC, amount_date DESC
            ");
            $stmt->execute([$student_id]);
            $payments = $stmt->fetchAll();
            
            // Calculate summary
            $summary = [
                'total_amount' => 0,
                'paid_amount' => 0,
                'pending_amount' => 0,
                'transaction_count' => count($payments)
            ];
            
            foreach ($payments as $payment) {
                $summary['total_amount'] += $payment['amount'];
                if ($payment['payment_status'] === 'Completed') {
                    $summary['paid_amount'] += $payment['amount'];
                } else if ($payment['payment_status'] === 'Pending') {
                    $summary['pending_amount'] += $payment['amount'];
                }
            }
            
            sendResponse(true, '', [
                'payments' => $payments,
                'summary' => $summary
            ]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching payments: ' . $e->getMessage());
        }
        break;

    // ==================== COMPLAINTS ====================
    case 'get_complaints':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            
            $stmt = $pdo->prepare("
                SELECT *
                FROM complaint
                WHERE student_id = ?
                ORDER BY complaint_id DESC
            ");
            $stmt->execute([$student_id]);
            $complaints = $stmt->fetchAll();
            
            sendResponse(true, '', $complaints);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching complaints: ' . $e->getMessage());
        }
        break;

    case 'submit_complaint':
        requireAuth();
        
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $student_id = $_SESSION['student_id'];
            
            $stmt = $pdo->prepare("
                INSERT INTO complaint (student_id, category, subject, description, priority, status, submission_date)
                VALUES (?, ?, ?, ?, ?, 'Pending', CURRENT_DATE())
            ");
            $stmt->execute([
                $student_id,
                $_POST['category'],
                $_POST['subject'],
                $_POST['description'],
                $_POST['priority']
            ]);
            
            sendResponse(true, 'Complaint submitted successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error submitting complaint: ' . $e->getMessage());
        }
        break;

    case 'get_complaint':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            $complaint_id = $_GET['id'] ?? 0;
            
            $stmt = $pdo->prepare("
                SELECT *
                FROM complaint
                WHERE complaint_id = ? AND student_id = ?
            ");
            $stmt->execute([$complaint_id, $student_id]);
            $complaint = $stmt->fetch();
            
            if ($complaint) {
                sendResponse(true, '', $complaint);
            } else {
                sendResponse(false, 'Complaint not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching complaint: ' . $e->getMessage());
        }
        break;

    // ==================== ENTRY/EXIT LOGS ====================
    case 'get_logs':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            
            // Get logs with optional date filtering
            $date_from = $_GET['date_from'] ?? null;
            $date_to = $_GET['date_to'] ?? null;
            
            $sql = "SELECT * FROM entryexitlog WHERE student_id = ?";
            $params = [$student_id];
            
            if ($date_from) {
                $sql .= " AND DATE(timestphp) >= ?";
                $params[] = $date_from;
            }
            
            if ($date_to) {
                $sql .= " AND DATE(timestphp) <= ?";
                $params[] = $date_to;
            }
            
            $sql .= " ORDER BY timestphp DESC LIMIT 100";
            
            $stmt = $pdo->prepare($sql);
            $stmt->execute($params);
            $logs = $stmt->fetchAll();
            
            sendResponse(true, '', $logs);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching logs: ' . $e->getMessage());
        }
        break;

    case 'add_log':
        requireAuth();
        
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $student_id = $_SESSION['student_id'];
            
            $stmt = $pdo->prepare("
                INSERT INTO entryexitlog (student_id, timestphp, event_type)
                VALUES (?, NOW(), ?)
            ");
            $stmt->execute([
                $student_id,
                $_POST['event_type'] // 'Entry' or 'Exit'
            ]);
            
            sendResponse(true, 'Log recorded successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error recording log: ' . $e->getMessage());
        }
        break;

    // ==================== STATISTICS ====================
    case 'get_statistics':
        requireAuth();
        
        try {
            $student_id = $_SESSION['student_id'];
            $stats = [];
            
            // Entry/Exit statistics for current month
            $stmt = $pdo->prepare("
                SELECT 
                    event_type,
                    COUNT(*) as count
                FROM entryexitlog
                WHERE student_id = ?
                AND MONTH(timestphp) = MONTH(CURRENT_DATE())
                AND YEAR(timestphp) = YEAR(CURRENT_DATE())
                GROUP BY event_type
            ");
            $stmt->execute([$student_id]);
            $stats['monthly_activity'] = $stmt->fetchAll();
            
            // Payment statistics
            $stmt = $pdo->prepare("
                SELECT 
                    payment_status,
                    COUNT(*) as count,
                    SUM(amount) as total
                FROM payment
                WHERE student_id = ?
                GROUP BY payment_status
            ");
            $stmt->execute([$student_id]);
            $stats['payment_stats'] = $stmt->fetchAll();
            
            // Complaint statistics
            $stmt = $pdo->prepare("
                SELECT 
                    status,
                    COUNT(*) as count
                FROM complaint
                WHERE student_id = ?
                GROUP BY status
            ");
            $stmt->execute([$student_id]);
            $stats['complaint_stats'] = $stmt->fetchAll();
            
            sendResponse(true, '', $stats);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching statistics: ' . $e->getMessage());
        }
        break;

    // ==================== NOTICES/ANNOUNCEMENTS ====================
    case 'get_notices':
        requireAuth();
        
        try {
            // Get notices from a notices table (you'll need to create this)
            $stmt = $pdo->query("
                SELECT *
                FROM notice
                WHERE is_active = 1
                ORDER BY created_at DESC
                LIMIT 10
            ");
            $notices = $stmt->fetchAll();
            
            sendResponse(true, '', $notices);
        } catch(PDOException $e) {
            // If table doesn't exist, return empty array
            sendResponse(true, '', []);
        }
        break;

    default:
        sendResponse(false, 'Invalid action or action not specified');
        break;
}
?>