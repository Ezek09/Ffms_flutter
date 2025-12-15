<?php

namespace App\Http\Controllers;

use App\Models\Task;
use App\Models\Pond;
use App\Models\PondTask;
use Illuminate\Http\Request;

class TaskController extends Controller
{
    public function index()
    {
        $tasks = Task::all();
        return response()->json(['data' => $tasks]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'type'  => 'required|in:feeding,medication,maintenance,other',
            'remarks' => 'nullable|string',
        ]);

        $task = Task::create($request->only('title', 'type', 'remarks'));

        return response()->json([
            'message' => 'Task created successfully',
            'data' => $task
        ], 201);
    }

    public function show($id)
    {
        $task = Task::find($id);
        if (!$task) return response()->json(['message' => 'Task not found'], 404);

        return response()->json(['data' => $task]);
    }

    public function update(Request $request, $id)
    {
        $task = Task::find($id);
        if (!$task) return response()->json(['message' => 'Task not found'], 404);

        $request->validate([
            'title' => 'required|string|max:255',
            'type'  => 'required|in:feeding,medication,maintenance,other',
            'remarks' => 'nullable|string',
        ]);

        $task->update($request->only('title', 'type', 'remarks'));

        return response()->json([
            'message' => 'Task updated successfully',
            'data' => $task
        ]);
    }

    public function destroy($id)
    {
        $task = Task::find($id);
        if (!$task) return response()->json(['message' => 'Task not found'], 404);

        $task->delete();

        return response()->json(['message' => 'Task deleted successfully']);
    }

    public function assignToPond(Request $request)
    {
        $request->validate([
            'task_id' => 'required|exists:tasks,id',
            'pond_ids' => 'required|array',
            'pond_ids.*' => 'exists:ponds,id',
        ]);

        foreach ($request->pond_ids as $pond_id) {
            PondTask::create([
                'task_id' => $request->task_id,
                'pond_id' => $pond_id,
            ]);
        }

        return response()->json(['message' => 'Task assigned to pond(s) successfully']);
    }

    public function tasksForPondWorker(Request $request)
{
    $pond_id = $request->query('pond_id');
    $user_id = $request->user()->id ?? $request->query('user_id');

    if (!$pond_id) {
        return response()->json(['message' => 'pond_id is required'], 400);
    }

    try {
        $pondTasks = PondTask::where('pond_id', $pond_id)
            ->whereHas('pond.workers', function($q) use ($user_id) {
                $q->where('users.id', $user_id);
            })
            ->with('task')
            ->get();

        // Transform to flat structure
        $tasks = $pondTasks->map(function($pondTask) {
            return [
                'id' => $pondTask->id,  // pond_task ID
                'task_id' => $pondTask->task_id,
                'pond_id' => $pondTask->pond_id,  // ⭐ Make sure this exists!
                'title' => $pondTask->task->title ?? '',
                'type' => $pondTask->task->type ?? 'other',
                'remarks' => $pondTask->task->remarks ?? '',
                'status' => $pondTask->status ?? 'pending',
                'created_at' => $pondTask->created_at,
                'updated_at' => $pondTask->updated_at,
            ];
        });

        return response()->json(['data' => $tasks]);
    } catch (\Exception $e) {
        return response()->json([
            'message' => 'Server error',
            'error' => $e->getMessage(),
            'line' => $e->getLine(),
            'file' => $e->getFile(),
        ], 500);
    }
}

    public function updateStatus(Request $request, $id)
    {
        $request->validate(['status' => 'required|in:pending,completed']);

        $pondTask = PondTask::find($id);
        if (!$pondTask) return response()->json(['message' => 'Pond task not found'], 404);

        $pondTask->status = $request->status;
        $pondTask->save();

        return response()->json(['message' => 'Pond task status updated', 'data' => $pondTask]);
    }
}
