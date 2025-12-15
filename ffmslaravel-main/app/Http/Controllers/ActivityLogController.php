<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\HarvestLog;
use App\Models\StockingLog;
use App\Models\TransferLog;
use App\Models\BreederStockingLog;
use Illuminate\Support\Facades\DB;

class ActivityLogController extends Controller
{
    /**
     * Get all activity logs with advanced filtering
     */
    public function index(Request $request)
    {
        try {
            $userId = $request->user()->id;
            $role   = $request->user()->role;

            $filter = $request->get('filter', 'all');
            $month = $request->get('month');
            $year = $request->get('year');
            $workerId = $request->get('worker');
            $status = $request->get('status'); 
            $transferType = $request->get('transfer_type'); 

            $logs = collect();

            // ------------------------------
            // 1️⃣ Harvest Logs
            // ------------------------------
            if (in_array($filter, ['all', 'harvest'])) {
                $harvestQuery = HarvestLog::with(['pond', 'net', 'user']);
                
                if ($role !== 'admin') $harvestQuery->where('user_id', $userId);
                if ($workerId) $harvestQuery->where('user_id', $workerId);
                if ($month) $harvestQuery->whereMonth('created_at', $month);
                if ($year) $harvestQuery->whereYear('created_at', $year);
                if ($status) $harvestQuery->where('status', $status);

                $harvests = $harvestQuery->get()->map(fn($h) => [
                    'id' => $h->id,
                    'action' => 'harvest',
                    'type' => 'Harvest',
                    'category' => 'harvest',
                    'pond' => optional($h->pond)->name ?? 'N/A',
                    'pond_type' => optional($h->pond)->type ?? 'N/A',
                    'net' => optional($h->net)->identifier ?? 'N/A',
                    'species' => $h->species,
                    'quantity' => $h->fish_qty,
                    'fish_qty' => $h->fish_qty,
                    'size_inch' => $h->size_inch,
                    'price_per_unit' => $h->price_per_unit,
                    'total_amount' => $h->total_amount,
                    'buyer_name' => $h->buyer_name,
                    'details' => "Type: {$h->type}, Size: {$h->size_inch}\", Price: ₱{$h->price_per_unit}, Total: ₱{$h->total_amount}, Buyer: {$h->buyer_name}",
                    'worker' => optional($h->user)->fullname ?? 'N/A',
                    'worker_id' => $h->user_id,
                    'status' => $h->status,
                    'transfer_type' => null,
                    'transfer_type_label' => null,
                    'date' => $h->created_at,
                    'created_at' => $h->created_at,
                ]);

                $logs = $logs->merge($harvests);
            }

            // ------------------------------
            // 2️⃣ Stocking Logs
            // ------------------------------
            if (in_array($filter, ['all', 'stocking'])) {
                $stockingQuery = StockingLog::with(['pond', 'net', 'user']);
                
                if ($role !== 'admin') $stockingQuery->where('user_id', $userId);
                if ($workerId) $stockingQuery->where('user_id', $workerId);
                if ($month) $stockingQuery->whereMonth('action_date', $month);
                if ($year) $stockingQuery->whereYear('action_date', $year);

                $stockings = $stockingQuery->get()->map(fn($s) => [
                    'id' => $s->id,
                    'action' => 'stocking',
                    'type' => 'Stocking',
                    'category' => 'stocking',
                    'pond' => optional($s->pond)->name ?? 'N/A',
                    'pond_type' => optional($s->pond)->type ?? 'N/A',
                    'net' => optional($s->net)->identifier ?? 'N/A',
                    'species' => $s->species,
                    'quantity' => $s->quantity,
                    'details' => "Action: {$s->action_type}",
                    'worker' => optional($s->user)->fullname ?? 'N/A',
                    'worker_id' => $s->user_id,
                    'action_type' => $s->action_type,
                    'action_date' => $s->action_date,
                    'status' => 'approved',
                    'transfer_type' => null,
                    'transfer_type_label' => null,
                    'date' => $s->action_date ?? $s->created_at,
                    'created_at' => $s->created_at,
                ]);

                $logs = $logs->merge($stockings);
            }

            // ------------------------------
            // 3️⃣ Transfer Logs
            // ------------------------------
            if (in_array($filter, ['all', 'transfer'])) {
                $transferQuery = TransferLog::with(['fromPond', 'fromNet', 'toNet', 'user']);
                
                if ($role !== 'admin') $transferQuery->where('user_id', $userId);
                if ($workerId) $transferQuery->where('user_id', $workerId);
                if ($month) $transferQuery->whereMonth('created_at', $month);
                if ($year) $transferQuery->whereYear('created_at', $year);
                if ($status) $transferQuery->where('status', $status);

                $transfers = $transferQuery->get()->map(function($t) use ($transferType) {
                    $fromPondType = strtolower(optional($t->fromPond)->type ?? '');
                    $determinedTransferType = null;
                    $transferTypeLabel = null;

                    if ($fromPondType === 'breeders') {
                        $determinedTransferType = 'breeder_to_net';
                        $transferTypeLabel = 'Breeder → Net';
                    } elseif ($fromPondType === 'fingerlings') {
                        $determinedTransferType = 'fingerlings_to_growout';
                        $transferTypeLabel = 'Fingerlings → Grow-out';
                    }

                    if ($transferType && $determinedTransferType !== $transferType) return null;

                    $toPondName = 'N/A';
                    if ($t->to_pond_id) {
                        $toPond = DB::table('ponds')->where('id', $t->to_pond_id)->first();
                        $toPondName = $toPond->name ?? 'N/A';
                    }

                    return [
                        'id' => $t->id,
                        'action' => 'transfer',
                        'type' => 'Transfer',
                        'category' => 'transfer',
                        'pond' => optional($t->fromPond)->name ?? 'N/A',
                        'pond_type' => optional($t->fromPond)->type ?? 'N/A',
                        'from_pond' => optional($t->fromPond)->name ?? 'N/A',
                        'net' => optional($t->fromNet)->identifier ?? 'N/A',
                        'from_net' => optional($t->fromNet)->identifier ?? 'N/A',
                        'to_net' => optional($t->toNet)->identifier ?? 'N/A',
                        'to_pond_name' => $toPondName,
                        'species' => 'N/A',
                        'quantity' => $t->quantity,
                        'details' => "From: ".optional($t->fromPond)->name." (Net: ".optional($t->fromNet)->identifier.") → To: {$toPondName} (Net: ".optional($t->toNet)->identifier.")",
                        'worker' => optional($t->user)->fullname ?? 'N/A',
                        'worker_id' => $t->user_id,
                        'status' => $t->status,
                        'transfer_type' => $determinedTransferType,
                        'transfer_type_label' => $transferTypeLabel,
                        'date' => $t->created_at,
                        'created_at' => $t->created_at,
                    ];
                })->filter();

                $logs = $logs->merge($transfers);
            }

            // ------------------------------
            // 4️⃣ Breeder Stocking Logs
            // ------------------------------
            if (in_array($filter, ['all', 'breeder_stocking'])) {
                $breederQuery = BreederStockingLog::with(['pond', 'user']);
                
                if ($role !== 'admin') $breederQuery->where('user_id', $userId);
                if ($workerId) $breederQuery->where('user_id', $workerId);
                if ($month) $breederQuery->whereMonth('action_date', $month);
                if ($year) $breederQuery->whereYear('action_date', $year);

                $breeders = $breederQuery->get()->map(fn($b) => [
                    'id' => $b->id,
                    'action' => 'breeder_stocking',
                    'type' => 'Breeder Stocking',
                    'category' => 'breeder_stocking',
                    'pond' => optional($b->pond)->name ?? 'N/A',
                    'pond_type' => optional($b->pond)->type ?? 'N/A',
                    'net' => $b->hapa_name ?? 'N/A',
                    'species' => $b->species,
                    'quantity' => ($b->male_quantity ?? 0) + ($b->female_quantity ?? 0),
                    'male_quantity' => $b->male_quantity,
                    'female_quantity' => $b->female_quantity,
                    'details' => "Male: {$b->male_quantity}, Female: {$b->female_quantity}, Action: {$b->action_type}",
                    'worker' => optional($b->user)->fullname ?? 'N/A',
                    'worker_id' => $b->user_id,
                    'action_type' => $b->action_type,
                    'status' => 'approved',
                    'transfer_type' => null,
                    'transfer_type_label' => null,
                    'date' => $b->action_date ?? $b->created_at,
                    'created_at' => $b->created_at,
                ]);

                $logs = $logs->merge($breeders);
            }

            // ------------------------------
            // Sort by date descending
            // ------------------------------
            $logs = $logs->sortByDesc('created_at')->values();

            return response()->json([
                'success' => true,
                'data' => $logs,
                'total' => $logs->count()
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to fetch activity logs',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Export activity logs to CSV
     */
    public function export(Request $request)
    {
        try {
            $response = $this->index($request);
            $responseData = $response->getData(true);

            if (!$responseData['success']) {
                return response()->json(['message' => 'Export failed'], 500);
            }

            $logs = collect($responseData['data']);
            $filename = 'activity_log_' . date('Y-m-d_His') . '.csv';

            $headers = [
                'Content-Type' => 'text/csv',
                'Content-Disposition' => "attachment; filename=\"$filename\"",
                'Pragma' => 'no-cache',
                'Cache-Control' => 'must-revalidate, post-check=0, pre-check=0',
                'Expires' => '0'
            ];

            $callback = function() use ($logs) {
                $file = fopen('php://output', 'w');
                fprintf($file, chr(0xEF).chr(0xBB).chr(0xBF));
            
                // CSV Headers
                fputcsv($file, [
                    'Action', 'Date', 'Pond', 'Pond Type', 'Net/Hapa', 'Species', 'Quantity',
                    'Type', 'Size (inch)', 'Price per Unit', 'Total Amount', 'Buyer', 
                    'Worker', 'Status', 'Transfer Type'
                ]);
            
                foreach ($logs as $log) {
                    fputcsv($file, [
                        $log['type'] ?? 'N/A',
                        $log['date'] ?? $log['created_at'],
                        $log['pond'] ?? 'N/A',
                        $log['pond_type'] ?? 'N/A',
                        $log['net'] ?? 'N/A',
                        $log['species'] ?? 'N/A',
                        $log['quantity'] ?? 'N/A',
                        $log['fish_qty'] ?? 'N/A',
                        $log['size_inch'] ?? 'N/A',
                        $log['price_per_unit'] ?? 'N/A',
                        $log['total_amount'] ?? 'N/A',
                        $log['buyer_name'] ?? 'N/A',
                        $log['worker'] ?? 'N/A',
                        $log['status'] ?? 'N/A',
                        $log['transfer_type_label'] ?? 'N/A',
                    ]);
                }
            
                fclose($file);
            };
            
            return response()->stream($callback, 200, $headers);

        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Export failed',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
