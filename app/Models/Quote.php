<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Quote extends Model
{
    use HasFactory;

    protected $fillable = [
        'client_id',
        'technician_id',
        'title',
        'description',
        'service_category',
        'photos',
        'address',
        'city',
        'state',
        'latitude',
        'longitude',
        'status',
        'proposed_value',
        'expected_start_date',
        'expected_end_date',
    ];

    protected function casts(): array
    {
        return [
            'photos' => 'array',
            'proposed_value' => 'decimal:2',
            'expected_start_date' => 'date',
            'expected_end_date' => 'date',
        ];
    }

    public function client()
    {
        return $this->belongsTo(User::class, 'client_id');
    }

    public function technician()
    {
        return $this->belongsTo(User::class, 'technician_id');
    }

    public function isOpen(): bool
    {
        return $this->status === 'open';
    }
}