<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;

class ProfileController extends Controller
{
    public function show(User $user)
    {
        $user->load(['technicianProfile', 'certificates' => fn($q) => $q->where('status', 'approved'), 'posts' => fn($q) => $q->where('is_portfolio', true)->latest()->limit(6), 'badges', 'productSpecialties', 'receivedReviews']);
        return view('profile.show', [
            'user' => $user,
            'averageRating' => $user->getAverageRating(),
            'totalReviews' => $user->receivedReviews()->count(),
            'rankingLevel' => $user->getRankingLevel(),
        ]);
    }

    public function update(Request $request)
    {
        $user = Auth::user();
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'phone' => 'nullable|string|max:20',
            'city' => 'nullable|string|max:100',
            'state' => 'nullable|string|size:2',
            'bio' => 'nullable|string|max:500',
            'website' => 'nullable|url|max:255',
            'whatsapp' => 'nullable|string|max:20',
            'instagram' => 'nullable|string|max:100',
            'facebook' => 'nullable|string|max:100',
            'avatar' => 'nullable|image|max:2048',
            'cover_photo' => 'nullable|image|max:5120',
        ]);

        if ($request->hasFile('avatar')) {
            if ($user->avatar) Storage::delete($user->avatar);
            $validated['avatar'] = $request->file('avatar')->store('avatars', 'public');
        }
        if ($request->hasFile('cover_photo')) {
            if ($user->cover_photo) Storage::delete($user->cover_photo);
            $validated['cover_photo'] = $request->file('cover_photo')->store('covers', 'public');
        }
        $user->update($validated);

        if ($user->isTechnician()) {
            $profileData = $request->validate([
                'company_name' => 'nullable|string|max:255',
                'experience_years' => 'nullable|integer|min:0',
                'specialties' => 'nullable|array',
                'service_radius' => 'nullable|integer|min:1',
            ]);
            $user->technicianProfile()->updateOrCreate(['user_id' => $user->id], $profileData);
        }

        return back()->with('success', 'Perfil atualizado!');
    }
}