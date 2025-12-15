<?php

namespace App\Http\Controllers;

use App\Models\Report;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ReportController extends Controller
{
 
    public function index()
    {
        $reports = Report::with(['pond:id,name', 'worker:id,fullname'])
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json(['data' => $reports]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'pond_id' => 'required|exists:ponds,id',
            'worker_id' => 'required|exists:users,id',
            'reason' => 'required|string',
            'image' => 'nullable|image|mimes:jpg,jpeg,png|max:2048'
        ]);

        $imagePath = $request->hasFile('image')
            ? $request->file('image')->store('reports', 'public')
            : null;

        $report = Report::create([
            'pond_id' => $request->pond_id,
            'worker_id' => $request->worker_id,
            'reason' => $request->reason,
            'image' => $imagePath,
        ]);

        $report->load(['pond:id,name', 'worker:id,fullname']);

        return response()->json([
            'message' => 'Report submitted successfully!',
            'data' => $report
        ], 201);
    }

   
    public function update(Request $request, $id)
    {
        $report = Report::findOrFail($id);

        $request->validate([
            'status' => 'required|in:Pending,Reviewed,Resolved',
        ]);

        $report->update(['status' => $request->status]);

        $report->load(['pond:id,name', 'worker:id,fullname']);

        return response()->json([
            'message' => 'Report updated successfully',
            'data' => $report
        ]);
    }


    public function destroy($id)
    {
        $report = Report::findOrFail($id);

        
        if ($report->image) {
            Storage::disk('public')->delete($report->image);
        }

        $report->delete();

        return response()->json(['message' => 'Report deleted successfully']);
    }
}
