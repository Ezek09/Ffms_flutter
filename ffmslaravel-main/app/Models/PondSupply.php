<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class PondSupply extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = [
        'pond_id', 'user_id', 'item', 'quantity', 'unit_price', 'status'
    ];

    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

  
    public function getTotalAttribute()
    {
        return $this->quantity * $this->unit_price;
    }


}
