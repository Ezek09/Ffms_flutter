<?php

namespace App\Http\Controllers;

use App\Models\Pond;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class PondController extends Controller
{
    /**
     * Get all ponds with assigned workers
     */
    public function allPonds()
    {
        $ponds = Pond::with('workers:id,fullname')
            ->select('id', 'name', 'type', 'category', 'location', 'sqm')
            ->orderBy('name')
            ->get();

        return response()->json(['data' => $ponds]);
    }

    /**
     * Get ponds assigned to specific worker
     */
    public function index(Request $request)
    {
        $worker_id = $request->query('worker_id');

        if (!$worker_id) {
            return response()->json(['data' => []]);
        }

        $query = Pond::whereHas('workers', fn($q) => $q->where('users.id', $worker_id))
            ->select('id', 'name', 'type', 'category', 'location', 'sqm');

        // Filter by type if provided
        if ($request->has('type')) {
            $query->where('type', $request->query('type'));
        }

        $ponds = $query->orderBy('name')->get();

        return response()->json(['data' => $ponds]);
    }

    /**
     * Show a single pond
     */
    public function show($id)
    {
        $pond = Pond::with('workers:id,fullname')
            ->select('id', 'name', 'type', 'category', 'location', 'sqm', 'created_at', 'updated_at')
            ->find($id);

        if (!$pond) {
            return response()->json(['message' => 'Pond not found'], 404);
        }

        return response()->json(['pond' => $pond]);
    }

    /**
     * Store a new pond (NO CAPACITY LIMITS)
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name'      => 'required|string|max:100',
            'type'      => 'required|in:growout,fingerlings,breeders',
            'category'  => 'required|in:mud,concrete',
            'location'  => 'nullable|string|max:255',
            'sqm'       => 'required|numeric|min:1',
            'workers'   => 'nullable|array',
            'workers.*' => 'exists:users,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        DB::beginTransaction();
        try {
            $pond = Pond::create($request->only(['name','type','category','location','sqm']));

            if ($request->has('workers')) {
                $pond->workers()->sync($request->workers);
            }

            $pond->load('workers:id,fullname');

            DB::commit();

            return response()->json([
                'message' => 'Pond created successfully',
                'pond' => $pond
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'errors' => ['general' => ['Failed to create pond: ' . $e->getMessage()]]
            ], 500);
        }
    }

    /**
     * Update existing pond (NO CAPACITY LIMITS)
     */
    public function update(Request $request, $id)
    {
        $pond = Pond::find($id);
        if (!$pond) {
            return response()->json(['message' => 'Pond not found'], 404);
        }

        $validator = Validator::make($request->all(), [
            'name'      => 'required|string|max:100',
            'type'      => 'required|in:growout,fingerlings,breeders',
            'category'  => 'required|in:mud,concrete',
            'location'  => 'nullable|string|max:255',
            'sqm'       => 'required|numeric|min:1',
            'workers'   => 'nullable|array',
            'workers.*' => 'exists:users,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        DB::beginTransaction();
        try {
            $pond->update($request->only(['name','type','category','location','sqm']));

            if ($request->has('workers')) {
                $pond->workers()->sync($request->workers);
            }

            $pond->load('workers:id,fullname');

            DB::commit();

            return response()->json([
                'message' => 'Pond updated successfully',
                'pond' => $pond
            ]);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'errors' => ['general' => ['Failed to update pond: ' . $e->getMessage()]]
            ], 500);
        }
    }

    /**
     * Delete pond
     */
    public function destroy($id)
    {
        $pond = Pond::find($id);
        if (!$pond) {
            return response()->json(['message' => 'Pond not found'], 404);
        }

        DB::beginTransaction();
        try {
            $pond->workers()->detach();
            $pond->delete();

            DB::commit();

            return response()->json(['message' => 'Pond deleted successfully']);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'errors' => ['general' => ['Failed to delete pond: ' . $e->getMessage()]]
            ], 500);
        }
    }
}
