<?php

namespace App\Http\Controllers;

use App\Models\TransferLog;
use App\Models\Net;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class WorkerTransferController extends Controller
{
    // List worker's pending transfers
    public function index(Request $request)
    {
        $workerId = $request->user()->id;

        $transfers = TransferLog::with(['fromPond', 'fromNet', 'toNet', 'toPond'])
            ->where('user_id', $workerId)
            ->where('status', 'pending')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json(['data' => $transfers]);
    }

    // Create transfer (breeders → nets OR fingerlings → grow-out)
    public function store(Request $request)
    {
        $workerId = $request->user()->id;
    
        // Get the source pond and check its validity
        $fromPond = DB::table('ponds')->where('id', $request->from_pond_id)->first();
        if (!$fromPond) {
            return response()->json(['message' => 'Invalid source pond'], 422);
        }
    
        // Get the source net if available
        $sourceNet = $request->from_net_id ? Net::find($request->from_net_id) : null;
    
        // Determine the transfer type based on the pond type
        $fromType = strtolower($fromPond->type);
        $transferType = null;
        if ($fromType === 'breeders') {
            $transferType = 'breeder_to_net';
        } elseif ($fromType === 'fingerlings') {
            $transferType = 'fingerlings_to_growout';
        } else {
            return response()->json(['message' => 'Invalid source pond type for transfer'], 422);
        }
    
        // Validation rules
        $rules = [
            'from_pond_id' => 'required|exists:ponds,id',
            'quantity'     => 'required|integer|min:1',
        ];
    
        if ($transferType === 'breeder_to_net') {
            $rules['from_net_id'] = 'nullable|exists:nets,id';
            $rules['to_net_id'] = 'required|exists:nets,id';
        } else { // fingerlings_to_growout
            $rules['to_pond_id'] = 'required|exists:ponds,id';
            $rules['from_net_id'] = 'nullable|exists:nets,id';
            $rules['to_net_id'] = 'nullable|exists:nets,id|different:from_net_id';
        }
    
        // Validate the request
        $validator = Validator::make($request->all(), $rules, [
            'to_net_id.different' => 'Destination net must be different from source net',
        ]);
    
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
    
        // Check source net quantity if exists
        if ($sourceNet && $request->quantity > $sourceNet->quantity) {
            return response()->json(['message' => 'Insufficient fish in source net'], 400);
        }
    
        // Create a new transfer log entry
        $transfer = TransferLog::create([
            'user_id'      => $workerId,
            'from_pond_id' => $request->from_pond_id,
            'from_net_id'  => $request->from_net_id ?? null,
            'to_net_id'    => $request->to_net_id ?? null,
            'to_pond_id'   => $request->to_pond_id ?? null,
            'quantity'     => $request->quantity,
            'status'       => 'pending',
        ]);
    
        return response()->json([
            'message' => 'Transfer request created successfully',
            'transfer' => $transfer,
        ], 201);
    }
    

    // Update a pending transfer
    public function update(Request $request, $id)
    {
        $workerId = $request->user()->id;

        $transfer = TransferLog::where('user_id', $workerId)
            ->where('status', 'pending')
            ->find($id);

        if (!$transfer) {
            return response()->json(['message' => 'Pending transfer not found'], 404);
        }

        $fromPond = DB::table('ponds')->where('id', $transfer->from_pond_id)->first();
        $fromType = strtolower($fromPond->type);
        $transferType = $fromType === 'breeders' ? 'breeder_to_net' : 'fingerlings_to_growout';

        // Validation rules
        $rules = [
            'quantity' => 'required|integer|min:1',
        ];

        if ($transferType === 'breeder_to_net') {
            $rules['to_net_id'] = 'required|exists:nets,id|different:from_net_id';
        } else {
            $rules['to_pond_id'] = 'required|exists:ponds,id';
            $rules['to_net_id'] = 'nullable|exists:nets,id|different:from_net_id';
        }

        $validator = Validator::make($request->all(), $rules, [
            'to_net_id.different' => 'Destination net must be different from source net',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors'=>$validator->errors()], 422);
        }

        // Check source net quantity if exists
        $sourceNet = Net::find($transfer->from_net_id);
        if ($sourceNet && $request->quantity > $sourceNet->quantity) {
            return response()->json(['message'=>'Insufficient fish in source net'], 400);
        }

        // Update transfer
        $transfer->update([
            'quantity'   => $request->quantity,
            'to_net_id'  => $request->to_net_id ?? $transfer->to_net_id,
            'to_pond_id' => $request->to_pond_id ?? $transfer->to_pond_id,
        ]);

        return response()->json([
            'message' => 'Pending transfer updated successfully',
            'transfer' => $transfer
        ]);
    }

    // Cancel pending transfer
    public function destroy(Request $request, $id)
    {
        $workerId = $request->user()->id;

        $transfer = TransferLog::where('user_id', $workerId)
            ->where('status', 'pending')
            ->find($id);

        if (!$transfer) {
            return response()->json(['message' => 'Pending transfer not found'], 404);
        }

        $transfer->delete();

        return response()->json(['message' => 'Pending transfer deleted successfully']);
    }
}
