<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE');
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

// Main routing
switch($action) {
    // ==================== AUTHENTICATION ====================
    case 'login':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        $username = $_POST['username'] ?? '';
        $password = $_POST['password'] ?? '';
        
        $stmt = $pdo->prepare("SELECT * FROM admin WHERE username = ?");
        $stmt->execute([$username]);
        $admin = $stmt->fetch();
        
        if ($admin && password_verify($password, $admin['password'])) {
            session_start();
            $_SESSION['admin_id'] = $admin['admin_id'];
            $_SESSION['username'] = $admin['username'];
            sendResponse(true, 'Login successful', ['username' => $admin['username']]);
        } else {
            sendResponse(false, 'Invalid username or password');
        }
        break;

    case 'logout':
        session_start();
        session_destroy();
        sendResponse(true, 'Logged out successfully');
        break;

    // ==================== DASHBOARD ====================
    case 'dashboard':
        try {
            $stats = [];
            
            // Total students
            $stmt = $pdo->query("SELECT COUNT(*) as total FROM student");
            $stats['total_students'] = $stmt->fetch()['total'];
            
            // Total rooms
            $stmt = $pdo->query("SELECT COUNT(*) as total FROM room");
            $stats['total_rooms'] = $stmt->fetch()['total'];
            
            // Occupied rooms
            $stmt = $pdo->query("SELECT COUNT(*) as total FROM room WHERE status = 'Occupied'");
            $stats['occupied_rooms'] = $stmt->fetch()['total'];
            
            // Available rooms
            $stmt = $pdo->query("SELECT COUNT(*) as total FROM room WHERE status = 'Available'");
            $stats['available_rooms'] = $stmt->fetch()['total'];
            
            // Total hostels
            $stmt = $pdo->query("SELECT COUNT(*) as total FROM hostel");
            $stats['total_hostels'] = $stmt->fetch()['total'];
            
            // Total staff
            $stmt = $pdo->query("SELECT COUNT(*) as total FROM staff");
            $stats['total_staff'] = $stmt->fetch()['total'];
            
            // Total payments this month
            $stmt = $pdo->query("SELECT SUM(amount) as total FROM payment WHERE MONTH(payment_date) = MONTH(CURRENT_DATE()) AND YEAR(payment_date) = YEAR(CURRENT_DATE())");
            $stats['monthly_payments'] = $stmt->fetch()['total'] ?? 0;
            
            sendResponse(true, '', $stats);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching dashboard data: ' . $e->getMessage());
        }
        break;

    // ==================== STUDENTS ====================
    case 'add_student':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("INSERT INTO student (name, gender, department, phone, email) VALUES (?, ?, ?, ?, ?)");
            $stmt->execute([
                $_POST['name'],
                $_POST['gender'],
                $_POST['department'],
                $_POST['phone'],
                $_POST['email']
            ]);
            sendResponse(true, 'Student added successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error adding student: ' . $e->getMessage());
        }
        break;

    case 'get_students':
        try {
            $stmt = $pdo->query("SELECT * FROM student ORDER BY student_id DESC");
            $students = $stmt->fetchAll();
            sendResponse(true, '', $students);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching students: ' . $e->getMessage());
        }
        break;

    case 'get_student':
        try {
            $stmt = $pdo->prepare("SELECT * FROM student WHERE student_id = ?");
            $stmt->execute([$_GET['id']]);
            $student = $stmt->fetch();
            
            if ($student) {
                sendResponse(true, '', $student);
            } else {
                sendResponse(false, 'Student not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching student: ' . $e->getMessage());
        }
        break;

    case 'update_student':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("UPDATE student SET name=?, gender=?, department=?, phone=?, email=? WHERE student_id=?");
            $stmt->execute([
                $_POST['name'],
                $_POST['gender'],
                $_POST['department'],
                $_POST['phone'],
                $_POST['email'],
                $_POST['id']
            ]);
            sendResponse(true, 'Student updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating student: ' . $e->getMessage());
        }
        break;

    case 'delete_student':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM student WHERE student_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Student deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting student: ' . $e->getMessage());
        }
        break;

    // ==================== HOSTELS ====================
    case 'add_hostel':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("INSERT INTO hostel (hostel_name, type, total_rooms) VALUES (?, ?, ?)");
            $stmt->execute([
                $_POST['hostel_name'],
                $_POST['type'],
                $_POST['total_rooms']
            ]);
            sendResponse(true, 'Hostel added successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error adding hostel: ' . $e->getMessage());
        }
        break;

    case 'get_hostels':
        try {
            $stmt = $pdo->query("SELECT * FROM hostel ORDER BY hostel_id DESC");
            $hostels = $stmt->fetchAll();
            sendResponse(true, '', $hostels);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching hostels: ' . $e->getMessage());
        }
        break;

    case 'get_hostel':
        try {
            $stmt = $pdo->prepare("SELECT * FROM hostel WHERE hostel_id = ?");
            $stmt->execute([$_GET['id']]);
            $hostel = $stmt->fetch();
            
            if ($hostel) {
                sendResponse(true, '', $hostel);
            } else {
                sendResponse(false, 'Hostel not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching hostel: ' . $e->getMessage());
        }
        break;

    case 'update_hostel':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("UPDATE hostel SET hostel_name=?, type=?, total_rooms=? WHERE hostel_id=?");
            $stmt->execute([
                $_POST['hostel_name'],
                $_POST['type'],
                $_POST['total_rooms'],
                $_POST['id']
            ]);
            sendResponse(true, 'Hostel updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating hostel: ' . $e->getMessage());
        }
        break;

    case 'delete_hostel':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM hostel WHERE hostel_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Hostel deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting hostel: ' . $e->getMessage());
        }
        break;

    // ==================== ROOMS ====================
    case 'add_room':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("INSERT INTO room (hostel_id, room_number, capacity, current_occupancy, status) VALUES (?, ?, ?, ?, ?)");
            $stmt->execute([
                $_POST['hostel_id'],
                $_POST['room_number'],
                $_POST['capacity'],
                $_POST['current_occupancy'],
                $_POST['status']
            ]);
            sendResponse(true, 'Room added successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error adding room: ' . $e->getMessage());
        }
        break;

    case 'get_rooms':
        try {
            $stmt = $pdo->query("
                SELECT r.*, h.hostel_name 
                FROM room r 
                LEFT JOIN hostel h ON r.hostel_id = h.hostel_id 
                ORDER BY r.room_id DESC
            ");
            $rooms = $stmt->fetchAll();
            sendResponse(true, '', $rooms);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching rooms: ' . $e->getMessage());
        }
        break;

    case 'get_room':
        try {
            $stmt = $pdo->prepare("SELECT * FROM room WHERE room_id = ?");
            $stmt->execute([$_GET['id']]);
            $room = $stmt->fetch();
            
            if ($room) {
                sendResponse(true, '', $room);
            } else {
                sendResponse(false, 'Room not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching room: ' . $e->getMessage());
        }
        break;

    case 'update_room':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("UPDATE room SET hostel_id=?, room_number=?, capacity=?, current_occupancy=?, status=? WHERE room_id=?");
            $stmt->execute([
                $_POST['hostel_id'],
                $_POST['room_number'],
                $_POST['capacity'],
                $_POST['current_occupancy'],
                $_POST['status'],
                $_POST['id']
            ]);
            sendResponse(true, 'Room updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating room: ' . $e->getMessage());
        }
        break;

    case 'delete_room':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM room WHERE room_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Room deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting room: ' . $e->getMessage());
        }
        break;

    // ==================== ALLOTMENTS ====================
    case 'add_allotment':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $checkout = !empty($_POST['date_of_checkout']) ? $_POST['date_of_checkout'] : null;
            
            $stmt = $pdo->prepare("INSERT INTO allotment (student_id, room_id, date_of_allotment, date_of_checkout) VALUES (?, ?, ?, ?)");
            $stmt->execute([
                $_POST['student_id'],
                $_POST['room_id'],
                $_POST['date_of_allotment'],
                $checkout
            ]);
            sendResponse(true, 'Allotment created successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error creating allotment: ' . $e->getMessage());
        }
        break;

    case 'get_allotments':
        try {
            $stmt = $pdo->query("
                SELECT 
                    a.*,
                    s.name as student_name,
                    r.room_number,
                    h.hostel_name
                FROM allotment a
                LEFT JOIN student s ON a.student_id = s.student_id
                LEFT JOIN room r ON a.room_id = r.room_id
                LEFT JOIN hostel h ON r.hostel_id = h.hostel_id
                ORDER BY a.allotment_id DESC
            ");
            $allotments = $stmt->fetchAll();
            sendResponse(true, '', $allotments);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching allotments: ' . $e->getMessage());
        }
        break;

    case 'get_allotment':
        try {
            $stmt = $pdo->prepare("SELECT * FROM allotment WHERE allotment_id = ?");
            $stmt->execute([$_GET['id']]);
            $allotment = $stmt->fetch();
            
            if ($allotment) {
                sendResponse(true, '', $allotment);
            } else {
                sendResponse(false, 'Allotment not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching allotment: ' . $e->getMessage());
        }
        break;

    case 'update_allotment':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $checkout = !empty($_POST['date_of_checkout']) ? $_POST['date_of_checkout'] : null;
            
            $stmt = $pdo->prepare("UPDATE allotment SET student_id=?, room_id=?, date_of_allotment=?, date_of_checkout=? WHERE allotment_id=?");
            $stmt->execute([
                $_POST['student_id'],
                $_POST['room_id'],
                $_POST['date_of_allotment'],
                $checkout,
                $_POST['id']
            ]);
            sendResponse(true, 'Allotment updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating allotment: ' . $e->getMessage());
        }
        break;

    case 'delete_allotment':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM allotment WHERE allotment_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Allotment deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting allotment: ' . $e->getMessage());
        }
        break;

    // ==================== PAYMENTS ====================
    case 'add_payment':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $receipt = !empty($_POST['receipt_number']) ? $_POST['receipt_number'] : null;
            
            $stmt = $pdo->prepare("INSERT INTO payment (student_id, amount, amount_date, payment_date, payment_type, payment_status, receipt_number) VALUES (?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $_POST['student_id'],
                $_POST['amount'],
                $_POST['amount_date'],
                $_POST['payment_date'],
                $_POST['payment_type'],
                $_POST['payment_status'],
                $receipt
            ]);
            sendResponse(true, 'Payment added successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error adding payment: ' . $e->getMessage());
        }
        break;

    case 'get_payments':
        try {
            $stmt = $pdo->query("
                SELECT 
                    p.*,
                    s.name as student_name
                FROM payment p
                LEFT JOIN student s ON p.student_id = s.student_id
                ORDER BY p.payment_id DESC
            ");
            $payments = $stmt->fetchAll();
            sendResponse(true, '', $payments);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching payments: ' . $e->getMessage());
        }
        break;

    case 'get_payment':
        try {
            $stmt = $pdo->prepare("SELECT * FROM payment WHERE payment_id = ?");
            $stmt->execute([$_GET['id']]);
            $payment = $stmt->fetch();
            
            if ($payment) {
                sendResponse(true, '', $payment);
            } else {
                sendResponse(false, 'Payment not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching payment: ' . $e->getMessage());
        }
        break;

    case 'update_payment':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $receipt = !empty($_POST['receipt_number']) ? $_POST['receipt_number'] : null;
            
            $stmt = $pdo->prepare("UPDATE payment SET student_id=?, amount=?, amount_date=?, payment_date=?, payment_type=?, payment_status=?, receipt_number=? WHERE payment_id=?");
            $stmt->execute([
                $_POST['student_id'],
                $_POST['amount'],
                $_POST['amount_date'],
                $_POST['payment_date'],
                $_POST['payment_type'],
                $_POST['payment_status'],
                $receipt,
                $_POST['id']
            ]);
            sendResponse(true, 'Payment updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating payment: ' . $e->getMessage());
        }
        break;

    case 'delete_payment':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM payment WHERE payment_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Payment deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting payment: ' . $e->getMessage());
        }
        break;

    // ==================== STAFF ====================
    case 'add_staff':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $hostel = !empty($_POST['assigned_hostel']) ? $_POST['assigned_hostel'] : null;
            $salary = !empty($_POST['salary']) ? $_POST['salary'] : null;
            
            $stmt = $pdo->prepare("INSERT INTO staff (name, role, phone, email, assigned_hostel, salary) VALUES (?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $_POST['name'],
                $_POST['role'],
                $_POST['phone'],
                $_POST['email'],
                $hostel,
                $salary
            ]);
            sendResponse(true, 'Staff added successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error adding staff: ' . $e->getMessage());
        }
        break;

    case 'get_staff':
        try {
            $stmt = $pdo->query("
                SELECT 
                    st.*,
                    h.hostel_name
                FROM staff st
                LEFT JOIN hostel h ON st.assigned_hostel = h.hostel_id
                ORDER BY st.staff_id DESC
            ");
            $staff = $stmt->fetchAll();
            sendResponse(true, '', $staff);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching staff: ' . $e->getMessage());
        }
        break;

    case 'get_staff_member':
        try {
            $stmt = $pdo->prepare("SELECT * FROM staff WHERE staff_id = ?");
            $stmt->execute([$_GET['id']]);
            $staff = $stmt->fetch();
            
            if ($staff) {
                sendResponse(true, '', $staff);
            } else {
                sendResponse(false, 'Staff member not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching staff member: ' . $e->getMessage());
        }
        break;

    case 'update_staff':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $hostel = !empty($_POST['assigned_hostel']) ? $_POST['assigned_hostel'] : null;
            $salary = !empty($_POST['salary']) ? $_POST['salary'] : null;
            
            $stmt = $pdo->prepare("UPDATE staff SET name=?, role=?, phone=?, email=?, assigned_hostel=?, salary=? WHERE staff_id=?");
            $stmt->execute([
                $_POST['name'],
                $_POST['role'],
                $_POST['phone'],
                $_POST['email'],
                $hostel,
                $salary,
                $_POST['id']
            ]);
            sendResponse(true, 'Staff updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating staff: ' . $e->getMessage());
        }
        break;

    case 'delete_staff':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM staff WHERE staff_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Staff deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting staff: ' . $e->getMessage());
        }
        break;

    // ==================== ENTRY/EXIT LOGS ====================
    case 'add_log':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("INSERT INTO entryexitlog (student_id, timestphp, event_type) VALUES (?, ?, ?)");
            $stmt->execute([
                $_POST['student_id'],
                $_POST['timestphp'],
                $_POST['event_type']
            ]);
            sendResponse(true, 'Log added successfully', ['id' => $pdo->lastInsertId()]);
        } catch(PDOException $e) {
            sendResponse(false, 'Error adding log: ' . $e->getMessage());
        }
        break;

    case 'get_logs':
        try {
            $stmt = $pdo->query("
                SELECT 
                    e.*,
                    s.name as student_name
                FROM entryexitlog e
                LEFT JOIN student s ON e.student_id = s.student_id
                ORDER BY e.log_id DESC
            ");
            $logs = $stmt->fetchAll();
            sendResponse(true, '', $logs);
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching logs: ' . $e->getMessage());
        }
        break;

    case 'get_log':
        try {
            $stmt = $pdo->prepare("SELECT * FROM entryexitlog WHERE log_id = ?");
            $stmt->execute([$_GET['id']]);
            $log = $stmt->fetch();
            
            if ($log) {
                sendResponse(true, '', $log);
            } else {
                sendResponse(false, 'Log not found');
            }
        } catch(PDOException $e) {
            sendResponse(false, 'Error fetching log: ' . $e->getMessage());
        }
        break;

    case 'update_log':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("UPDATE entryexitlog SET student_id=?, timestphp=?, event_type=? WHERE log_id=?");
            $stmt->execute([
                $_POST['student_id'],
                $_POST['timestphp'],
                $_POST['event_type'],
                $_POST['id']
            ]);
            sendResponse(true, 'Log updated successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error updating log: ' . $e->getMessage());
        }
        break;

    case 'delete_log':
        if ($method !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM entryexitlog WHERE log_id = ?");
            $stmt->execute([$_POST['id']]);
            sendResponse(true, 'Log deleted successfully');
        } catch(PDOException $e) {
            sendResponse(false, 'Error deleting log: ' . $e->getMessage());
        }
        break;

    default:
        sendResponse(false, 'Invalid action or action not specified');
        break;
}
?>