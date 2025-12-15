<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class PondTask extends Model
{
    use HasFactory, SoftDeletes;

    // match your table name
    protected $table = 'task_pond';

    // allow mass assignment
    protected $fillable = ['task_id', 'pond_id'];


    public function pond()
    {
        return $this->belongsTo(Pond::class);
    }

    public function task()
    {
        return $this->belongsTo(Task::class);
    }
}
