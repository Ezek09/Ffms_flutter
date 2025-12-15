<?php

namespace App\Http\Controllers;

use App\Models\Pond;
use App\Models\WaterParameter;
use Illuminate\Http\Request;

class WaterParameterController extends Controller
{
    // List all ponds with their water parameters
    public function index()
    {
        $ponds = Pond::with('waterParameters')->get();

        $response = $ponds->map(fn($pond) => [
            'pond_id' => $pond->id,
            'pond_name' => $pond->name,
            'parameters' => $pond->waterParameters->map(fn($wp) => [
                'id' => $wp->id,
                'week' => $wp->week,
                'month' => $wp->month,
                'temperature' => $wp->temperature,
                'ph' => $wp->ph,
                'do' => $wp->do,
                'nitrate' => $wp->nitrate,
                'alerts' => $wp->alerts,
                'suggestions' => $wp->suggestions,
                'created_at' => $wp->created_at,
                'updated_at' => $wp->updated_at,
            ]),
        ]);

        return response()->json(['data' => $response]);
    }

    // Record a new water parameter entry
    public function store(Request $request)
    {
        $validated = $request->validate([
            'pond_id' => 'required|exists:ponds,id',
            'week' => 'required|integer|min:1|max:5',
            'month' => 'required|integer|min:1|max:12',
            'temperature' => 'required|numeric',
            'ph' => 'required|numeric',
            'do' => 'required|numeric',
            'nitrate' => 'nullable|numeric',
        ]);

        $wp = WaterParameter::create($validated);

        return response()->json([
            'message' => 'Water parameter recorded successfully',
            'data' => [
                'id' => $wp->id,
                'pond_id' => $wp->pond_id,
                'week' => $wp->week,
                'month' => $wp->month,
                'temperature' => $wp->temperature,
                'ph' => $wp->ph,
                'do' => $wp->do,
                'nitrate' => $wp->nitrate,
                'alerts' => $wp->alerts,
                'suggestions' => $wp->suggestions,
                'created_at' => $wp->created_at,
                'updated_at' => $wp->updated_at,
            ]
        ], 201);
    }

    // Show a specific water parameter
    public function show($id)
    {
        $wp = WaterParameter::find($id);

        if (!$wp) {
            return response()->json(['message' => 'Water parameter not found'], 404);
        }

        return response()->json([
            'id' => $wp->id,
            'pond_id' => $wp->pond_id,
            'week' => $wp->week,
            'month' => $wp->month,
            'temperature' => $wp->temperature,
            'ph' => $wp->ph,
            'do' => $wp->do,
            'nitrate' => $wp->nitrate,
            'alerts' => $wp->alerts,
            'suggestions' => $wp->suggestions,
            'created_at' => $wp->created_at,
            'updated_at' => $wp->updated_at,
        ]);
    }

    // Optional: Update a water parameter entry
    public function update(Request $request, $id)
    {
        $wp = WaterParameter::find($id);

        if (!$wp) {
            return response()->json(['message' => 'Water parameter not found'], 404);
        }

        $validated = $request->validate([
            'week' => 'sometimes|integer|min:1|max:5',
            'month' => 'sometimes|integer|min:1|max:12',
            'temperature' => 'sometimes|numeric',
            'ph' => 'sometimes|numeric',
            'do' => 'sometimes|numeric',
            'nitrate' => 'nullable|numeric',
        ]);

        $wp->update($validated);

        return response()->json([
            'message' => 'Water parameter updated successfully',
            'data' => $wp
        ]);
    }

    // Optional: Delete a water parameter entry
    public function destroy($id)
    {
        $wp = WaterParameter::find($id);

        if (!$wp) {
            return response()->json(['message' => 'Water parameter not found'], 404);
        }

        $wp->delete();

        return response()->json(['message' => 'Water parameter deleted successfully']);
    }
}
