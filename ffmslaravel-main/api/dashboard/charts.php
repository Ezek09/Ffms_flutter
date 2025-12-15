<?php
header("Content-Type: application/json");
require_once "../../config/connection.php";

/*
    FFMS Dashboard Charts API
    Returns monthly totals for:
    - Stocking
    - Harvest
    - Transfer
*/

$response = [
    "success" => true,
    "stocking" => [],
    "harvest"  => [],
    "transfer" => []
];

// Helper to format months 1–12
$months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];

/* -----------------------------------------
   1. Monthly Stocking Chart
--------------------------------------------*/
$sql = "
    SELECT 
        MONTH(created_at) AS month,
        SUM(quantity) AS total
    FROM stocking_logs
    GROUP BY MONTH(created_at)
    ORDER BY MONTH(created_at);
";

$result = $conn->query($sql);

$stockData = array_fill(0, 12, 0);

while ($row = $result->fetch_assoc()) {
    $monthIndex = intval($row['month']) - 1;
    $stockData[$monthIndex] = intval($row['total']);
}

$response["stocking"] = [
    "labels" => $months,
    "data"   => $stockData
];

/* -----------------------------------------
   2. Monthly Harvest Chart
--------------------------------------------*/
$sql = "
    SELECT 
        MONTH(created_at) AS month,
        SUM(quantity) AS total
    FROM harvest_logs
    GROUP BY MONTH(created_at)
    ORDER BY MONTH(created_at);
";

$result = $conn->query($sql);

$harvestData = array_fill(0, 12, 0);

while ($row = $result->fetch_assoc()) {
    $monthIndex = intval($row['month']) - 1;
    $harvestData[$monthIndex] = intval($row['total']);
}

$response["harvest"] = [
    "labels" => $months,
    "data"   => $harvestData
];

/* -----------------------------------------
   3. Monthly Transfers Chart
--------------------------------------------*/
$sql = "
    SELECT 
        MONTH(created_at) AS month,
        SUM(quantity) AS total
    FROM transfer_logs
    GROUP BY MONTH(created_at)
    ORDER BY MONTH(created_at);
";

$result = $conn->query($sql);

$transferData = array_fill(0, 12, 0);

while ($row = $result->fetch_assoc()) {
    $monthIndex = intval($row['month']) - 1;
    $transferData[$monthIndex] = intval($row['total']);
}

$response["transfer"] = [
    "labels" => $months,
    "data"   => $transferData
];

echo json_encode($response);
exit();
