<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\StockingLog;
use App\Models\Net;
use App\Models\Pond;

class StockingLogController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'user_id'     => 'required|exists:users,id',
            'pond_id'     => 'required|exists:ponds,id',
            'species'     => 'required|string',
            'quantity'    => 'required|integer|min:1',
            'action_type' => 'required|string',
            'action_date' => 'required|date',
            'hapa_name'   => 'nullable|string',
            'net_id'      => 'nullable|exists:nets,id',
        ]);

        $pond = Pond::find($request->pond_id);

        if (!$pond) {
            return response()->json([
                'errors' => ['pond' => ['Pond not found']]
            ], 404);
        }

        $pondType = strtolower($pond->type);

        // ===================================================
        // GROW-OUT LOGIC: FINGERLINGS ONLY
        // ===================================================
        if ($pondType === 'grow_out') {

            // ❌ Reject adults immediately
            if (strtolower($request->species) !== 'fingerlings') {
                return response()->json([
                    'errors' => [
                        'species' => ['Only fingerlings can be stocked in grow-out ponds.']
                    ]
                ], 422);
            }

            // Base maximum capacity of the pond (example: 500)
            $baseCapacity = $pond->max_capacity;

            // Apply 20% mortality allowance
            $allowedCapacity = $baseCapacity * 1.20;

            // Current total fish inside pond
            $currentQty = StockingLog::where('pond_id', $pond->id)->sum('quantity');
        }

        // ===================================================
        // BREEDER PONDS (unchanged)
        // ===================================================
        elseif ($pondType === 'breeder') {

            // 20,000 per net
            $allowedCapacity = 20000;

            if ($request->net_id) {
                $currentQty = StockingLog::where('net_id', $request->net_id)->sum('quantity');
            } else {
                $currentQty = 0;
            }
        }

        else {
            return response()->json(['errors' => ['pond' => ['Unknown pond type']]], 422);
        }

        // ===================================================
        // CAPACITY VALIDATION
        // ===================================================
        if (($currentQty + $request->quantity) > $allowedCapacity) {
            $remaining = $allowedCapacity - $currentQty;

            return response()->json([
                'errors' => [
                    'quantity' => [
                        "Adding {$request->quantity} exceeds max allowed. Remaining capacity: {$remaining}"
                    ]
                ]
            ], 422);
        }

        // ===================================================
        // HANDLING NETS (for breeders only)
        // ===================================================
        $net_id = null;

        if ($pondType === 'breeder') {

            if (!empty($request->hapa_name)) {
                $net = Net::create([
                    'pond_id'    => $request->pond_id,
                    'identifier' => $request->hapa_name,
                    'quantity'   => 0,
                ]);
                $net_id = $net->id;
            }

            elseif ($request->net_id) {
                $net_id = $request->net_id;
                $net = Net::find($net_id);

                if ($net) {
                    $net->quantity += $request->quantity;
                    $net->save();
                }
            }
        }

        // ===================================================
        // SAVE STOCKING LOG
        // ===================================================
        $log = StockingLog::create([
            'user_id'     => $request->user_id,
            'pond_id'     => $request->pond_id,
            'net_id'      => $net_id,
            'species'     => $request->species,
            'quantity'    => $request->quantity,
            'action_type' => $request->action_type,
            'action_date' => $request->action_date,
        ]);

        $log->load('net');

        return response()->json([
            'message' => 'Stocking log created successfully',
            'log'     => $log
        ], 201);
    }
}
