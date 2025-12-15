<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Pond extends Model
{
    use HasFactory,SoftDeletes;

    protected $fillable = [
        'name',
        'type',
        'category',
        'location',
        'status',
        'sqm',
    ];


    public function nets()
    {
        return $this->hasMany(Net::class);
    }


    public function stockingLogs()
    {
        return $this->hasMany(StockingLog::class);
    }

   
    public function workers()
    {
        return $this->belongsToMany(User::class, 'assignments')
                    ->withPivot('pond_id', 'user_id')
                    ->select('users.id', 'users.fullname'); 
    }

  
    public function pondTasks()
    {
        return $this->hasMany(PondTask::class)
                    ->with('task:id,title,type'); 
    }

    public function tasks()
    {
        return $this->belongsToMany(Task::class, 'pond_tasks', 'pond_id', 'task_id')
                    ->withPivot('status', 'date')
                    ->withTimestamps()
                    ->select('tasks.id', 'tasks.title', 'tasks.type'); 
    }
    public function waterParameters() {
        return $this->hasMany(WaterParameter::class);
    }
    
}
