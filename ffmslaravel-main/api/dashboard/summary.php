<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");

// Database Connection
$conn = new mysqli("localhost", "root", "", "ffms_db");

if ($conn->connect_error) {
    echo json_encode([
        "success" => false,
        "message" => "Database connection failed"
    ]);
    exit;
}

/*
|--------------------------------------------------------------------------
| 1. TOTAL PONDS
|--------------------------------------------------------------------------
*/
$ponds = $conn->query("SELECT COUNT(*) AS total FROM ponds")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| 2. TOTAL NETS
|--------------------------------------------------------------------------
*/
$nets = $conn->query("SELECT COUNT(*) AS total FROM nets")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| 3. TOTAL STOCK (Fingerlings Count in All Ponds)
|--------------------------------------------------------------------------
*/
$stock = $conn->query("
    SELECT COALESCE(SUM(quantity), 0) AS total 
    FROM stocking_logs
")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| 4. TOTAL HARVEST
|--------------------------------------------------------------------------
*/
$harvest = $conn->query("
    SELECT COALESCE(SUM(quantity), 0) AS total 
    FROM harvest_logs
")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| 5. TOTAL TRANSFERS
|--------------------------------------------------------------------------
*/
$transfers = $conn->query("
    SELECT COALESCE(SUM(quantity), 0) AS total 
    FROM transfers
")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| 6. TOTAL WORKERS
|--------------------------------------------------------------------------
*/
$workers = $conn->query("
    SELECT COUNT(*) AS total 
    FROM users 
    WHERE role = 'worker'
")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| 7. TOTAL WATER ALERTS (Unsafe water records)
|--------------------------------------------------------------------------
| Criteria:
|   temperature > 33
|   ph < 6.5 OR ph > 9
|   do < 4 (dissolved oxygen)
|--------------------------------------------------------------------------
*/
$alerts = $conn->query("
    SELECT COUNT(*) AS total
    FROM water_parameters
    WHERE temperature > 33 
       OR ph < 6.5 OR ph > 9
       OR do_level < 4
")->fetch_assoc()["total"];

/*
|--------------------------------------------------------------------------
| Output JSON
|--------------------------------------------------------------------------
*/
echo json_encode([
    "success" => true,
    "summary" => [
        "total_ponds"      => (int)$ponds,
        "total_nets"       => (int)$nets,
        "total_stock"      => (int)$stock,
        "total_harvest"    => (int)$harvest,
        "total_transfers"  => (int)$transfers,
        "total_workers"    => (int)$workers,
        "total_alerts"     => (int)$alerts
    ]
], JSON_PRETTY_PRINT);

$conn->close();
