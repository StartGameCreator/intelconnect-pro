<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'email',
        'password',
        'provider',
        'provider_id',
        'avatar',
        'role',
        'phone',
        'city',
        'state',
        'bio',
        'website',
        'whatsapp',
        'instagram',
        'facebook',
        'cover_photo',
        'latitude',
        'longitude',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function technicianProfile()
    {
        return $this->hasOne(TechnicianProfile::class);
    }

    public function certificates()
    {
        return $this->hasMany(Certificate::class);
    }

    public function posts()
    {
        return $this->hasMany(Post::class);
    }

    public function receivedReviews()
    {
        return $this->hasMany(Review::class, 'technician_id');
    }

    public function givenReviews()
    {
        return $this->hasMany(Review::class, 'client_id');
    }

    public function productSpecialties()
    {
        return $this->hasMany(ProductSpecialty::class, 'technician_id');
    }

    public function badges()
    {
        return $this->belongsToMany(Badge::class)
            ->withTimestamps()
            ->withPivot('awarded_at');
    }

    public function likes()
    {
        return $this->hasMany(PostLike::class);
    }

    public function comments()
    {
        return $this->hasMany(Comment::class);
    }

    public function isTechnician(): bool
    {
        return $this->role === 'technician';
    }

    public function isClient(): bool
    {
        return $this->role === 'client';
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    public function getAverageRating()
    {
        $reviews = $this->receivedReviews();

        if ($reviews->count() === 0) {
            return 0;
        }

        return $reviews->avg(function ($review) {
            return ($review->quality_rating + $review->service_rating + $review->deadline_rating + $review->organization_rating + $review->knowledge_rating) / 5;
        });
    }

    public function getFullAddress(): string
    {
        $parts = array_filter([$this->city, $this->state]);
        return implode(', ', $parts);
    }

    public function hasBadge(string $badgeName): bool
    {
        return $this->badges()->where('name', $badgeName)->exists();
    }

    public function getRankingLevel(): string
    {
        $score = $this->technicianProfile ? $this->technicianProfile->ranking_score : 0;

        if ($score >= 90) return 'Elite';
        if ($score >= 75) return 'Master Intelbras';
        if ($score >= 60) return 'Premium';
        if ($score >= 40) return 'Verificado';
        return 'Iniciante';
    }
}