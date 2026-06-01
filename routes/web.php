<?php

use App\Http\Controllers\AdminController;
use App\Http\Controllers\CertificateController;
use App\Http\Controllers\CommentController;
use App\Http\Controllers\FeedController;
use App\Http\Controllers\LikeController;
use App\Http\Controllers\PostController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\ReviewController;
use App\Http\Controllers\SearchController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
})->name('home');

Route::get('/search/technicians', [SearchController::class, 'technicians'])->name('search.technicians');

Route::middleware(['auth', 'verified'])->group(function () {
    Route::get('/dashboard', function () {
        return redirect()->route('feed');
    })->name('dashboard');

    Route::get('/feed', [FeedController::class, 'index'])->name('feed');
    Route::get('/feed/search', [FeedController::class, 'search'])->name('feed.search');

    Route::get('/profile/{user}', [ProfileController::class, 'show'])->name('profile.show');
    Route::put('/profile/update', [ProfileController::class, 'update'])->name('profile.update');

    Route::get('/certificates', [CertificateController::class, 'index'])->name('certificates.index');
    Route::post('/certificates', [CertificateController::class, 'store'])->name('certificates.store');
    Route::get('/certificates/{certificate}/download', [CertificateController::class, 'download'])->name('certificates.download');
    Route::delete('/certificates/{certificate}', [CertificateController::class, 'destroy'])->name('certificates.destroy');

    Route::get('/posts/create', [PostController::class, 'create'])->name('posts.create');
    Route::post('/posts', [PostController::class, 'store'])->name('posts.store');
    Route::get('/posts/{post}', [PostController::class, 'show'])->name('posts.show');
    Route::delete('/posts/{post}', [PostController::class, 'destroy'])->name('posts.destroy');

    Route::post('/posts/{post}/like', [LikeController::class, 'toggle'])->name('posts.like');
    Route::post('/posts/{post}/comments', [CommentController::class, 'store'])->name('comments.store');
    Route::post('/technicians/{user}/reviews', [ReviewController::class, 'store'])->name('reviews.store');
});

Route::middleware(['auth', 'verified', 'admin'])->prefix('admin')->name('admin.')->group(function () {
    Route::get('/dashboard', [AdminController::class, 'dashboard'])->name('dashboard');
    Route::get('/certificates', [AdminController::class, 'certificates'])->name('certificates');
    Route::patch('/certificates/{certificate}/approve', [AdminController::class, 'approveCertificate'])->name('certificates.approve');
    Route::patch('/certificates/{certificate}/reject', [AdminController::class, 'rejectCertificate'])->name('certificates.reject');
    Route::get('/technicians', [AdminController::class, 'technicians'])->name('technicians');
    Route::patch('/technicians/{user}/toggle-verification', [AdminController::class, 'toggleVerification'])->name('technicians.verify');
    Route::patch('/technicians/{user}/toggle-premium', [AdminController::class, 'togglePremium'])->name('technicians.premium');
    Route::patch('/posts/{post}/toggle-featured', [AdminController::class, 'toggleFeatured'])->name('posts.featured');
    Route::get('/reports', [AdminController::class, 'reports'])->name('reports');
});

require __DIR__.'/auth.php';