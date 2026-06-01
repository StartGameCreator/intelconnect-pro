<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Post extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'user_id',
        'description',
        'media_type',
        'media_urls',
        'products_used',
        'project_category',
        'client_name',
        'execution_time',
        'project_value',
        'is_portfolio',
        'is_featured',
        'likes_count',
        'comments_count',
        'shares_count',
        'views_count',
    ];

    protected function casts(): array
    {
        return [
            'media_urls' => 'array',
            'products_used' => 'array',
            'is_portfolio' => 'boolean',
            'is_featured' => 'boolean',
            'project_value' => 'decimal:2',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function likes()
    {
        return $this->hasMany(PostLike::class);
    }

    public function comments()
    {
        return $this->hasMany(Comment::class)->whereNull('parent_id');
    }

    public function isLikedBy($user): bool
    {
        if (! $user) {
            return false;
        }
        return $this->likes()->where('user_id', $user->id)->exists();
    }

    public function getFormattedValue(): ?string
    {
        if (! $this->project_value) {
            return null;
        }
        return 'R$ ' . number_format($this->project_value, 2, ',', '.');
    }

    public function incrementViews(): void
    {
        $this->timestamps = false;
        $this->increment('views_count');
        $this->timestamps = true;
    }
}