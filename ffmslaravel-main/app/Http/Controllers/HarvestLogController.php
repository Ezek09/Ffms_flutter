<?php

namespace App\Http\Controllers;

use App\Models\HarvestLog;
use App\Models\Pond;
use App\Models\Net;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class HarvestLogController extends Controller
{
    // List harvests (default: pending only)
    public function index(Request $request)
    {
        try {
            $query = HarvestLog::with(['pond:id,name', 'net:id,identifier']);

            // Optional filter by pond
            if ($request->pond_id) {
                $query->where('pond_id', $request->pond_id);
            }

            // Optional filter by status
            $status = $request->status ?? 'pending';
            $query->where('status', $status);

            $harvests = $query->orderBy('created_at', 'desc')->paginate(50);

            return response()->json([
                'data' => $harvests->items(),
                'pagination' => [
                    'total' => $harvests->total(),
                    'per_page' => $harvests->perPage(),
                    'current_page' => $harvests->currentPage(),
                    'last_page' => $harvests->lastPage(),
                ],
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Failed to fetch harvests',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    // Worker submits a harvest request
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'pond_id'        => 'required|exists:ponds,id',
            'net_id'         => 'nullable|exists:nets,id',
            'type'           => 'required|in:grow_out,fingerlings,breeders',
            'species'        => 'required|string|max:100',
            'size_inch'      => 'required|numeric|min:0.1',
            'fish_qty'       => 'required|integer|min:1',
            'price_per_unit' => 'required|numeric|min:0',
            'buyer_name'     => 'nullable|string|max:255'
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $pond = Pond::find($request->pond_id);
        if (!$pond) return response()->json(['message' => 'Pond not found'], 404);

        if (strtolower($pond->type) === 'breeders') {
            return response()->json(['message' => 'Cannot harvest from breeder pond'], 422);
        }

        if ($request->type === 'fingerlings' && !$request->net_id) {
            return response()->json(['message' => 'net_id is required for fingerlings harvest'], 422);
        }

        $total = $request->fish_qty * $request->price_per_unit;

        $harvest = HarvestLog::create([
            'user_id'        => $request->user()->id,
            'pond_id'        => $request->pond_id,
            'net_id'         => $request->net_id ?? null,
            'type'           => $request->type,
            'species'        => $request->species,
            'size_inch'      => $request->size_inch,
            'fish_qty'       => $request->fish_qty,
            'price_per_unit' => $request->price_per_unit,
            'total_amount'   => $total,
            'buyer_name'     => $request->buyer_name,
            'status'         => 'pending',
        ]);

        return response()->json([
            'message' => 'Harvest request created (pending approval)',
            'harvest' => $harvest
        ], 201);
    }

    // Show a single harvest
    public function show($id)
    {
        $harvest = HarvestLog::with(['pond:id,name', 'net:id,identifier'])->find($id);

        if (!$harvest) {
            return response()->json(['message' => 'Harvest not found'], 404);
        }

        return response()->json($harvest);
    }

    // Delete a pending harvest
    public function destroy($id)
    {
        $harvest = HarvestLog::find($id);
        if (!$harvest) return response()->json(['message' => 'Harvest not found'], 404);

        if ($harvest->status !== 'pending') {
            return response()->json(['message' => 'Only pending harvests can be deleted'], 400);
        }

        $harvest->delete();
        return response()->json(['message' => 'Harvest log deleted successfully']);
    }

    // Approve a pending harvest
    public function approve($id)
    {
        $harvest = HarvestLog::find($id);
        if (!$harvest) return response()->json(['message' => 'Harvest not found'], 404);
        if ($harvest->status !== 'pending') return response()->json(['message' => 'Only pending harvests can be approved'], 400);

        $harvest->status = 'approved';
        $harvest->save();

        // Adjust net quantity safely
        if ($harvest->type === 'fingerlings' && $harvest->net_id) {
            $net = Net::find($harvest->net_id);
            if ($net && is_numeric($net->quantity)) {
                $deduct = min($net->quantity, $harvest->fish_qty);
                $net->quantity -= $deduct;
                $net->save();
            }
        }

        // Grow-out: reset all nets in pond
        if ($harvest->type === 'grow_out') {
            Net::where('pond_id', $harvest->pond_id)->update(['quantity' => 0]);
        }

        return response()->json(['message' => 'Harvest approved', 'harvest' => $harvest]);
    }

    // Reject a pending harvest
    public function reject($id)
    {
        $harvest = HarvestLog::find($id);
        if (!$harvest) return response()->json(['message' => 'Harvest not found'], 404);
        if ($harvest->status !== 'pending') return response()->json(['message' => 'Only pending harvests can be rejected'], 400);

        $harvest->status = 'rejected';
        $harvest->save();

        return response()->json(['message' => 'Harvest rejected', 'harvest' => $harvest]);
    }
    // Update a pending harvest
public function update(Request $request, $id)
{
    $workerId = $request->user()->id;

    $harvest = HarvestLog::where('user_id', $workerId)
        ->where('status', 'pending')
        ->find($id);

    if (!$harvest) {
        return response()->json(['message' => 'Pending harvest not found'], 404);
    }

    // Validation
    $validator = Validator::make($request->all(), [
        'fish_qty'       => 'required|integer|min:1',
        'size_inch'      => 'required|numeric|min:0.1',
        'price_per_unit' => 'required|numeric|min:0',
        'buyer_name'     => 'nullable|string|max:255'
    ]);

    if ($validator->fails()) {
        return response()->json(['errors'=>$validator->errors()], 422);
    }

    // Check net quantity if net_id exists
    if ($harvest->type === 'fingerlings' && $harvest->net_id) {
        $net = Net::find($harvest->net_id);
        if ($net && $request->fish_qty > $net->quantity) {
            return response()->json(['message'=>'Insufficient fish in source net'], 400);
        }
    }

    // Update harvest
    $harvest->update([
        'fish_qty'       => $request->fish_qty,
        'size_inch'      => $request->size_inch,
        'price_per_unit' => $request->price_per_unit,
        'buyer_name'     => $request->buyer_name ?? $harvest->buyer_name,
        'total_amount'   => $request->fish_qty * $request->price_per_unit
    ]);

    return response()->json([
        'message' => 'Pending harvest updated successfully',
        'harvest' => $harvest
    ]);
}

}
