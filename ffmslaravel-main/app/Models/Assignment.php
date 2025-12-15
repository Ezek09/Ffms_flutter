<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Assignment extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = [
        'user_id',
        'pond_id',
        'net_id',
     
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }

    public function net()
    {
        return $this->belongsTo(Net::class);
    }
}
