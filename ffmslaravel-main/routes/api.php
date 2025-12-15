<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\UserController;
use App\Http\Controllers\PondController;
use App\Http\Controllers\NetController;
use App\Http\Controllers\AssignmentController;
use App\Http\Controllers\HarvestLogController;
use App\Http\Controllers\StockingLogController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\PondSupplyController;
use App\Http\Controllers\TaskController;
use App\Http\Controllers\BreederStockingLogController;
use App\Http\Controllers\WaterParameterController;
use App\Http\Controllers\ActivityLogController;
use App\Http\Controllers\WorkerTransferController;
use App\Http\Controllers\AdminTransferController;
use App\Http\Controllers\TransferLogController;
use App\Http\Controllers\DashboardController;
use Illuminate\Support\Facades\DB;

// Test route - OUTSIDE auth middleware for testing
Route::get('/test-dashboard-public', function () {
    try {
        $pondsCount = DB::table('ponds')->count();
        $harvestCount = DB::table('harvest_logs')->count();
        $breederCount = DB::table('breeder_stocking_logs')->count();
        $suppliesCount = DB::table('pond_supplies')->count();

        $sampleHarvest = DB::table('harvest_logs')->first();
        $harvestColumns = $sampleHarvest ? array_keys((array)$sampleHarvest) : [];
        $hasTypeColumn = in_array('type', $harvestColumns);

        $approvedHarvests = DB::table('harvest_logs')
            ->where('status', 'approved')
            ->count();

        $totalRevenue = DB::table('harvest_logs')
            ->where('status', 'approved')
            ->sum('total_amount');

        $totalExpenses = DB::table('pond_supplies')
            ->where('status', 'approved')
            ->sum(DB::raw('quantity * unit_price'));

        return response()->json([
            'status' => 'success',
            'message' => 'Database connection working!',
            'counts' => [
                'ponds' => $pondsCount,
                'harvests' => $harvestCount,
                'breeders' => $breederCount,
                'supplies' => $suppliesCount,
                'approved_harvests' => $approvedHarvests,
            ],
            'harvest_structure' => [
                'columns' => $harvestColumns,
                'has_type_column' => $hasTypeColumn,
            ],
            'sample_calculations' => [
                'total_revenue' => $totalRevenue,
                'total_expenses' => $totalExpenses,
                'profit' => $totalRevenue - $totalExpenses,
            ],
            'sample_harvest' => $sampleHarvest,
        ]);

    } catch (\Exception $e) {
        return response()->json([
            'status' => 'error',
            'message' => $e->getMessage(),
            'file' => $e->getFile(),
            'line' => $e->getLine(),
        ], 500);
    }
});

Route::get('/fingerlings-dashboard', [DashboardController::class, 'index']);

// Public routes
Route::post('/register', [UserController::class, 'register']);
Route::post('/login', [UserController::class, 'login']);

// Protected routes
Route::middleware('auth:sanctum')->group(function () {

    // ----------------------------
    // Dashboard (Inline for now)
    // ----------------------------
    Route::get('/dashboard', function (Illuminate\Http\Request $request) {
        $pondId = $request->query('pond_id', 0);
        $year = $request->query('year', '');
        $month = $request->query('month', '');

        // Helper function
        $getMonthNumber = function($monthName) {
            $months = [
                'January' => 1, 'February' => 2, 'March' => 3, 'April' => 4,
                'May' => 5, 'June' => 6, 'July' => 7, 'August' => 8,
                'September' => 9, 'October' => 10, 'November' => 11, 'December' => 12
            ];
            return $months[$monthName] ?? null;
        };

        try {
            // Get Summary
            $harvestQuery = DB::table('harvest_logs')->where('status', 'approved');
            $supplyQuery = DB::table('pond_supplies')->where('status', 'approved');
            $breederQuery = DB::table('breeder_stocking_logs');

            if ($pondId) {
                $harvestQuery->where('pond_id', $pondId);
                $supplyQuery->where('pond_id', $pondId);
                $breederQuery->where('pond_id', $pondId);
            }
            if ($year) {
                $harvestQuery->whereYear('created_at', $year);
                $supplyQuery->whereYear('created_at', $year);
                $breederQuery->whereYear('created_at', $year);
            }
            if ($month) {
                $monthNum = $getMonthNumber($month);
                if ($monthNum) {
                    $harvestQuery->whereMonth('created_at', $monthNum);
                    $supplyQuery->whereMonth('created_at', $monthNum);
                    $breederQuery->whereMonth('created_at', $monthNum);
                }
            }

            $totalRevenue = $harvestQuery->sum('total_amount') ?? 0;
            $totalExpenses = DB::table('pond_supplies')
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->when($year, fn($q) => $q->whereYear('created_at', $year))
                ->sum(DB::raw('quantity * unit_price')) ?? 0;

            $totalHarvested = (clone $harvestQuery)->sum('fish_qty') ?? 0;
            $fingerlingsHarvested = (clone $harvestQuery)->where('type', 'fingerlings')->sum('fish_qty') ?? 0;
            $totalBreeders = (clone $breederQuery)->where('action_type', 'stocking')
                ->sum(DB::raw('COALESCE(male_quantity, 0) + COALESCE(female_quantity, 0)')) ?? 0;

            $summary = [
                'totalRevenue' => round($totalRevenue, 2),
                'totalExpenses' => round($totalExpenses, 2),
                'profit' => round($totalRevenue - $totalExpenses, 2),
                'profitMargin' => $totalRevenue > 0 ? round((($totalRevenue - $totalExpenses) / $totalRevenue) * 100, 2) : 0,
                'totalHarvested' => (int)$totalHarvested,
                'fingerlingsHarvested' => (int)$fingerlingsHarvested,
                'totalBreeders' => (int)$totalBreeders,
                'activePonds' => $pondId ? 1 : DB::table('ponds')->count(),
            ];

            // Get Ponds
            $ponds = DB::table('ponds')->select('id', 'name')->get();

            // Get Filter Options
            $years = DB::table('harvest_logs')
                ->selectRaw('DISTINCT YEAR(created_at) as year')
                ->whereNotNull('created_at')
                ->orderBy('year', 'desc')
                ->pluck('year')
                ->toArray();

            $filterOptions = [
                'years' => $years,
                'months' => ['January', 'February', 'March', 'April', 'May', 'June',
                            'July', 'August', 'September', 'October', 'November', 'December'],
            ];

            // Monthly Revenue
            $currentYear = $year ?: date('Y');
            $revenues = DB::table('harvest_logs')
                ->select(DB::raw('MONTH(created_at) as month, SUM(total_amount) as amount'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->whereYear('created_at', $currentYear)
                ->groupBy(DB::raw('MONTH(created_at)'))
                ->get()->keyBy('month');

            $expenses = DB::table('pond_supplies')
                ->select(DB::raw('MONTH(created_at) as month, SUM(quantity * unit_price) as amount'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->whereYear('created_at', $currentYear)
                ->groupBy(DB::raw('MONTH(created_at)'))
                ->get()->keyBy('month');

            $monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
            $monthlyRevenue = [];
            for ($i = 1; $i <= 12; $i++) {
                $rev = $revenues->get($i)->amount ?? 0;
                $exp = $expenses->get($i)->amount ?? 0;
                $monthlyRevenue[] = [
                    'month' => $monthNames[$i - 1],
                    'revenue' => $rev,
                    'expenses' => $exp,
                    'profit' => $rev - $exp,
                ];
            }

            // Yearly Revenue
            $yearlyRevenues = DB::table('harvest_logs')
                ->select(DB::raw('YEAR(created_at) as year, SUM(total_amount) as amount'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->groupBy(DB::raw('YEAR(created_at)'))
                ->orderBy('year')
                ->get()->keyBy('year');

            $yearlyExpenses = DB::table('pond_supplies')
                ->select(DB::raw('YEAR(created_at) as year, SUM(quantity * unit_price) as amount'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->groupBy(DB::raw('YEAR(created_at)'))
                ->orderBy('year')
                ->get()->keyBy('year');

            $allYears = array_unique(array_merge($yearlyRevenues->keys()->toArray(), $yearlyExpenses->keys()->toArray()));
            sort($allYears);

            $yearlyRevenue = [];
            foreach ($allYears as $y) {
                $rev = $yearlyRevenues->get($y)->amount ?? 0;
                $exp = $yearlyExpenses->get($y)->amount ?? 0;
                $yearlyRevenue[] = [
                    'year' => (string)$y,
                    'revenue' => $rev,
                    'expenses' => $exp,
                    'profit' => $rev - $exp,
                ];
            }

            // Monthly Harvest
            $harvests = DB::table('harvest_logs')
                ->select(DB::raw('MONTH(created_at) as month, SUM(fish_qty) as quantity'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->whereYear('created_at', $currentYear)
                ->groupBy(DB::raw('MONTH(created_at)'))
                ->get()->keyBy('month');

            $monthlyHarvest = [];
            for ($i = 1; $i <= 12; $i++) {
                $monthlyHarvest[] = [
                    'month' => $monthNames[$i - 1],
                    'quantity' => $harvests->get($i)->quantity ?? 0,
                ];
            }

            // Yearly Harvest
            $yearlyHarvests = DB::table('harvest_logs')
                ->select(DB::raw('YEAR(created_at) as year, SUM(fish_qty) as quantity'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->groupBy(DB::raw('YEAR(created_at)'))
                ->orderBy('year')
                ->get();

            $yearlyHarvest = [];
            foreach ($yearlyHarvests as $h) {
                $yearlyHarvest[] = [
                    'year' => (string)$h->year,
                    'quantity' => $h->quantity,
                ];
            }

            // Fingerlings Production
            $breederQ = DB::table('breeder_stocking_logs')
                ->where('action_type', 'stocking')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->when($year, fn($q) => $q->whereYear('created_at', $year))
                ->when($month && $getMonthNumber($month), fn($q) => $q->whereMonth('created_at', $getMonthNumber($month)));

            $maleCount = (clone $breederQ)->sum('male_quantity') ?? 0;
            $femaleCount = (clone $breederQ)->sum('female_quantity') ?? 0;
            $totalBreedersCount = $maleCount + $femaleCount;

            $fingerlingsQ = DB::table('harvest_logs')
                ->where('status', 'approved')
                ->where('type', 'fingerlings')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->when($year, fn($q) => $q->whereYear('created_at', $year))
                ->when($month && $getMonthNumber($month), fn($q) => $q->whereMonth('created_at', $getMonthNumber($month)));

            $fingerlingsHarvestedTotal = (clone $fingerlingsQ)->sum('fish_qty') ?? 0;
            $fingerlingsRevenueTotal = (clone $fingerlingsQ)->sum('total_amount') ?? 0;
            $efficiency = $totalBreedersCount > 0 ? round($fingerlingsHarvestedTotal / $totalBreedersCount, 2) : 0;

            $monthlyProduction = DB::table('harvest_logs')
                ->select(DB::raw('DATE_FORMAT(created_at, "%Y-%m") as month, SUM(fish_qty) as quantity'))
                ->where('status', 'approved')
                ->where('type', 'fingerlings')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->when($year, fn($q) => $q->whereYear('created_at', $year))
                ->groupBy(DB::raw('DATE_FORMAT(created_at, "%Y-%m")'))
                ->orderBy('month')
                ->get();

            $fingerlingsProduction = [
                'totalBreeders' => (int)$totalBreedersCount,
                'maleCount' => (int)$maleCount,
                'femaleCount' => (int)$femaleCount,
                'fingerlingsHarvested' => (int)$fingerlingsHarvestedTotal,
                'fingerlingsRevenue' => round($fingerlingsRevenueTotal, 2),
                'productionEfficiency' => $efficiency,
                'monthlyTrend' => $monthlyProduction,
            ];

            // Revenue by Type
            $revenueByType = DB::table('harvest_logs')
                ->select(DB::raw('COALESCE(type, "general") as type, SUM(total_amount) as revenue, SUM(fish_qty) as quantity'))
                ->where('status', 'approved')
                ->when($pondId, fn($q) => $q->where('pond_id', $pondId))
                ->when($year, fn($q) => $q->whereYear('created_at', $year))
                ->when($month && $getMonthNumber($month), fn($q) => $q->whereMonth('created_at', $getMonthNumber($month)))
                ->groupBy('type')
                ->get()
                ->map(function($item) {
                    return [
                        'type' => ucfirst($item->type ?? 'General'),
                        'revenue' => round($item->revenue ?? 0, 2),
                        'quantity' => (int)($item->quantity ?? 0),
                    ];
                });

            return response()->json([
                'summary' => $summary,
                'ponds' => $ponds,
                'filterOptions' => $filterOptions,
                'monthlyRevenue' => $monthlyRevenue,
                'yearlyRevenue' => $yearlyRevenue,
                'monthlyHarvest' => $monthlyHarvest,
                'yearlyHarvest' => $yearlyHarvest,
                'fingerlingsProduction' => $fingerlingsProduction,
                'revenueByType' => $revenueByType,
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'error' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ], 500);
        }
    });

    // ----------------------------
    // Activity Log (Unified View)
    // ----------------------------
    Route::get('/activity-log', [ActivityLogController::class, 'index']);
    Route::get('/activity-log/export', [ActivityLogController::class, 'export']);
    Route::get('/activity-log/approved', [ActivityLogController::class, 'approvedLogs']);

    // ----------------------------
    // User Management
    // ----------------------------
    Route::get('/users/pending', [UserController::class, 'pending']);
    Route::put('/users/{id}/approve', [UserController::class, 'approve']);
    Route::put('/users/{id}/reject', [UserController::class, 'reject']);
    Route::get('/users/workers/approved', [UserController::class, 'approvedWorkers']);

    // ----------------------------
    // Ponds & Nets
    // ----------------------------
    Route::get('/ponds/all', [PondController::class, 'allPonds']);
    Route::apiResource('ponds', PondController::class);
    Route::get('/ponds/{id}/status', [PondController::class, 'getPondStatus']);
    Route::get('/assigned-ponds', [PondController::class, 'index']);
    Route::apiResource('nets', NetController::class);

    // ----------------------------
    // Assignments
    // ----------------------------
    Route::apiResource('assignments', AssignmentController::class);
    Route::get('/assignments/worker/{user_id}', [AssignmentController::class, 'getByWorker']);

    // ----------------------------
    // Harvest Logs
    // ----------------------------
    Route::get('harvest-logs', [HarvestLogController::class,'index']);
    Route::post('harvest-logs', [HarvestLogController::class,'store']);
    Route::get('harvest-logs/{id}', [HarvestLogController::class,'show']);
    Route::delete('harvest-logs/{id}', [HarvestLogController::class,'destroy']);
    Route::put('harvest-logs/{id}/approve', [HarvestLogController::class, 'approve']);
    Route::put('harvest-logs/{id}/reject', [HarvestLogController::class, 'reject']);
    Route::put('harvest-logs/{id}', [HarvestLogController::class, 'update']);

    // ----------------------------
    // Stocking Logs
    // ----------------------------
    Route::get('stocking-logs', [StockingLogController::class,'index']);
    Route::post('stocking-logs', [StockingLogController::class,'store']);
    Route::delete('stocking-logs/{id}', [StockingLogController::class,'destroy']);
    Route::get('stocking-logs/{pond_id}/worker/{user_id}', [StockingLogController::class,'getByWorker']);

    // ----------------------------
    // Breeder Stocking Logs
    // ----------------------------
    Route::get('/breederlogs', [BreederStockingLogController::class, 'index']);
    Route::post('/breederlogs', [BreederStockingLogController::class, 'store']);
    Route::put('/breederlogs/{id}', [BreederStockingLogController::class, 'update']);
    Route::delete('/breederlogs/{id}', [BreederStockingLogController::class, 'destroy']);

    // ----------------------------
    // Worker Transfer Routes
    // ----------------------------
    Route::get('worker/transfers', [WorkerTransferController::class, 'index']);
    Route::post('worker/transfers', [WorkerTransferController::class, 'store']);
    Route::delete('worker/transfers/{id}', [WorkerTransferController::class, 'destroy']);
    Route::put('worker/transfers/{id}', [WorkerTransferController::class, 'update']); 

    // ----------------------------
    // Admin Transfer Routes
    // ----------------------------
    Route::get('admin/transfers', [TransferLogController::class, 'index']);
    Route::get('admin/transfers/pending', [TransferLogController::class, 'pending']);
    Route::put('admin/transfers/{id}/approve', [TransferLogController::class, 'approve']);
    Route::put('admin/transfers/{id}/reject', [TransferLogController::class, 'reject']);

    // ----------------------------
    // Pond Supplies
    // ----------------------------
    Route::get('/pond-supplies', [PondSupplyController::class,'index']);
    Route::post('/pond-supplies', [PondSupplyController::class,'store']);
    Route::put('/pond-supplies/{supply}', [PondSupplyController::class,'updateStatus']);

    // ----------------------------
    // Reports
    // ----------------------------
    Route::get('/reports', [ReportController::class, 'index']);
    Route::post('/reports', [ReportController::class, 'store']);
    Route::put('/reports/{id}', [ReportController::class, 'update']);
    Route::delete('/reports/{id}', [ReportController::class, 'destroy']);

    // ----------------------------
    // Tasks
    // ⭐ IMPORTANT: Specific routes BEFORE dynamic {id} routes!
    // ----------------------------
    Route::get('/tasks/ponds', [TaskController::class, 'tasksForPondWorker']);
    Route::post('/tasks/assign', [TaskController::class, 'assignToPond']);
    Route::put('/pond-tasks/{id}/status', [TaskController::class, 'updateStatus']);
    Route::get('/tasks', [TaskController::class, 'index']);
    Route::post('/tasks', [TaskController::class, 'store']);
    Route::get('/tasks/{id}', [TaskController::class, 'show']);
    Route::put('/tasks/{id}', [TaskController::class, 'update']);
    Route::delete('/tasks/{id}', [TaskController::class, 'destroy']);

    // ----------------------------
    // Water Parameters
    // ----------------------------
    Route::get('/water-parameters', [WaterParameterController::class, 'index']);
    Route::get('/water-parameters/{id}', [WaterParameterController::class, 'show']);
    Route::post('/water-parameters', [WaterParameterController::class, 'store']);

    // ----------------------------
    // Test endpoint
    // ----------------------------
    Route::get('/test', function () {
        return response()->json(['message' => 'API working with auth!']);
    });

});