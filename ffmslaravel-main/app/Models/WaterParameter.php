<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class WaterParameter extends Model
{
    use HasFactory;

    protected $fillable = [
        'pond_id',
        'week',
        'month',
        'temperature',
        'ph',
        'do',
        'nitrate',
    ];

    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }
}