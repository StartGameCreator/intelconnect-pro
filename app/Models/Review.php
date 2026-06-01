<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Review extends Model
{
    use HasFactory;

    protected $fillable = [
        'technician_id',
        'client_id',
        'quality_rating',
        'service_rating',
        'deadline_rating',
        'organization_rating',
        'knowledge_rating',
        'comment',
        'is_verified_purchase',
    ];

    protected function casts(): array
    {
        return [
            'is_verified_purchase' => 'boolean',
        ];
    }

    public function technician()
    {
        return $this->belongsTo(User::class, 'technician_id');
    }

    public function client()
    {
        return $this->belongsTo(User::class, 'client_id');
    }

    public function getAverageRating(): float
    {
        return ($this->quality_rating
            + $this->service_rating
            + $this->deadline_rating
            + $this->organization_rating
            + $this->knowledge_rating) / 5;
    }

    public function getStarRating(): int
    {
        return (int) round($this->getAverageRating());
    }
}