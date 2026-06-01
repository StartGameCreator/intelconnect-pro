<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ProductSpecialty extends Model
{
    use HasFactory;

    protected $fillable = [
        'technician_id',
        'product_name',
        'product_category',
        'installations_count',
        'expertise_level',
    ];

    public function technician()
    {
        return $this->belongsTo(User::class, 'technician_id');
    }

    public function getExpertiseLabel(): string
    {
        return match ($this->expertise_level) {
            'beginner' => 'Iniciante',
            'intermediate' => 'Intermediário',
            'advanced' => 'Avançado',
            'expert' => 'Expert',
            default => 'Iniciante',
        };
    }

    public function getExpertiseColor(): string
    {
        return match ($this->expertise_level) {
            'beginner' => 'gray',
            'intermediate' => 'blue',
            'advanced' => 'purple',
            'expert' => 'gold',
            default => 'gray',
        };
    }
}