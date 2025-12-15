<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Report extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = [
        'pond_id',
        'worker_id',
        'reason',
        'image',
        'status',
    ];


    public function pond()
    {
        return $this->belongsTo(Pond::class, 'pond_id');
    }


    public function worker()
    {
        return $this->belongsTo(User::class, 'worker_id');
    }
}
