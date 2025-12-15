<?php

namespace App\Exports;

use App\Models\StockingLog;
use App\Models\HarvestLog;
use App\Models\TransferLog;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithHeadings;

class ActivityLogExport implements FromCollection, WithHeadings
{
    protected $filters;

    public function __construct($filters = [])
    {
        $this->filters = $filters;
    }

    public function collection()
    {
        $filterCategory = $this->filters['filter'] ?? 'all';
        $filterMonth = $this->filters['month'] ?? null;
        $filterYear = $this->filters['year'] ?? null;
        $filterWorker = $this->filters['worker'] ?? null;

        $stockings = StockingLog::with('pond', 'net', 'user')
            ->when($filterMonth, fn($q) => $q->whereMonth('action_date', $filterMonth))
            ->when($filterYear, fn($q) => $q->whereYear('action_date', $filterYear))
            ->when($filterWorker, fn($q) => $q->where('user_id', $filterWorker))
            ->get()
            ->map(fn($log) => [
                'type' => 'Stocking',
                'date' => $log->action_date,
                'pond' => $log->pond->name ?? 'N/A',
                'net' => $log->net->identifier ?? 'N/A',
                'species' => $log->species,
                'quantity' => $log->quantity,
                'worker' => $log->user->fullname ?? 'N/A',
            ]);

        $harvests = HarvestLog::with('pond', 'net', 'user')
            ->when($filterMonth, fn($q) => $q->whereMonth('created_at', $filterMonth))
            ->when($filterYear, fn($q) => $q->whereYear('created_at', $filterYear))
            ->when($filterWorker, fn($q) => $q->where('user_id', $filterWorker))
            ->get()
            ->map(fn($log) => [
                'type' => 'Harvest',
                'date' => $log->created_at,
                'pond' => $log->pond->name ?? 'N/A',
                'net' => $log->net->identifier ?? 'N/A',
                'species' => $log->species,
                'quantity' => $log->fish_qty,
                'worker' => $log->user->fullname ?? 'N/A',
            ]);

        $transfers = TransferLog::with('fromPond', 'fromNet', 'toNet', 'user')
            ->when($filterMonth, fn($q) => $q->whereMonth('created_at', $filterMonth))
            ->when($filterYear, fn($q) => $q->whereYear('created_at', $filterYear))
            ->when($filterWorker, fn($q) => $q->where('user_id', $filterWorker))
            ->get()
            ->map(fn($log) => [
                'type' => 'Transfer',
                'date' => $log->created_at,
                'pond' => $log->fromPond->name ?? 'N/A',
                'net' => $log->fromNet->identifier ?? 'N/A',
                'species' => 'N/A',
                'quantity' => $log->quantity,
                'worker' => $log->user->fullname ?? 'N/A',
            ]);

        $allLogs = $stockings->concat($harvests)->concat($transfers);

        if ($filterCategory !== 'all') {
            $allLogs = $allLogs->filter(fn($log) => strtolower($log['type']) === strtolower($filterCategory));
        }

        return $allLogs->values();
    }

    public function headings(): array
    {
        return ['Type', 'Date', 'Pond', 'Net', 'Species', 'Quantity', 'Worker'];
    }
}
