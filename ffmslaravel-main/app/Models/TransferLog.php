<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class TransferLog extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = [
        'user_id',
    
        'from_pond_id', 
        'to_net_id',
    'to_pond_id',
        'from_net_id',
        'quantity',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function fromNet()
    {
        return $this->belongsTo(Net::class, 'from_net_id');
    }

    public function toNet()
    {
        return $this->belongsTo(Net::class, 'to_net_id');
    }
    public function fromPond()
    {
        return $this->belongsTo(Pond::class, 'from_pond_id');
    }
    public function toPond()
    {
        return $this->belongsTo(Pond::class, 'to_pond_id');
    }
}
