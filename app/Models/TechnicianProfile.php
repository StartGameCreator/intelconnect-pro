<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TechnicianProfile extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'company_name',
        'cnpj',
        'experience_years',
        'specialties',
        'ranking_score',
        'is_verified',
        'is_premium',
        'service_radius',
        'total_installations',
        'total_projects',
        'average_rating',
        'service_areas',
        'business_hours',
        'accepts_emergency',
    ];

    protected function casts(): array
    {
        return [
            'specialties' => 'array',
            'service_areas' => 'array',
            'business_hours' => 'array',
            'is_verified' => 'boolean',
            'is_premium' => 'boolean',
            'accepts_emergency' => 'boolean',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function calculateRankingScore(): int
    {
        $user = $this->user;

        if (! $user) {
            return 0;
        }

        $score = 0;

        $approvedCerts = $user->certificates()->where('status', 'approved')->count();
        $score += min($approvedCerts * 4, 20);

        $avgRating = $user->getAverageRating();
        $score += min($avgRating * 5, 25);

        $score += min($this->total_installations * 0.2, 20);

        $totalEngagement = $user->posts()->sum('likes_count')
            + $user->posts()->sum('comments_count')
            + $user->posts()->sum('shares_count');
        $score += min($totalEngagement * 0.1, 10);

        $score += min($this->experience_years * 2, 10);

        if ($this->is_verified) {
            $score += 15;
        }

        if ($this->is_premium) {
            $score += 5;
        }

        $this->ranking_score = min((int) $score, 100);
        $this->save();

        return $this->ranking_score;
    }

    public function getSpecialtiesList(): array
    {
        $map = [
            'home_automation' => 'Automação Residencial',
            'solar_energy' => 'Energia Solar',
            'cctv' => 'CFTV',
            'access_control' => 'Controle de Acesso',
            'networks' => 'Redes',
            'intercom' => 'Interfonia',
            'alarms' => 'Alarmes',
            'smart_home' => 'Smart Home',
            'remote_concierge' => 'Portaria Remota',
            'structured_cabling' => 'Cabeamento Estruturado',
        ];

        if (! $this->specialties || ! is_array($this->specialties)) {
            return [];
        }

        return array_intersect_key($map, array_flip($this->specialties));
    }
}