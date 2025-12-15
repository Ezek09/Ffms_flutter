<?php

namespace App\Http\Controllers;

use App\Models\PondSupply;
use Illuminate\Http\Request;

class PondSupplyController extends Controller
{
    
    public function index(Request $request)
    {
        $query = PondSupply::with(['pond', 'user']);

        if ($request->worker_id) {
            $query->where('user_id', $request->worker_id);
        }

        if ($request->pond_id) {
            $query->where('pond_id', $request->pond_id);
        }

        
        $supplies = $query->orderBy('created_at', 'desc')->get();

        return response()->json($supplies);
    }

    public function store(Request $request)
    {
        $request->validate([
            'worker_id' => 'required|exists:users,id',
            'pond_id'   => 'required|exists:ponds,id',
            'item'      => 'required|string|max:255',
            'quantity'  => 'required|numeric|min:0.1',
        ]);

        $supply = PondSupply::create([
            'pond_id'   => $request->pond_id,
            'user_id'   => $request->worker_id,
            'item'      => $request->item,
            'quantity'  => $request->quantity,
            'status'    => 'pending',
        ]);

        $supply->load(['pond', 'user']);

        return response()->json($supply, 201);
    }


    public function updateStatus(Request $request, PondSupply $supply)
    {
        $request->validate([
            'status'     => 'required|in:approved,rejected',
            'unit_price' => 'required_if:status,approved|numeric|min:0',
        ]);

        if ($request->status === 'approved' && is_null($request->unit_price)) {
            return response()->json(['error' => 'Unit price is required to approve'], 422);
        }

        $supply->update([
            'status'     => $request->status,
            'unit_price' => $request->unit_price ?? $supply->unit_price,
        ]);

        $supply->load(['pond', 'user']);
        return response()->json($supply);
    }
}
