<?php

namespace App\Http\Controllers;

use App\Models\Certificate;
use App\Models\Post;
use App\Models\Review;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class AdminController extends Controller
{
    public function dashboard(): View
    {
        $stats = [
            'total_technicians' => User::where('role', 'technician')->count(),
            'total_clients' => User::where('role', 'client')->count(),
            'pending_certificates' => Certificate::where('status', 'pending')->count(),
            'total_posts' => Post::count(),
            'total_reviews' => Review::count(),
            'verified_technicians' => User::where('role', 'technician')
                ->whereHas('technicianProfile', function ($q) {
                    $q->where('is_verified', true);
                })->count(),
        ];

        $recentCertificates = Certificate::with('user')
            ->where('status', 'pending')
            ->latest()
            ->limit(10)
            ->get();

        $topTechnicians = User::where('role', 'technician')
            ->whereHas('technicianProfile')
            ->with('technicianProfile')
            ->orderByDesc(
                \App\Models\TechnicianProfile::select('ranking_score')
                    ->whereColumn('user_id', 'users.id')
            )
            ->limit(10)
            ->get();

        $recentPosts = Post::with('user')
            ->latest()
            ->limit(10)
            ->get();

        return view('admin.dashboard', compact(
            'stats',
            'recentCertificates',
            'topTechnicians',
            'recentPosts'
        ));
    }

    public function certificates(): View
    {
        $certificates = Certificate::with('user')
            ->when(request('status'), function ($query, $status) {
                return $query->where('status', $status);
            })
            ->latest()
            ->paginate(20);

        return view('admin.certificates', compact('certificates'));
    }

    public function approveCertificate(Certificate $certificate): RedirectResponse
    {
        $certificate->update([
            'status' => 'approved',
            'reviewed_by' => Auth::id(),
            'reviewed_at' => now(),
        ]);

        if ($certificate->user->technicianProfile) {
            $certificate->user->technicianProfile->calculateRankingScore();
        }

        return back()->with('success', 'Certificado aprovado!');
    }

    public function rejectCertificate(Request $request, Certificate $certificate): RedirectResponse
    {
        $request->validate([
            'reason' => 'required|string|max:500',
        ]);

        $certificate->update([
            'status' => 'rejected',
            'rejection_reason' => $request->reason,
            'reviewed_by' => Auth::id(),
            'reviewed_at' => now(),
        ]);

        return back()->with('success', 'Certificado rejeitado.');
    }

    public function technicians(): View
    {
        $technicians = User::where('role', 'technician')
            ->with('technicianProfile')
            ->when(request('verified'), function ($query) {
                return $query->whereHas('technicianProfile', function ($q) {
                    $q->where('is_verified', request('verified') === 'yes');
                });
            })
            ->when(request('city'), function ($query, $city) {
                return $query->where('city', 'like', '%' . $city . '%');
            })
            ->when(request('state'), function ($query, $state) {
                return $query->where('state', $state);
            })
            ->when(request('specialty'), function ($query, $specialty) {
                return $query->whereHas('technicianProfile', function ($q) use ($specialty) {
                    $q->whereJsonContains('specialties', $specialty);
                });
            })
            ->orderByDesc(
                \App\Models\TechnicianProfile::select('ranking_score')
                    ->whereColumn('user_id', 'users.id')
            )
            ->paginate(20);

        return view('admin.technicians', compact('technicians'));
    }

    public function toggleVerification(User $user): RedirectResponse
    {
        if ($user->technicianProfile) {
            $user->technicianProfile->update([
                'is_verified' => ! $user->technicianProfile->is_verified,
            ]);
            $user->technicianProfile->calculateRankingScore();
        }

        return back()->with('success', 'Status de verificação alterado!');
    }

    public function togglePremium(User $user): RedirectResponse
    {
        if ($user->technicianProfile) {
            $user->technicianProfile->update([
                'is_premium' => ! $user->technicianProfile->is_premium,
            ]);
            $user->technicianProfile->calculateRankingScore();
        }

        return back()->with('success', 'Status premium alterado!');
    }

    public function toggleFeatured(Post $post): RedirectResponse
    {
        $post->update([
            'is_featured' => ! $post->is_featured,
        ]);

        return back()->with('success', 'Status de destaque alterado!');
    }

    public function reports(): View
    {
        $techniciansByState = User::where('role', 'technician')
            ->whereNotNull('state')
            ->selectRaw('state, COUNT(*) as count')
            ->groupBy('state')
            ->orderByDesc('count')
            ->get();

        $certificatesByStatus = Certificate::selectRaw('status, COUNT(*) as count')
            ->groupBy('status')
            ->get();

        return view('admin.reports', compact('techniciansByState', 'certificatesByStatus'));
    }
}