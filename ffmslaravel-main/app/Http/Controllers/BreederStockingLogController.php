<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\BreederStockingLog;
use App\Models\Pond;

class BreederStockingLogController extends Controller
{
    /**
     * Store a new breeder stocking log
     */
    public function store(Request $request)
    {
        $request->validate([
            'pond_id'         => 'required|exists:ponds,id',
            'species'         => 'required|string|max:255',
            'male_quantity'   => 'required|integer|min:0',
            'female_quantity' => 'required|integer|min:0',
            'action_type'     => 'required|string|max:255',
            'action_date'     => 'required|date',
            'hapa_name'       => 'nullable|string|max:255',
        ]);

        $pond = Pond::findOrFail($request->pond_id);
        $pondType = strtolower($pond->type);

        if ($pondType !== 'breeders') {
            return response()->json([
                'errors' => ['pond_id' => ['Only breeders ponds can use this log']]
            ], 422);
        }

        // Maximum breeders per pond (example: 5 breeders per sqm)
        $maxBreeders = $pond->sqm * 5;
        $currentTotal = BreederStockingLog::where('pond_id', $pond->id)
            ->sum('male_quantity') + BreederStockingLog::where('pond_id', $pond->id)
            ->sum('female_quantity');

        $newTotal = $request->male_quantity + $request->female_quantity;

        if (($currentTotal + $newTotal) > $maxBreeders) {
            return response()->json([
                'errors' => ['quantity' => ["Exceeds maximum breeders allowed for this pond ({$maxBreeders})"]]
            ], 422);
        }

        $log = BreederStockingLog::create([
            'user_id'         => $request->user()->id,  
            'pond_id'         => $pond->id,
            'species'         => $request->species,
            'male_quantity'   => $request->male_quantity,
            'female_quantity' => $request->female_quantity,
            'action_type'     => $request->action_type,
            'action_date'     => $request->action_date,
            'hapa_name'       => $request->hapa_name,
        ]);

        return response()->json([
            'message' => 'Breeder stocking log created successfully.',
            'log'     => $log
        ], 201);
    }

    /**
     * List breeder logs (optionally by pond)
     */
    public function index(Request $request)
    {
        $query = BreederStockingLog::with([
            'pond:id,name',
            'user:id,fullname'
        ]);

        if ($request->pond_id) {
            $query->where('pond_id', $request->pond_id);
        }

        return response()->json([
            'data' => $query->orderBy('action_date', 'desc')->paginate(50)
        ]);
    }

    /**
     * List logs for a specific worker
     */
    public function getByWorker(Request $request, $pond_id)
    {
        return response()->json([
            'data' => BreederStockingLog::with(['pond:id,name'])
                ->where('pond_id', $pond_id)
                ->where('user_id', $request->user()->id)
                ->orderBy('action_date', 'desc')
                ->paginate(50)
        ]);
    }

    /**
     * Delete a breeder log
     */
    public function destroy($id)
    {
        $log = BreederStockingLog::find($id);

        if (!$log) {
            return response()->json(['message' => 'Log not found'], 404);
        }

        $log->delete();

        return response()->json(['message' => 'Deleted successfully']);
    }
}
