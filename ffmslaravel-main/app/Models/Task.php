<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
class Task extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = ['title', 'remarks', 'type'];


    public function ponds()
    {
        return $this->belongsToMany(Pond::class, 'pond_tasks', 'task_id', 'pond_id')
                    ->withPivot('status', 'date')
                    ->withTimestamps();
    }

    public function pondTasks()
    {
        return $this->hasMany(PondTask::class);
    }
}
