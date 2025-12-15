<?php

namespace App\Http\Controllers;

use App\Models\TransferLog;
use App\Models\Net;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class TransferLogController extends Controller
{
    // List all transfers (admin)
    public function index(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $transfers = TransferLog::with(['user', 'fromNet', 'toNet', 'fromPond'])
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json(['data' => $transfers]);
    }

    // Approve a transfer
   // Approve a transfer
  public function approve(Request $request, $id)
{
    if ($request->user()->role !== 'admin') {
        return response()->json(['message' => 'Unauthorized'], 403);
    }

    // Retrieve the transfer with all necessary relations
    $transfer = TransferLog::with(['fromNet', 'fromPond', 'toNet', 'toNet.pond'])
                           ->find($id);

    if (!$transfer || $transfer->status !== 'pending') {
        return response()->json(['message' => 'Transfer not found or already processed'], 400);
    }

    $fromType = strtolower($transfer->fromPond->type);
    $toType = null;

    if ($transfer->toNet && $transfer->toNet->pond) {
        $toType = strtolower($transfer->toNet->pond->type);
    } else {
        // If no net, assume target pond is grow-out or another type
        $targetPond = DB::table('ponds')->where('id', $transfer->to_pond_id ?? null)->first();
        $toType = $targetPond ? strtolower($targetPond->type) : null;
    }

    // Allow transfers:
    // 1. Breeders pond → To Net
    // 2. Fingerlings → Grow-out (previous validation)
    if ($fromType === 'breeders' && !$transfer->fromNet && $transfer->toNet) {
        // From breeders pond to a specific net (net1 in this case)
        // Ensure the transfer to a net is allowed
        return $this->approveBreedersToNet($transfer); // new method for handling breeders → net
    }

    // Only allow fingerlings → grow-out (existing logic)
    if ($fromType !== 'fingerlings' || $toType !== 'growout') {
        return response()->json([
            'message' => 'Transfers can only be approved from fingerlings ponds to grow-out ponds or breeders to net'
        ], 422);
    }

    DB::beginTransaction();
    try {
        // Handle general transfers (fingerlings → grow-out) here
        return $this->approveFingerlingsToGrowout($transfer);
    } catch (\Exception $e) {
        DB::rollBack();
        return response()->json(['message' => 'Approval failed', 'error' => $e->getMessage()], 500);
    }
}

// Handle transfers from Breeders to Net
private function approveBreedersToNet($transfer)
{
    DB::beginTransaction();

    try {
        // Validate that we have a net for the "To Net" pond
        $maxPerNet = 20000;  // max fish allowed per net
        $requiredSpace = ceil($transfer->quantity * 1.2); // 20% extra space for mortality
        if (($transfer->toNet->quantity + $requiredSpace) > $maxPerNet) {
            $availableSpace = $maxPerNet - $transfer->toNet->quantity;
            return response()->json([
                'message' => "Target net can only accept {$availableSpace} more fish (20% mortality)"
            ], 422);
        }

        // No need to reduce quantity from source pond in this case, because there's no net
        // Instead, check the transfer and add quantity to target net
        $transfer->toNet->quantity += $transfer->quantity;
        $transfer->toNet->save();

        // Approve transfer
        $transfer->status = 'approved';
        $transfer->save();

        DB::commit();
        return response()->json(['message' => 'Breeders to Net transfer approved', 'transfer' => $transfer]);
    } catch (\Exception $e) {
        DB::rollBack();
        return response()->json(['message' => 'Breeders to Net approval failed', 'error' => $e->getMessage()], 500);
    }
}

// Handle fingerlings → grow-out transfer (existing)
private function approveFingerlingsToGrowout($transfer)
{
    // Reduce quantity from source net
    if ($transfer->fromNet) {
        if ($transfer->fromNet->quantity < $transfer->quantity) {
            return response()->json(['message' => 'Insufficient fish in source net'], 400);
        }
        $transfer->fromNet->quantity -= $transfer->quantity;
        $transfer->fromNet->save();
    }

    // Add quantity to target net if exists
    if ($transfer->toNet) {
        $maxPerNet = 20000;
        $requiredSpace = ceil($transfer->quantity * 1.2); // 20% extra space for mortality
        if (($transfer->toNet->quantity + $requiredSpace) > $maxPerNet) {
            $availableSpace = $maxPerNet - $transfer->toNet->quantity;
            return response()->json([
                'message' => "Target net can only accept {$availableSpace} more fish (20% mortality)"
            ], 422);
        }
        $transfer->toNet->quantity += $transfer->quantity;
        $transfer->toNet->save();
    }

    // Approve transfer
    $transfer->status = 'approved';
    $transfer->save();

    DB::commit();
    return response()->json(['message' => 'Transfer approved', 'transfer' => $transfer]);
}

   


    // Reject a transfer
    public function reject(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validator = Validator::make(['id' => $id], [
            'id' => 'required|integer|exists:transfer_logs,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Invalid transfer ID', 'errors' => $validator->errors()], 422);
        }

        $transfer = TransferLog::find($id);

        if ($transfer->status !== 'pending') {
            return response()->json(['message' => 'Transfer already processed'], 400);
        }

        DB::beginTransaction();
        try {
            $transfer->status = 'rejected';
            $transfer->save();
            DB::commit();
            return response()->json(['message' => 'Transfer rejected', 'transfer' => $transfer]);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['message' => 'Reject failed', 'error' => $e->getMessage()], 500);
        }
    }

    // Delete a transfer
    public function destroy(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validator = Validator::make(['id' => $id], [
            'id' => 'required|integer|exists:transfer_logs,id',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Invalid transfer ID', 'errors' => $validator->errors()], 422);
        }

        $transfer = TransferLog::with(['fromNet', 'toNet'])->find($id);

        DB::beginTransaction();
        try {
            if ($transfer->status === 'approved') {
                if ($transfer->fromNet) {
                    $transfer->fromNet->quantity += $transfer->quantity;
                    $transfer->fromNet->save();
                }
                if ($transfer->toNet) {
                    $transfer->toNet->quantity -= $transfer->quantity;
                    if ($transfer->toNet->quantity < 0) $transfer->toNet->quantity = 0;
                    $transfer->toNet->save();
                }
            }

            $transfer->delete();
            DB::commit();

            return response()->json(['message' => 'Transfer deleted successfully']);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['message' => 'Delete failed', 'error' => $e->getMessage()], 500);
        }
    }
}
