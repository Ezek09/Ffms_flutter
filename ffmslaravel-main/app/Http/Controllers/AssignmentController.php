<?php

namespace App\Http\Controllers;

use App\Models\Assignment;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class AssignmentController extends Controller
{
 
    public function index()
    {

        $assignments = Assignment::with(['user', 'pond', 'net'])
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json($assignments);
    }

    public function getByWorker($user_id)
    {
        $assignments = Assignment::with(['pond', 'net'])
            ->where('user_id', $user_id)
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json($assignments);
    }

 
    public function store(Request $request)
    {

        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'pond_id' => 'nullable|exists:ponds,id',
            'net_id'  => 'nullable|exists:nets,id',
    
        ]);

        if ($validator->fails()) {
            return response()->json([
                'errors' => $validator->errors()
            ], 422);
        }

        $assignment = Assignment::create([
            'user_id' => $request->user_id,
            'pond_id' => $request->pond_id,
            'net_id'  => $request->net_id,
        
        ]);

        return response()->json([
            'message' => 'Assignment created successfully',
            'assignment' => $assignment
        ], 201);
    }

    public function show($id)
    {
        $assignment = Assignment::with(['user', 'pond', 'net'])->find($id);

        if (!$assignment) {
            return response()->json([
                'message' => 'Assignment not found'
            ], 404);
        }

        return response()->json($assignment);
    }

  
    public function update(Request $request, $id)
    {
        $assignment = Assignment::find($id);

        if (!$assignment) {
            return response()->json([
                'message' => 'Assignment not found'
            ], 404);
        }

     
        $validator = Validator::make($request->all(), [
            'user_id' => 'sometimes|exists:users,id',
            'pond_id' => 'nullable|exists:ponds,id',
            'net_id'  => 'nullable|exists:nets,id',
     
        ]);

        if ($validator->fails()) {
            return response()->json([
                'errors' => $validator->errors()
            ], 422);
        }

      
        $assignment->update($request->all());

        return response()->json([
            'message' => 'Assignment updated successfully',
            'assignment' => $assignment
        ]);
    }


    public function destroy($id)
    {
        $assignment = Assignment::find($id);

        if (!$assignment) {
            return response()->json([
                'message' => 'Assignment not found'
            ], 404);
        }

        $assignment->delete();

        return response()->json([
            'message' => 'Assignment deleted successfully'
        ]);
    }
}
