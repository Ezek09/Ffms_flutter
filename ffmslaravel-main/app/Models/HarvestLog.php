<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class HarvestLog extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = [
        'user_id',      
        'pond_id',
        'net_id',       
        'type',
        'species',
        'size_inch',
        'fish_qty',
        'price_per_unit',
        'total_amount',
        'buyer_name',
    ];


    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }


    public function net()
    {
        return $this->belongsTo(Net::class);
    }

    // Relation to User
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
