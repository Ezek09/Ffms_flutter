<?php

namespace App\Http\Controllers;

use App\Models\Net;
use App\Models\Pond;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class NetController extends Controller
{

    public function index(Request $request)
    {
        $pond_id = $request->query('pond_id');
        $pond_type = $request->query('pond_type'); 
    
        $query = Net::query();
    
        if ($pond_id) {
            $query->where('pond_id', $pond_id);
        }
    
        if ($pond_type) {
            $query->whereHas('pond', fn($q) => $q->where('type', $pond_type));
        }
    
        $nets = $query->orderBy('identifier')->get();
    

        $nets->transform(function($net){
            $net->pond_name = $net->pond->name ?? 'N/A';
            return $net;
        });
    
        return response()->json(['data' => $nets]);
    }
    
    


    private function maxNetCapacity()
    {
        return 20000;
    }



    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'pond_id'    => 'required|exists:ponds,id',
            'identifier' => 'required|string|max:100',
            'quantity'   => 'nullable|integer|min:0',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $pond = Pond::find($request->pond_id);

        if (!$pond) {
            return response()->json(['errors' => ['pond_id' => ['Pond not found']]], 422);
        }

        if (strtolower($pond->type) !== 'fingerlings') {
            return response()->json([
                'errors' => ['pond_id' => ['Only fingerlings ponds can have nets']]
            ], 422);
        }

        $maxQty = $this->maxNetCapacity();
        $quantity = $request->quantity ?? 0;

        if ($quantity > $maxQty) {
            return response()->json([
                'errors' => ['quantity' => ["Maximum allowed per net is {$maxQty} fingerlings"]]
            ], 422);
        }

        DB::beginTransaction();
        try {
            $net = Net::create([
                'pond_id'    => $pond->id,
                'identifier' => $request->identifier,
                'quantity'   => $quantity,
            ]);

            DB::commit();

            return response()->json([
                'message' => 'Net created successfully',
                'net'     => $net
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'errors' => ['general' => ['Failed to create net: ' . $e->getMessage()]]
            ], 500);
        }
    }


 
    public function update(Request $request, $id)
    {
        $net = Net::findOrFail($id);
        $pond = Pond::find($net->pond_id);

        $validator = Validator::make($request->all(), [
            'identifier' => 'required|string|max:100',
            'quantity'   => 'nullable|integer|min:0',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        if (strtolower($pond->type) !== 'fingerlings') {
            return response()->json([
                'errors' => ['pond_id' => ['Only fingerlings ponds can have nets']]
            ], 422);
        }

        $maxQty = $this->maxNetCapacity();
        $quantity = $request->quantity ?? $net->quantity;

        if ($quantity > $maxQty) {
            return response()->json([
                'errors' => ['quantity' => ["Maximum allowed per net is {$maxQty} fingerlings"]]
            ], 422);
        }

        DB::beginTransaction();
        try {
            $net->update([
                'identifier' => $request->identifier,
                'quantity'   => $quantity,
            ]);

            DB::commit();

            return response()->json([
                'message' => 'Net updated successfully',
                'net'     => $net
            ]);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'errors' => ['general' => ['Failed to update net: ' . $e->getMessage()]]
            ], 500);
        }
    }


    public function destroy($id)
    {
        $net = Net::findOrFail($id);
        $pond = Pond::find($net->pond_id);

        if (!$pond || strtolower($pond->type) !== 'fingerlings') {
            return response()->json([
                'errors' => ['net' => ['Only fingerlings ponds can have nets']]
            ], 422);
        }

        DB::beginTransaction();
        try {
            $net->delete();
            DB::commit();

            return response()->json(['message' => 'Net deleted successfully']);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'errors' => ['general' => ['Failed to delete net: ' . $e->getMessage()]]
            ], 500);
        }
    }
}
