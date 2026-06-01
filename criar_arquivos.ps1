# IntelConnect Pro - Script de criação automática de todos os arquivos
# Execute dentro de C:\xampp\htdocs\intelconnect-pro

$ErrorActionPreference = "Stop"

Write-Host "Criando diretórios..." -ForegroundColor Yellow
$dirs = @(
    "app\Http\Middleware",
    "database\migrations",
    "resources\views\layouts",
    "resources\views\profile",
    "resources\views\certificates",
    "resources\views\posts",
    "resources\views\feed",
    "resources\views\admin",
    "resources\views\search",
    "resources\views\components",
    "public\uploads"
)
foreach ($d in $dirs) { 
    if (-not (Test-Path $d)) {
        New-Item -ItemType Directory -Path $d -Force | Out-Null
    }
}

# =============================================
# 1. MIGRAÇÕES
# =============================================
Write-Host "Criando migrações..." -ForegroundColor Green

# 1.1 users
Set-Content -Path "database\migrations\2024_01_01_000001_add_social_fields_to_users_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::table('users', function (Blueprint $table) {
            if (!Schema::hasColumn('users', 'provider')) $table->string('provider')->nullable()->after('password');
            if (!Schema::hasColumn('users', 'provider_id')) $table->string('provider_id')->nullable()->after('provider');
            if (!Schema::hasColumn('users', 'avatar')) $table->string('avatar')->nullable()->after('provider_id');
            if (!Schema::hasColumn('users', 'role')) $table->enum('role', ['admin','technician','client'])->default('technician')->after('avatar');
            if (!Schema::hasColumn('users', 'phone')) $table->string('phone',20)->nullable()->after('role');
            if (!Schema::hasColumn('users', 'city')) $table->string('city')->nullable()->after('phone');
            if (!Schema::hasColumn('users', 'state')) $table->string('state',2)->nullable()->after('city');
            if (!Schema::hasColumn('users', 'bio')) $table->text('bio')->nullable()->after('state');
            if (!Schema::hasColumn('users', 'website')) $table->string('website')->nullable()->after('bio');
            if (!Schema::hasColumn('users', 'whatsapp')) $table->string('whatsapp',20)->nullable()->after('website');
            if (!Schema::hasColumn('users', 'instagram')) $table->string('instagram')->nullable()->after('whatsapp');
            if (!Schema::hasColumn('users', 'facebook')) $table->string('facebook')->nullable()->after('instagram');
            if (!Schema::hasColumn('users', 'cover_photo')) $table->string('cover_photo')->nullable()->after('facebook');
            if (!Schema::hasColumn('users', 'latitude')) $table->decimal('latitude',10,7)->nullable()->after('cover_photo');
            if (!Schema::hasColumn('users', 'longitude')) $table->decimal('longitude',10,7)->nullable()->after('latitude');
        });
    }
    public function down() {
        Schema::table('users', function (Blueprint $table) {
            foreach (['provider','provider_id','avatar','role','phone','city','state','bio','website','whatsapp','instagram','facebook','cover_photo','latitude','longitude'] as $col) {
                if (Schema::hasColumn('users', $col)) $table->dropColumn($col);
            }
        });
    }
};
'@

# 1.2 technician_profiles
Set-Content -Path "database\migrations\2024_01_01_000002_create_technician_profiles_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('technician_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('company_name')->nullable();
            $table->string('cnpj',18)->nullable();
            $table->integer('experience_years')->default(0);
            $table->json('specialties')->nullable();
            $table->integer('ranking_score')->default(0);
            $table->boolean('is_verified')->default(false);
            $table->boolean('is_premium')->default(false);
            $table->integer('service_radius')->default(50);
            $table->integer('total_installations')->default(0);
            $table->integer('total_projects')->default(0);
            $table->decimal('average_rating',3,2)->default(0.00);
            $table->json('service_areas')->nullable();
            $table->json('business_hours')->nullable();
            $table->boolean('accepts_emergency')->default(false);
            $table->timestamps();
        });
    }
    public function down() { Schema::dropIfExists('technician_profiles'); }
};
'@

# 1.3 certificates
Set-Content -Path "database\migrations\2024_01_01_000003_create_certificates_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('certificates', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('title');
            $table->string('issuer')->default('Intelbras');
            $table->string('certificate_number')->nullable();
            $table->string('file_path');
            $table->enum('status',['pending','approved','rejected'])->default('pending');
            $table->date('issue_date')->nullable();
            $table->date('expiration_date')->nullable();
            $table->text('ocr_data')->nullable();
            $table->text('rejection_reason')->nullable();
            $table->foreignId('reviewed_by')->nullable()->constrained('users');
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();
        });
    }
    public function down() { Schema::dropIfExists('certificates'); }
};
'@

# 1.4 posts
Set-Content -Path "database\migrations\2024_01_01_000004_create_posts_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('posts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->text('description');
            $table->enum('media_type',['image','video','carousel','none'])->default('none');
            $table->json('media_urls')->nullable();
            $table->json('products_used')->nullable();
            $table->string('project_category')->nullable();
            $table->string('client_name')->nullable();
            $table->integer('execution_time')->nullable();
            $table->decimal('project_value',10,2)->nullable();
            $table->boolean('is_portfolio')->default(false);
            $table->boolean('is_featured')->default(false);
            $table->integer('likes_count')->default(0);
            $table->integer('comments_count')->default(0);
            $table->integer('shares_count')->default(0);
            $table->integer('views_count')->default(0);
            $table->timestamps();
            $table->softDeletes();
        });
    }
    public function down() { Schema::dropIfExists('posts'); }
};
'@

# 1.5 post_likes
Set-Content -Path "database\migrations\2024_01_01_000005_create_post_likes_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('post_likes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('post_id')->constrained()->onDelete('cascade');
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->timestamps();
            $table->unique(['post_id','user_id']);
        });
    }
    public function down() { Schema::dropIfExists('post_likes'); }
};
'@

# 1.6 comments
Set-Content -Path "database\migrations\2024_01_01_000006_create_comments_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('comments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('post_id')->constrained()->onDelete('cascade');
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->text('content');
            $table->foreignId('parent_id')->nullable()->constrained('comments')->onDelete('cascade');
            $table->timestamps();
        });
    }
    public function down() { Schema::dropIfExists('comments'); }
};
'@

# 1.7 reviews
Set-Content -Path "database\migrations\2024_01_01_000007_create_reviews_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('technician_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('client_id')->constrained('users')->onDelete('cascade');
            $table->tinyInteger('quality_rating')->unsigned();
            $table->tinyInteger('service_rating')->unsigned();
            $table->tinyInteger('deadline_rating')->unsigned();
            $table->tinyInteger('organization_rating')->unsigned();
            $table->tinyInteger('knowledge_rating')->unsigned();
            $table->text('comment')->nullable();
            $table->boolean('is_verified_purchase')->default(false);
            $table->timestamps();
        });
    }
    public function down() { Schema::dropIfExists('reviews'); }
};
'@

# 1.8 product_specialties
Set-Content -Path "database\migrations\2024_01_01_000008_create_product_specialties_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('product_specialties', function (Blueprint $table) {
            $table->id();
            $table->foreignId('technician_id')->constrained('users')->onDelete('cascade');
            $table->string('product_name');
            $table->string('product_category');
            $table->integer('installations_count')->default(0);
            $table->enum('expertise_level',['beginner','intermediate','advanced','expert'])->default('beginner');
            $table->timestamps();
        });
    }
    public function down() { Schema::dropIfExists('product_specialties'); }
};
'@

# 1.9 badges
Set-Content -Path "database\migrations\2024_01_01_000009_create_badges_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('badges', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('icon');
            $table->string('color');
            $table->text('description');
            $table->json('criteria');
            $table->timestamps();
        });
        Schema::create('badge_user', function (Blueprint $table) {
            $table->id();
            $table->foreignId('badge_id')->constrained()->onDelete('cascade');
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->timestamp('awarded_at');
            $table->timestamps();
        });
    }
    public function down() {
        Schema::dropIfExists('badge_user');
        Schema::dropIfExists('badges');
    }
};
'@

# 1.10 quotes
Set-Content -Path "database\migrations\2024_01_01_000010_create_quotes_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('quotes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('client_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('technician_id')->nullable()->constrained('users')->onDelete('set null');
            $table->string('title');
            $table->text('description');
            $table->string('service_category');
            $table->json('photos')->nullable();
            $table->string('address');
            $table->string('city');
            $table->string('state',2);
            $table->decimal('latitude',10,7)->nullable();
            $table->decimal('longitude',10,7)->nullable();
            $table->enum('status',['open','in_progress','closed','cancelled'])->default('open');
            $table->decimal('proposed_value',10,2)->nullable();
            $table->date('expected_start_date')->nullable();
            $table->date('expected_end_date')->nullable();
            $table->timestamps();
        });
    }
    public function down() { Schema::dropIfExists('quotes'); }
};
'@

# 1.11 messages / conversations
Set-Content -Path "database\migrations\2024_01_01_000011_create_messages_table.php" -Value @'
<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up() {
        Schema::create('conversations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_one_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('user_two_id')->constrained('users')->onDelete('cascade');
            $table->timestamps();
        });
        Schema::create('messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('conversation_id')->constrained()->onDelete('cascade');
            $table->foreignId('sender_id')->constrained('users')->onDelete('cascade');
            $table->text('content');
            $table->string('attachment_path')->nullable();
            $table->timestamp('read_at')->nullable();
            $table->timestamps();
        });
    }
    public function down() {
        Schema::dropIfExists('messages');
        Schema::dropIfExists('conversations');
    }
};
'@

# =============================================
# 2. MODELS
# =============================================
Write-Host "Criando Models..." -ForegroundColor Green

# 2.1 User
Set-Content -Path "app\Models\User.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Illuminate\Database\Eloquent\Factories\HasFactory;
class User extends Authenticatable {
    use HasApiTokens, HasFactory, Notifiable;
    protected $fillable = ['name','email','password','provider','provider_id','avatar','role','phone','city','state','bio','website','whatsapp','instagram','facebook','cover_photo','latitude','longitude'];
    protected $hidden = ['password','remember_token'];
    protected $casts = ['email_verified_at'=>'datetime','password'=>'hashed'];
    public function technicianProfile() { return $this->hasOne(TechnicianProfile::class); }
    public function certificates() { return $this->hasMany(Certificate::class); }
    public function posts() { return $this->hasMany(Post::class); }
    public function receivedReviews() { return $this->hasMany(Review::class, 'technician_id'); }
    public function givenReviews() { return $this->hasMany(Review::class, 'client_id'); }
    public function productSpecialties() { return $this->hasMany(ProductSpecialty::class, 'technician_id'); }
    public function badges() { return $this->belongsToMany(Badge::class)->withTimestamps()->withPivot('awarded_at'); }
    public function likes() { return $this->hasMany(PostLike::class); }
    public function comments() { return $this->hasMany(Comment::class); }
    public function isTechnician() { return $this->role === 'technician'; }
    public function isClient() { return $this->role === 'client'; }
    public function isAdmin() { return $this->role === 'admin'; }
    public function getAverageRating() {
        $reviews = $this->receivedReviews();
        if ($reviews->count()===0) return 0;
        return $reviews->avg(\DB::raw('(quality_rating+service_rating+deadline_rating+organization_rating+knowledge_rating)/5'));
    }
    public function getFullAddress() { return implode(', ', array_filter([$this->city, $this->state])); }
    public function hasBadge($badgeName) { return $this->badges()->where('name',$badgeName)->exists(); }
    public function getRankingLevel() {
        $score = $this->technicianProfile?->ranking_score ?? 0;
        if ($score>=90) return 'Elite';
        if ($score>=75) return 'Master Intelbras';
        if ($score>=60) return 'Premium';
        if ($score>=40) return 'Verificado';
        return 'Iniciante';
    }
}
'@

# 2.2 TechnicianProfile
Set-Content -Path "app\Models\TechnicianProfile.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class TechnicianProfile extends Model {
    use HasFactory;
    protected $fillable = ['user_id','company_name','cnpj','experience_years','specialties','ranking_score','is_verified','is_premium','service_radius','total_installations','total_projects','average_rating','service_areas','business_hours','accepts_emergency'];
    protected $casts = ['specialties'=>'array','service_areas'=>'array','business_hours'=>'array','is_verified'=>'boolean','is_premium'=>'boolean','accepts_emergency'=>'boolean'];
    public function user() { return $this->belongsTo(User::class); }
    public function calculateRankingScore() {
        $user = $this->user;
        $score = 0;
        $approvedCerts = $user->certificates()->where('status','approved')->count();
        $score += min($approvedCerts * 4, 20);
        $avgRating = $user->getAverageRating();
        $score += min($avgRating * 5, 25);
        $score += min($this->total_installations * 0.2, 20);
        $totalEngagement = $user->posts()->sum('likes_count') + $user->posts()->sum('comments_count') + $user->posts()->sum('shares_count');
        $score += min($totalEngagement * 0.1, 10);
        $score += min($this->experience_years * 2, 10);
        if ($this->is_verified) $score += 15;
        if ($this->is_premium) $score += 5;
        $this->ranking_score = min($score, 100);
        $this->save();
        return $this->ranking_score;
    }
    public function getSpecialtiesList() {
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
        if (!$this->specialties) return [];
        return array_intersect_key($map, array_flip($this->specialties));
    }
}
'@

# 2.3 Certificate
Set-Content -Path "app\Models\Certificate.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Certificate extends Model {
    use HasFactory;
    protected $fillable = ['user_id','title','issuer','certificate_number','file_path','status','issue_date','expiration_date','ocr_data','rejection_reason','reviewed_by','reviewed_at'];
    protected $casts = ['issue_date'=>'date','expiration_date'=>'date','reviewed_at'=>'datetime','ocr_data'=>'array'];
    public function user() { return $this->belongsTo(User::class); }
    public function reviewer() { return $this->belongsTo(User::class, 'reviewed_by'); }
    public function isApproved() { return $this->status === 'approved'; }
    public function isPending() { return $this->status === 'pending'; }
    public function isExpired() { return $this->expiration_date && $this->expiration_date->isPast(); }
    public function getStatusColor() { return match($this->status) { 'approved'=>'green', 'pending'=>'yellow', 'rejected'=>'red', default=>'gray' }; }
    public function getStatusLabel() { return match($this->status) { 'approved'=>'Aprovado', 'pending'=>'Pendente', 'rejected'=>'Rejeitado', default=>'Desconhecido' }; }
}
'@

# 2.4 Post
Set-Content -Path "app\Models\Post.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
class Post extends Model {
    use HasFactory, SoftDeletes;
    protected $fillable = ['user_id','description','media_type','media_urls','products_used','project_category','client_name','execution_time','project_value','is_portfolio','is_featured','likes_count','comments_count','shares_count','views_count'];
    protected $casts = ['media_urls'=>'array','products_used'=>'array','is_portfolio'=>'boolean','is_featured'=>'boolean','project_value'=>'decimal:2'];
    public function user() { return $this->belongsTo(User::class); }
    public function likes() { return $this->hasMany(PostLike::class); }
    public function comments() { return $this->hasMany(Comment::class)->whereNull('parent_id'); }
    public function isLikedBy($user) { return $this->likes()->where('user_id', $user->id)->exists(); }
    public function getFormattedValue() { return $this->project_value ? 'R$ '.number_format($this->project_value,2,',','.') : null; }
    public function incrementViews() { $this->increment('views_count'); }
}
'@

# 2.5 PostLike
Set-Content -Path "app\Models\PostLike.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class PostLike extends Model {
    use HasFactory;
    protected $fillable = ['post_id','user_id'];
    public function post() { return $this->belongsTo(Post::class); }
    public function user() { return $this->belongsTo(User::class); }
}
'@

# 2.6 Comment
Set-Content -Path "app\Models\Comment.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Comment extends Model {
    use HasFactory;
    protected $fillable = ['post_id','user_id','content','parent_id'];
    public function post() { return $this->belongsTo(Post::class); }
    public function user() { return $this->belongsTo(User::class); }
    public function replies() { return $this->hasMany(Comment::class, 'parent_id'); }
    public function parent() { return $this->belongsTo(Comment::class, 'parent_id'); }
}
'@

# 2.7 Review
Set-Content -Path "app\Models\Review.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Review extends Model {
    use HasFactory;
    protected $fillable = ['technician_id','client_id','quality_rating','service_rating','deadline_rating','organization_rating','knowledge_rating','comment','is_verified_purchase'];
    protected $casts = ['is_verified_purchase'=>'boolean'];
    public function technician() { return $this->belongsTo(User::class, 'technician_id'); }
    public function client() { return $this->belongsTo(User::class, 'client_id'); }
    public function getAverageRating() { return ($this->quality_rating+$this->service_rating+$this->deadline_rating+$this->organization_rating+$this->knowledge_rating)/5; }
    public function getStarRating() { return round($this->getAverageRating()); }
}
'@

# 2.8 ProductSpecialty
Set-Content -Path "app\Models\ProductSpecialty.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class ProductSpecialty extends Model {
    use HasFactory;
    protected $fillable = ['technician_id','product_name','product_category','installations_count','expertise_level'];
    public function technician() { return $this->belongsTo(User::class, 'technician_id'); }
    public function getExpertiseLabel() { return match($this->expertise_level) { 'beginner'=>'Iniciante', 'intermediate'=>'Intermediário', 'advanced'=>'Avançado', 'expert'=>'Expert', default=>'Iniciante' }; }
    public function getExpertiseColor() { return match($this->expertise_level) { 'beginner'=>'gray', 'intermediate'=>'blue', 'advanced'=>'purple', 'expert'=>'gold', default=>'gray' }; }
}
'@

# 2.9 Badge
Set-Content -Path "app\Models\Badge.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Badge extends Model {
    use HasFactory;
    protected $fillable = ['name','icon','color','description','criteria'];
    protected $casts = ['criteria'=>'array'];
    public function users() { return $this->belongsToMany(User::class)->withTimestamps()->withPivot('awarded_at'); }
}
'@

# 2.10 Quote
Set-Content -Path "app\Models\Quote.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Quote extends Model {
    use HasFactory;
    protected $fillable = ['client_id','technician_id','title','description','service_category','photos','address','city','state','latitude','longitude','status','proposed_value','expected_start_date','expected_end_date'];
    protected $casts = ['photos'=>'array','proposed_value'=>'decimal:2','expected_start_date'=>'date','expected_end_date'=>'date'];
    public function client() { return $this->belongsTo(User::class, 'client_id'); }
    public function technician() { return $this->belongsTo(User::class, 'technician_id'); }
    public function isOpen() { return $this->status === 'open'; }
}
'@

# 2.11 Conversation
Set-Content -Path "app\Models\Conversation.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Conversation extends Model {
    use HasFactory;
    protected $fillable = ['user_one_id','user_two_id'];
    public function userOne() { return $this->belongsTo(User::class, 'user_one_id'); }
    public function userTwo() { return $this->belongsTo(User::class, 'user_two_id'); }
    public function messages() { return $this->hasMany(Message::class); }
    public function getOtherUser($userId) { return $this->user_one_id === $userId ? $this->userTwo : $this->userOne; }
}
'@

# 2.12 Message
Set-Content -Path "app\Models\Message.php" -Value @'
<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
class Message extends Model {
    use HasFactory;
    protected $fillable = ['conversation_id','sender_id','content','attachment_path','read_at'];
    protected $casts = ['read_at'=>'datetime'];
    public function conversation() { return $this->belongsTo(Conversation::class); }
    public function sender() { return $this->belongsTo(User::class, 'sender_id'); }
}
'@

# =============================================
# 3. MIDDLEWARE
# =============================================
Write-Host "Criando Middleware..." -ForegroundColor Green
Set-Content -Path "app\Http\Middleware\AdminMiddleware.php" -Value @'
<?php
namespace App\Http\Middleware;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
class AdminMiddleware {
    public function handle(Request $request, Closure $next) {
        if (!Auth::check() || !Auth::user()->isAdmin()) {
            abort(403);
        }
        return $next($request);
    }
}
'@

# Registrar middleware no Kernel (ajuste no arquivo existente)
$kernelPath = "app\Http\Kernel.php"
if (Test-Path $kernelPath) {
    $kernelContent = Get-Content $kernelPath -Raw
    if ($kernelContent -notmatch 'admin.*=>.*AdminMiddleware') {
        $kernelContent = $kernelContent -replace "('web'\s*=>\s*\[)", "`$1`n        'admin' => \App\Http\Middleware\AdminMiddleware::class,"
        Set-Content -Path $kernelPath -Value $kernelContent
    }
}

# =============================================
# 4. CONTROLLERS
# =============================================
Write-Host "Criando Controllers..." -ForegroundColor Green

# ProfileController
Set-Content -Path "app\Http\Controllers\ProfileController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
class ProfileController extends Controller {
    public function show(User $user) {
        $user->load(['technicianProfile', 'certificates'=>fn($q)=>$q->where('status','approved'), 'posts'=>fn($q)=>$q->where('is_portfolio',true)->latest()->limit(6), 'badges', 'productSpecialties', 'receivedReviews']);
        return view('profile.show', ['user'=>$user, 'averageRating'=>$user->getAverageRating(), 'totalReviews'=>$user->receivedReviews()->count(), 'rankingLevel'=>$user->getRankingLevel()]);
    }
    public function update(Request $request) {
        $user = Auth::user();
        $validated = $request->validate([
            'name'=>'required|string|max:255',
            'phone'=>'nullable|string|max:20',
            'city'=>'nullable|string|max:100',
            'state'=>'nullable|string|size:2',
            'bio'=>'nullable|string|max:500',
            'website'=>'nullable|url|max:255',
            'whatsapp'=>'nullable|string|max:20',
            'instagram'=>'nullable|string|max:100',
            'facebook'=>'nullable|string|max:100',
            'avatar'=>'nullable|image|max:2048',
            'cover_photo'=>'nullable|image|max:5120',
        ]);
        if ($request->hasFile('avatar')) {
            if ($user->avatar) Storage::disk('public')->delete($user->avatar);
            $validated['avatar'] = $request->file('avatar')->store('avatars', 'public');
        }
        if ($request->hasFile('cover_photo')) {
            if ($user->cover_photo) Storage::disk('public')->delete($user->cover_photo);
            $validated['cover_photo'] = $request->file('cover_photo')->store('covers', 'public');
        }
        $user->update($validated);
        if ($user->isTechnician()) {
            $profileData = $request->validate([
                'company_name'=>'nullable|string|max:255',
                'experience_years'=>'nullable|integer|min:0',
                'specialties'=>'nullable|array',
                'service_radius'=>'nullable|integer|min:1',
            ]);
            $user->technicianProfile()->updateOrCreate(['user_id'=>$user->id], $profileData);
        }
        return back()->with('success','Perfil atualizado!');
    }
}
'@

# CertificateController
Set-Content -Path "app\Http\Controllers\CertificateController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\Certificate;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
class CertificateController extends Controller {
    public function index() {
        $certificates = Auth::user()->certificates()->latest()->get();
        return view('certificates.index', compact('certificates'));
    }
    public function store(Request $request) {
        $request->validate([
            'title'=>'required|string|max:255',
            'issuer'=>'required|string|max:255',
            'certificate_number'=>'nullable|string|max:100',
            'file'=>'required|file|mimes:pdf,jpg,jpeg,png|max:10240',
            'issue_date'=>'nullable|date',
            'expiration_date'=>'nullable|date|after:issue_date',
        ]);
        $path = $request->file('file')->store('certificates/'.Auth::id(), 'public');
        Auth::user()->certificates()->create([
            'title'=>$request->title,
            'issuer'=>$request->issuer,
            'certificate_number'=>$request->certificate_number,
            'file_path'=>$path,
            'status'=>'pending',
            'issue_date'=>$request->issue_date,
            'expiration_date'=>$request->expiration_date,
        ]);
        return back()->with('success','Certificado enviado para análise!');
    }
    public function download(Certificate $certificate) {
        if ($certificate->user_id !== Auth::id() && !Auth::user()->isAdmin()) abort(403);
        return Storage::disk('public')->download($certificate->file_path);
    }
    public function destroy(Certificate $certificate) {
        if ($certificate->user_id !== Auth::id()) abort(403);
        Storage::disk('public')->delete($certificate->file_path);
        $certificate->delete();
        return back()->with('success','Certificado removido.');
    }
}
'@

# PostController
Set-Content -Path "app\Http\Controllers\PostController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\Post;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Storage;
class PostController extends Controller {
    public function create() {
        $categories = [
            'solar_installation'=>'Instalação Solar','cctv_installation'=>'Instalação CFTV','alarm_installation'=>'Instalação Alarme',
            'access_control'=>'Controle de Acesso','network_setup'=>'Configuração de Rede','intercom_setup'=>'Instalação Interfone',
            'home_automation'=>'Automação Residencial','smart_home'=>'Smart Home','maintenance'=>'Manutenção','consulting'=>'Consultoria','other'=>'Outro',
        ];
        return view('posts.create', compact('categories'));
    }
    public function store(Request $request) {
        $request->validate([
            'description'=>'required|string|max:1000',
            'media_type'=>'nullable|in:image,video,carousel,none',
            'media_files.*'=>'nullable|file|mimes:jpg,jpeg,png,mp4|max:20480',
            'products_used'=>'nullable|array',
            'project_category'=>'nullable|string',
            'client_name'=>'nullable|string|max:255',
            'execution_time'=>'nullable|integer|min:1',
            'project_value'=>'nullable|numeric|min:0',
            'is_portfolio'=>'nullable|boolean',
        ]);
        $mediaUrls = [];
        if ($request->hasFile('media_files')) {
            foreach ($request->file('media_files') as $file) {
                $mediaUrls[] = $file->store('posts/'.Auth::id(), 'public');
            }
        }
        $post = Auth::user()->posts()->create([
            'description'=>$request->description,
            'media_type'=>$request->media_type ?? 'none',
            'media_urls'=>$mediaUrls,
            'products_used'=>$request->products_used,
            'project_category'=>$request->project_category,
            'client_name'=>$request->client_name,
            'execution_time'=>$request->execution_time,
            'project_value'=>$request->project_value,
            'is_portfolio'=>$request->boolean('is_portfolio'),
        ]);
        if ($post->is_portfolio && Auth::user()->technicianProfile) {
            Auth::user()->technicianProfile->increment('total_projects');
            Auth::user()->technicianProfile->calculateRankingScore();
        }
        return redirect()->route('feed')->with('success','Publicação criada!');
    }
    public function show(Post $post) {
        $post->incrementViews();
        $post->load(['user.technicianProfile','comments.user','likes']);
        return view('posts.show', compact('post'));
    }
    public function destroy(Post $post) {
        if ($post->user_id !== Auth::id() && !Auth::user()->isAdmin()) abort(403);
        foreach ($post->media_urls ?? [] as $url) { Storage::disk('public')->delete($url); }
        $post->delete();
        return back()->with('success','Publicação removida.');
    }
}
'@

# FeedController
Set-Content -Path "app\Http\Controllers\FeedController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\Post;
use App\Models\User;
use Illuminate\Http\Request;
class FeedController extends Controller {
    public function index(Request $request) {
        $query = Post::with(['user.technicianProfile','likes','comments'])->withCount(['likes','comments'])->latest();
        if ($request->filled('category')) $query->where('project_category',$request->category);
        if ($request->filled('specialty')) $query->whereHas('user.technicianProfile',fn($q)=>$q->whereJsonContains('specialties',$request->specialty));
        if ($request->filled('product')) $query->whereJsonContains('products_used',$request->product);
        if ($request->filled('city')) $query->whereHas('user',fn($q)=>$q->where('city','like','%'.$request->city.'%'));
        if ($request->filled('state')) $query->whereHas('user',fn($q)=>$q->where('state',$request->state));
        if ($request->has('portfolio_only')) $query->where('is_portfolio',true);
        $posts = $query->paginate(12);
        $featuredTechnicians = User::where('role','technician')
            ->whereHas('technicianProfile',fn($q)=>$q->where('ranking_score','>=',60)->where('is_verified',true))
            ->with('technicianProfile')
            ->orderByDesc(\App\Models\TechnicianProfile::select('ranking_score')->whereColumn('user_id','users.id'))
            ->limit(5)->get();
        return view('feed.index', compact('posts','featuredTechnicians'));
    }
    public function search(Request $request) {
        $request->validate(['q'=>'required|string|min:2','type'=>'nullable|in:technicians,posts,all']);
        $type = $request->type ?? 'all';
        $technicians = collect(); $posts = collect();
        if ($type==='all' || $type==='technicians') {
            $technicians = User::where('role','technician')
                ->where(fn($q)=>$q->where('name','like','%'.$request->q.'%')->orWhere('city','like','%'.$request->q.'%')->orWhere('bio','like','%'.$request->q.'%'))
                ->with('technicianProfile')->limit(20)->get();
        }
        if ($type==='all' || $type==='posts') {
            $posts = Post::where('description','like','%'.$request->q.'%')->orWhere('project_category','like','%'.$request->q.'%')
                ->with(['user.technicianProfile'])->latest()->limit(20)->get();
        }
        return view('search.results', compact('technicians','posts','request'));
    }
}
'@

# SearchController
Set-Content -Path "app\Http\Controllers\SearchController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\User;
use Illuminate\Http\Request;
class SearchController extends Controller {
    public function technicians(Request $request) {
        $query = User::where('role','technician')
            ->with(['technicianProfile','certificates'=>fn($q)=>$q->where('status','approved'),'productSpecialties']);
        if ($request->filled('city')) $query->where('city','like','%'.$request->city.'%');
        if ($request->filled('state')) $query->where('state',$request->state);
        if ($request->filled('specialty')) $query->whereHas('technicianProfile',fn($q)=>$q->whereJsonContains('specialties',$request->specialty));
        if ($request->filled('product')) $query->whereHas('productSpecialties',fn($q)=>$q->where('product_name',$request->product));
        if ($request->filled('certification')) $query->whereHas('certificates',fn($q)=>$q->where('title','like','%'.$request->certification.'%')->where('status','approved'));
        if ($request->filled('min_rating')) $query->whereHas('technicianProfile',fn($q)=>$q->where('average_rating','>=',$request->min_rating));
        if ($request->filled('min_ranking')) $query->whereHas('technicianProfile',fn($q)=>$q->where('ranking_score','>=',$request->min_ranking));
        if ($request->filled('verified')) $query->whereHas('technicianProfile',fn($q)=>$q->where('is_verified',true));
        $orderBy = $request->order_by ?? 'ranking';
        switch ($orderBy) {
            case 'rating': $query->orderByDesc(\App\Models\TechnicianProfile::select('average_rating')->whereColumn('user_id','users.id')); break;
            case 'experience': $query->orderByDesc(\App\Models\TechnicianProfile::select('experience_years')->whereColumn('user_id','users.id')); break;
            case 'installations': $query->orderByDesc(\App\Models\TechnicianProfile::select('total_installations')->whereColumn('user_id','users.id')); break;
            case 'name': $query->orderBy('name'); break;
            default: $query->orderByDesc(\App\Models\TechnicianProfile::select('ranking_score')->whereColumn('user_id','users.id'));
        }
        $technicians = $query->paginate(12);
        $states = User::where('role','technician')->whereNotNull('state')->distinct()->pluck('state');
        return view('search.technicians', compact('technicians','states'));
    }
}
'@

# ReviewController
Set-Content -Path "app\Http\Controllers\ReviewController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\Review;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
class ReviewController extends Controller {
    public function store(Request $request, User $technician) {
        if ($technician->id === Auth::id()) return back()->with('error','Você não pode avaliar a si mesmo.');
        $request->validate([
            'quality_rating'=>'required|integer|between:1,5',
            'service_rating'=>'required|integer|between:1,5',
            'deadline_rating'=>'required|integer|between:1,5',
            'organization_rating'=>'required|integer|between:1,5',
            'knowledge_rating'=>'required|integer|between:1,5',
            'comment'=>'nullable|string|max:500',
        ]);
        Review::create([
            'technician_id'=>$technician->id,
            'client_id'=>Auth::id(),
            'quality_rating'=>$request->quality_rating,
            'service_rating'=>$request->service_rating,
            'deadline_rating'=>$request->deadline_rating,
            'organization_rating'=>$request->organization_rating,
            'knowledge_rating'=>$request->knowledge_rating,
            'comment'=>$request->comment,
        ]);
        if ($technician->technicianProfile) {
            $avgRating = $technician->receivedReviews()->avg(\DB::raw('(quality_rating+service_rating+deadline_rating+organization_rating+knowledge_rating)/5'));
            $technician->technicianProfile->update(['average_rating'=>$avgRating]);
            $technician->technicianProfile->calculateRankingScore();
        }
        return back()->with('success','Avaliação enviada!');
    }
}
'@

# AdminController
Set-Content -Path "app\Http\Controllers\AdminController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\User;
use App\Models\Certificate;
use App\Models\Post;
use App\Models\Review;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
class AdminController extends Controller {
    public function dashboard() {
        $stats = [
            'total_technicians'=>User::where('role','technician')->count(),
            'total_clients'=>User::where('role','client')->count(),
            'pending_certificates'=>Certificate::where('status','pending')->count(),
            'total_posts'=>Post::count(),
            'total_reviews'=>Review::count(),
            'verified_technicians'=>User::where('role','technician')->whereHas('technicianProfile',fn($q)=>$q->where('is_verified',true))->count(),
        ];
        $recentCertificates = Certificate::with('user')->where('status','pending')->latest()->limit(10)->get();
        $topTechnicians = User::where('role','technician')->whereHas('technicianProfile')->with('technicianProfile')
            ->orderByDesc(\App\Models\TechnicianProfile::select('ranking_score')->whereColumn('user_id','users.id'))->limit(10)->get();
        $recentPosts = Post::with('user')->latest()->limit(10)->get();
        return view('admin.dashboard', compact('stats','recentCertificates','topTechnicians','recentPosts'));
    }
    public function certificates() {
        $certificates = Certificate::with('user')->when(request('status'),fn($q)=>$q->where('status',request('status')))->latest()->paginate(20);
        return view('admin.certificates', compact('certificates'));
    }
    public function approveCertificate(Certificate $certificate) {
        $certificate->update(['status'=>'approved','reviewed_by'=>Auth::id(),'reviewed_at'=>now()]);
        if ($certificate->user->technicianProfile) $certificate->user->technicianProfile->calculateRankingScore();
        return back()->with('success','Certificado aprovado!');
    }
    public function rejectCertificate(Request $request, Certificate $certificate) {
        $request->validate(['reason'=>'required|string|max:500']);
        $certificate->update(['status'=>'rejected','rejection_reason'=>$request->reason,'reviewed_by'=>Auth::id(),'reviewed_at'=>now()]);
        return back()->with('success','Certificado rejeitado.');
    }
    public function technicians() {
        $technicians = User::where('role','technician')->with('technicianProfile')
            ->when(request('verified'),fn($q)=>$q->whereHas('technicianProfile',fn($sq)=>$sq->where('is_verified',request('verified')==='yes')))
            ->when(request('city'),fn($q)=>$q->where('city','like','%'.request('city').'%'))
            ->when(request('state'),fn($q)=>$q->where('state',request('state')))
            ->when(request('specialty'),fn($q)=>$q->whereHas('technicianProfile',fn($sq)=>$sq->whereJsonContains('specialties',request('specialty'))))
            ->orderByDesc(\App\Models\TechnicianProfile::select('ranking_score')->whereColumn('user_id','users.id'))
            ->paginate(20);
        return view('admin.technicians', compact('technicians'));
    }
    public function toggleVerification(User $user) {
        if ($user->technicianProfile) {
            $user->technicianProfile->update(['is_verified'=>!$user->technicianProfile->is_verified]);
            $user->technicianProfile->calculateRankingScore();
        }
        return back()->with('success','Status alterado!');
    }
    public function togglePremium(User $user) {
        if ($user->technicianProfile) {
            $user->technicianProfile->update(['is_premium'=>!$user->technicianProfile->is_premium]);
            $user->technicianProfile->calculateRankingScore();
        }
        return back()->with('success','Premium alterado!');
    }
    public function toggleFeatured(Post $post) {
        $post->update(['is_featured'=>!$post->is_featured]);
        return back()->with('success','Destaque alterado!');
    }
    public function reports() {
        $techniciansByState = User::where('role','technician')->whereNotNull('state')->selectRaw('state, COUNT(*) as count')->groupBy('state')->orderByDesc('count')->get();
        $certificatesByStatus = Certificate::selectRaw('status, COUNT(*) as count')->groupBy('status')->get();
        return view('admin.reports', compact('techniciansByState','certificatesByStatus'));
    }
}
'@

# LikeController
Set-Content -Path "app\Http\Controllers\LikeController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\Post;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
class LikeController extends Controller {
    public function toggle(Post $post) {
        $like = $post->likes()->where('user_id', Auth::id())->first();
        if ($like) {
            $like->delete();
            $post->decrement('likes_count');
        } else {
            $post->likes()->create(['user_id'=>Auth::id()]);
            $post->increment('likes_count');
        }
        return back();
    }
}
'@

# CommentController
Set-Content -Path "app\Http\Controllers\CommentController.php" -Value @'
<?php
namespace App\Http\Controllers;
use App\Models\Post;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
class CommentController extends Controller {
    public function store(Request $request, Post $post) {
        $request->validate(['content'=>'required|string|max:500']);
        $post->comments()->create(['user_id'=>Auth::id(),'content'=>$request->content]);
        $post->increment('comments_count');
        return back()->with('success','Comentário adicionado!');
    }
}
'@

# =============================================
# 5. ROTAS (web.php)
# =============================================
Write-Host "Criando rotas..." -ForegroundColor Green
Set-Content -Path "routes\web.php" -Value @'
<?php
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\CertificateController;
use App\Http\Controllers\PostController;
use App\Http\Controllers\FeedController;
use App\Http\Controllers\AdminController;
use App\Http\Controllers\SearchController;
use App\Http\Controllers\ReviewController;
use Illuminate\Support\Facades\Route;

Route::get('/', fn()=>view('welcome'))->name('home');
Route::get('/search/technicians', [SearchController::class, 'technicians'])->name('search.technicians');

Route::middleware(['auth', 'verified'])->group(function () {
    Route::get('/feed', [FeedController::class, 'index'])->name('feed');
    Route::get('/feed/search', [FeedController::class, 'search'])->name('feed.search');
    Route::get('/profile/{user}', [ProfileController::class, 'show'])->name('profile.show');
    Route::put('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::get('/certificates', [CertificateController::class, 'index'])->name('certificates.index');
    Route::post('/certificates', [CertificateController::class, 'store'])->name('certificates.store');
    Route::get('/certificates/{certificate}/download', [CertificateController::class, 'download'])->name('certificates.download');
    Route::delete('/certificates/{certificate}', [CertificateController::class, 'destroy'])->name('certificates.destroy');
    Route::get('/posts/create', [PostController::class, 'create'])->name('posts.create');
    Route::post('/posts', [PostController::class, 'store'])->name('posts.store');
    Route::get('/posts/{post}', [PostController::class, 'show'])->name('posts.show');
    Route::delete('/posts/{post}', [PostController::class, 'destroy'])->name('posts.destroy');
    Route::post('/posts/{post}/like', [\App\Http\Controllers\LikeController::class, 'toggle'])->name('posts.like');
    Route::post('/posts/{post}/comments', [\App\Http\Controllers\CommentController::class, 'store'])->name('comments.store');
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
'@

# =============================================
# 6. VIEWS
# =============================================
Write-Host "Criando views..." -ForegroundColor Green

# 6.1 Layout
Set-Content -Path "resources\views\layouts\app.blade.php" -Value @'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'IntelConnect Pro')</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        'intelbras': { 'blue':'#0054A6', 'green':'#00A650', 'orange':'#FF6B00', 'dark':'#1A1A2E' }
                    }
                }
            }
        }
    </script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>
</head>
<body class="bg-gray-50">
    <nav class="bg-intelbras-dark text-white shadow-lg">
        <div class="max-w-7xl mx-auto px-4 flex justify-between items-center h-16">
            <a href="/" class="flex items-center space-x-2">
                <i class="fas fa-bolt text-intelbras-orange text-2xl"></i>
                <span class="font-bold text-xl">Intel<span class="text-intelbras-orange">Connect</span> Pro</span>
            </a>
            <div class="hidden md:flex items-center space-x-6">
                @auth
                    <a href="{{ route('feed') }}" class="hover:text-intelbras-orange"><i class="fas fa-newspaper mr-1"></i> Feed</a>
                    <a href="{{ route('search.technicians') }}" class="hover:text-intelbras-orange"><i class="fas fa-search mr-1"></i> Técnicos</a>
                    @if(auth()->user()->isTechnician())
                        <a href="{{ route('posts.create') }}" class="hover:text-intelbras-orange"><i class="fas fa-plus-circle mr-1"></i> Publicar</a>
                        <a href="{{ route('certificates.index') }}" class="hover:text-intelbras-orange"><i class="fas fa-certificate mr-1"></i> Certificados</a>
                    @endif
                    @if(auth()->user()->isAdmin())
                        <a href="{{ route('admin.dashboard') }}" class="hover:text-intelbras-orange"><i class="fas fa-cog mr-1"></i> Admin</a>
                    @endif
                    <div x-data="{ open: false }" class="relative">
                        <button @click="open = !open" class="flex items-center space-x-2 hover:text-intelbras-orange">
                            <img src="{{ auth()->user()->avatar ?? 'https://ui-avatars.com/api/?name='.urlencode(auth()->user()->name) }}" class="w-8 h-8 rounded-full border-2 border-intelbras-orange">
                            <span>{{ auth()->user()->name }}</span>
                        </button>
                        <div x-show="open" @click.away="open = false" class="absolute right-0 mt-2 w-48 bg-white rounded-lg shadow-lg py-2 text-gray-800 z-50">
                            <a href="{{ route('profile.show', auth()->user()) }}" class="block px-4 py-2 hover:bg-gray-100"><i class="fas fa-user mr-2"></i> Meu Perfil</a>
                            <form method="POST" action="{{ route('logout') }}">
                                @csrf
                                <button type="submit" class="block w-full text-left px-4 py-2 hover:bg-gray-100 text-red-600"><i class="fas fa-sign-out-alt mr-2"></i> Sair</button>
                            </form>
                        </div>
                    </div>
                @else
                    <a href="{{ route('login') }}" class="hover:text-intelbras-orange">Entrar</a>
                    <a href="{{ route('register') }}" class="bg-intelbras-orange text-white px-4 py-2 rounded-lg hover:bg-opacity-90">Cadastrar</a>
                @endauth
            </div>
        </div>
    </nav>
    <main class="min-h-screen">
        @yield('content')
    </main>
    <footer class="bg-intelbras-dark text-white py-8 mt-12">
        <div class="max-w-7xl mx-auto px-4 text-center">
            <p>&copy; 2024 IntelConnect Pro. Todos os direitos reservados.</p>
        </div>
    </footer>
</body>
</html>
'@

# 6.2 Welcome
Set-Content -Path "resources\views\welcome.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'IntelConnect Pro - Rede Profissional de Técnicos Intelbras')
@section('content')
<div class="bg-gradient-to-r from-intelbras-dark to-blue-900 text-white">
    <div class="max-w-7xl mx-auto px-4 py-20 text-center">
        <h1 class="text-5xl font-bold mb-6">Encontre os Melhores <span class="text-intelbras-orange">Técnicos Intelbras</span></h1>
        <p class="text-xl mb-8 text-gray-300">A maior rede profissional de técnicos especializados em automação, energia solar e segurança eletrônica</p>
        <div class="max-w-2xl mx-auto">
            <form action="{{ route('search.technicians') }}" method="GET" class="flex gap-2">
                <input type="text" name="city" placeholder="Digite sua cidade..." class="flex-1 px-4 py-3 rounded-lg text-gray-800">
                <button type="submit" class="bg-intelbras-orange px-6 py-3 rounded-lg font-bold hover:bg-opacity-90"><i class="fas fa-search mr-2"></i> Buscar Técnicos</button>
            </form>
        </div>
        <div class="grid grid-cols-2 md:grid-cols-4 gap-6 mt-16">
            <div><div class="text-3xl font-bold text-intelbras-orange">500+</div><div class="text-gray-400">Técnicos Verificados</div></div>
            <div><div class="text-3xl font-bold text-intelbras-green">10.000+</div><div class="text-gray-400">Instalações</div></div>
            <div><div class="text-3xl font-bold text-intelbras-orange">98%</div><div class="text-gray-400">Satisfação</div></div>
            <div><div class="text-3xl font-bold text-intelbras-green">27</div><div class="text-gray-400">Estados</div></div>
        </div>
    </div>
</div>
<div class="max-w-7xl mx-auto px-4 py-16">
    <h2 class="text-3xl font-bold text-center mb-12">Especialidades</h2>
    <div class="grid grid-cols-2 md:grid-cols-5 gap-6">
        @foreach([['fa-solar-panel','Energia Solar','text-yellow-500'],['fa-video','CFTV','text-blue-500'],['fa-shield-halved','Alarmes','text-red-500'],['fa-house-laptop','Automação','text-purple-500'],['fa-lock','Controle de Acesso','text-green-500'],['fa-network-wired','Redes','text-indigo-500'],['fa-phone','Interfonia','text-pink-500'],['fa-microchip','Smart Home','text-cyan-500'],['fa-building-shield','Portaria Remota','text-teal-500'],['fa-cable-car','Cabeamento','text-orange-500']] as $cat)
        <a href="{{ route('search.technicians', ['specialty'=>Str::slug($cat[1])]) }}" class="bg-white p-6 rounded-xl shadow-md hover:shadow-xl transition text-center">
            <i class="fas {{ $cat[0] }} text-4xl {{ $cat[2] }} mb-3"></i>
            <h3 class="font-semibold">{{ $cat[1] }}</h3>
        </a>
        @endforeach
    </div>
</div>
<div class="bg-gray-100 py-16">
    <div class="max-w-7xl mx-auto px-4">
        <h2 class="text-3xl font-bold text-center mb-12">Como Funciona</h2>
        <div class="grid md:grid-cols-3 gap-8">
            <div class="text-center"><div class="bg-intelbras-blue text-white w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4 text-2xl font-bold">1</div><h3 class="text-xl font-bold mb-2">Cadastre-se</h3><p class="text-gray-600">Crie seu perfil profissional e adicione suas certificações Intelbras</p></div>
            <div class="text-center"><div class="bg-intelbras-blue text-white w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4 text-2xl font-bold">2</div><h3 class="text-xl font-bold mb-2">Publique seu Trabalho</h3><p class="text-gray-600">Mostre seus projetos, instalações e conquiste avaliações</p></div>
            <div class="text-center"><div class="bg-intelbras-blue text-white w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4 text-2xl font-bold">3</div><h3 class="text-xl font-bold mb-2">Seja Encontrado</h3><p class="text-gray-600">Clientes encontram você pelo ranking e avaliações positivas</p></div>
        </div>
    </div>
</div>
@endsection
'@

# 6.3 Profile show
Set-Content -Path "resources\views\profile\show.blade.php" -Value @'
@extends('layouts.app')
@section('title', $user->name.' - IntelConnect Pro')
@section('content')
<div class="max-w-5xl mx-auto px-4 py-8">
    <div class="relative h-64 bg-gradient-to-r from-intelbras-blue to-blue-800 rounded-t-xl"></div>
    <div class="bg-white shadow-xl rounded-b-xl p-6 -mt-20 relative">
        <div class="flex flex-col md:flex-row items-start md:items-end gap-6">
            <img src="{{ $user->avatar ? Storage::url($user->avatar) : 'https://ui-avatars.com/api/?name='.urlencode($user->name).'&size=150' }}" class="w-32 h-32 rounded-full border-4 border-white shadow-lg -mt-20">
            <div class="flex-1">
                <div class="flex items-center gap-3">
                    <h1 class="text-3xl font-bold">{{ $user->name }}</h1>
                    @if($user->technicianProfile?->is_verified)<i class="fas fa-check-circle text-blue-500"></i>@endif
                    @if($user->technicianProfile?->is_premium)<span class="bg-yellow-400 text-yellow-900 px-2 py-1 rounded text-xs font-bold">PREMIUM</span>@endif
                </div>
                @if($user->isTechnician())<p class="text-gray-600 text-lg">{{ $user->technicianProfile?->company_name }}</p>@endif
                <div class="flex flex-wrap gap-4 mt-3 text-sm text-gray-500">
                    @if($user->city)<span><i class="fas fa-map-marker-alt mr-1"></i>{{ $user->getFullAddress() }}</span>@endif
                    @if($user->technicianProfile)<span><i class="fas fa-briefcase mr-1"></i>{{ $user->technicianProfile->experience_years }} anos</span>
                    <span><i class="fas fa-star text-yellow-500 mr-1"></i>{{ number_format($averageRating,1) }} ({{ $totalReviews }})</span>@endif
                </div>
            </div>
        </div>
    </div>
    <div class="grid md:grid-cols-3 gap-6 mt-8">
        <div class="md:col-span-1 space-y-6">
            @if($user->bio)
            <div class="bg-white rounded-xl shadow p-6"><h3 class="font-bold text-lg mb-3">Sobre</h3><p class="text-gray-600">{{ $user->bio }}</p></div>
            @endif
            @if($user->isTechnician() && $user->technicianProfile?->specialties)
            <div class="bg-white rounded-xl shadow p-6"><h3 class="font-bold text-lg mb-3">Especialidades</h3>
                <div class="flex flex-wrap gap-2">@foreach($user->technicianProfile->getSpecialtiesList() as $label)<span class="bg-blue-100 text-blue-800 px-3 py-1 rounded-full text-sm">{{ $label }}</span>@endforeach</div>
            </div>
            @endif
            <div class="bg-white rounded-xl shadow p-6"><h3 class="font-bold text-lg mb-3">Ranking</h3>
                <div class="text-center"><div class="text-4xl font-bold text-intelbras-orange">{{ $user->technicianProfile?->ranking_score ?? 0 }}</div><div class="text-gray-600">pontos</div><div class="mt-2 inline-block px-3 py-1 rounded-full text-sm font-bold bg-gradient-to-r from-yellow-400 to-yellow-600 text-white">{{ $rankingLevel }}</div></div>
            </div>
        </div>
        <div class="md:col-span-2 space-y-6">
            @if($user->isTechnician())
            <div class="bg-white rounded-xl shadow p-6"><h3 class="font-bold text-xl mb-4">Certificações</h3>
                <div class="grid grid-cols-2 md:grid-cols-3 gap-4">
                    @forelse($user->certificates->where('status','approved') as $cert)
                        <div class="border rounded-lg p-3 text-center"><i class="fas fa-certificate text-2xl text-intelbras-blue mb-2"></i><h4 class="font-semibold text-sm">{{ $cert->title }}</h4><p class="text-xs text-gray-500">{{ $cert->issuer }}</p></div>
                    @empty
                        <p class="text-gray-500 col-span-full">Nenhum certificado aprovado ainda.</p>
                    @endforelse
                </div>
            </div>
            @endif
            <div class="bg-white rounded-xl shadow p-6"><h3 class="font-bold text-xl mb-4">Portfólio</h3>
                <div class="grid md:grid-cols-2 gap-4">
                    @forelse($user->posts->where('is_portfolio',true) as $post)
                        <a href="{{ route('posts.show', $post) }}" class="block border rounded-lg overflow-hidden hover:shadow-lg">
                            @if($post->media_urls && count($post->media_urls)>0)<img src="{{ Storage::url($post->media_urls[0]) }}" class="w-full h-48 object-cover">@endif
                            <div class="p-4"><p class="font-semibold">{{ Str::limit($post->description,100) }}</p><div class="flex justify-between text-sm text-gray-500 mt-2"><span><i class="far fa-heart mr-1"></i>{{ $post->likes_count }}</span><span><i class="far fa-comment mr-1"></i>{{ $post->comments_count }}</span></div></div>
                        </a>
                    @empty
                        <p class="text-gray-500 col-span-full">Nenhum projeto no portfólio.</p>
                    @endforelse
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
'@

# 6.4 Certificates index
Set-Content -Path "resources\views\certificates\index.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Meus Certificados')
@section('content')
<div class="max-w-4xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Meus Certificados</h1>
    @if(session('success'))<div class="bg-green-100 text-green-700 p-4 rounded mb-4">{{ session('success') }}</div>@endif
    <form action="{{ route('certificates.store') }}" method="POST" enctype="multipart/form-data" class="bg-white shadow rounded p-6 mb-8">
        @csrf
        <h2 class="text-xl font-semibold mb-4">Enviar Novo Certificado</h2>
        <div class="grid md:grid-cols-2 gap-4">
            <input type="text" name="title" placeholder="Título (ex: Instalador Solar)" class="border p-2 rounded" required>
            <input type="text" name="issuer" placeholder="Emitente" value="Intelbras" class="border p-2 rounded" required>
            <input type="text" name="certificate_number" placeholder="Número do certificado" class="border p-2 rounded">
            <input type="file" name="file" class="border p-2 rounded" required accept=".pdf,.jpg,.jpeg,.png">
            <input type="date" name="issue_date" class="border p-2 rounded">
            <input type="date" name="expiration_date" class="border p-2 rounded">
        </div>
        <button class="mt-4 bg-intelbras-blue text-white px-6 py-2 rounded hover:bg-blue-700">Enviar</button>
    </form>
    <div class="space-y-4">
        @foreach($certificates as $cert)
            <div class="bg-white shadow rounded p-4 flex justify-between items-center">
                <div>
                    <h3 class="font-bold">{{ $cert->title }}</h3>
                    <p class="text-sm text-gray-600">{{ $cert->issuer }}</p>
                    <span class="text-xs px-2 py-1 rounded bg-{{ $cert->getStatusColor() }}-100 text-{{ $cert->getStatusColor() }}-700">{{ $cert->getStatusLabel() }}</span>
                </div>
                <div class="flex gap-2">
                    <a href="{{ route('certificates.download', $cert) }}" class="text-blue-600"><i class="fas fa-download"></i></a>
                    <form action="{{ route('certificates.destroy', $cert) }}" method="POST" onsubmit="return confirm('Remover?')">
                        @csrf @method('DELETE')
                        <button class="text-red-600"><i class="fas fa-trash"></i></button>
                    </form>
                </div>
            </div>
        @endforeach
    </div>
</div>
@endsection
'@

# 6.5 Posts create
Set-Content -Path "resources\views\posts\create.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Nova Publicação')
@section('content')
<div class="max-w-3xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Nova Publicação</h1>
    <form action="{{ route('posts.store') }}" method="POST" enctype="multipart/form-data" class="bg-white shadow rounded p-6">
        @csrf
        <textarea name="description" rows="4" class="w-full border p-3 rounded mb-4" placeholder="Descreva seu projeto..." required></textarea>
        <div class="grid md:grid-cols-2 gap-4">
            <select name="media_type" class="border p-2 rounded"><option value="none">Sem mídia</option><option value="image">Imagem</option><option value="video">Vídeo</option><option value="carousel">Carrossel</option></select>
            <input type="file" name="media_files[]" multiple class="border p-2 rounded" accept="image/*,video/mp4">
            <select name="project_category" class="border p-2 rounded">
                <option value="">Selecione a categoria</option>
                <option value="solar_installation">Instalação Solar</option>
                <option value="cctv_installation">CFTV</option>
                <option value="alarm_installation">Alarme</option>
                <option value="access_control">Controle de Acesso</option>
                <option value="network_setup">Redes</option>
                <option value="intercom_setup">Interfonia</option>
                <option value="home_automation">Automação</option>
                <option value="smart_home">Smart Home</option>
                <option value="other">Outro</option>
            </select>
            <input type="text" name="client_name" class="border p-2 rounded" placeholder="Nome do cliente (opcional)">
            <input type="number" name="execution_time" class="border p-2 rounded" placeholder="Tempo de execução (horas)">
            <input type="number" step="0.01" name="project_value" class="border p-2 rounded" placeholder="Valor do projeto (R$)">
        </div>
        <label class="flex items-center mt-4"><input type="checkbox" name="is_portfolio" value="1" class="mr-2"> Adicionar ao portfólio</label>
        <button class="mt-6 bg-intelbras-orange text-white px-8 py-3 rounded-lg font-bold hover:bg-opacity-90">Publicar</button>
    </form>
</div>
@endsection
'@

# 6.6 Posts show
Set-Content -Path "resources\views\posts\show.blade.php" -Value @'
@extends('layouts.app')
@section('title', $post->description)
@section('content')
<div class="max-w-3xl mx-auto px-4 py-8">
    <div class="bg-white shadow rounded p-6">
        <div class="flex items-center mb-4">
            <img src="{{ $post->user->avatar ?? 'https://ui-avatars.com/api/?name='.urlencode($post->user->name) }}" class="w-10 h-10 rounded-full mr-3">
            <div><a href="{{ route('profile.show', $post->user) }}" class="font-bold">{{ $post->user->name }}</a><p class="text-xs text-gray-500">{{ $post->created_at->diffForHumans() }}</p></div>
        </div>
        <p class="text-lg mb-4">{{ $post->description }}</p>
        @if($post->media_urls)
            <div class="grid grid-cols-2 gap-2 mb-4">
                @foreach($post->media_urls as $url)<img src="{{ Storage::url($url) }}" class="rounded">@endforeach
            </div>
        @endif
        <div class="flex justify-between text-gray-600">
            <form action="{{ route('posts.like', $post) }}" method="POST">@csrf <button class="{{ $post->isLikedBy(auth()->user()) ? 'text-red-500' : '' }}"><i class="far fa-heart"></i> {{ $post->likes_count }}</button></form>
            <span><i class="far fa-comment"></i> {{ $post->comments_count }}</span>
        </div>
    </div>
    <div class="mt-6 bg-white shadow rounded p-4">
        <h3 class="font-bold mb-2">Comentários</h3>
        <form action="{{ route('comments.store', $post) }}" method="POST" class="flex gap-2 mb-4">@csrf <input name="content" class="flex-1 border p-2 rounded" placeholder="Escreva um comentário..." required><button class="bg-intelbras-blue text-white px-4 py-2 rounded">Enviar</button></form>
        @foreach($post->comments as $comment)
            <div class="border-b py-2"><strong>{{ $comment->user->name }}</strong><p class="text-gray-700">{{ $comment->content }}</p></div>
        @endforeach
    </div>
</div>
@endsection
'@

# 6.7 Feed index
Set-Content -Path "resources\views\feed\index.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Feed')
@section('content')
<div class="max-w-5xl mx-auto px-4 py-8 grid md:grid-cols-3 gap-8">
    <div class="md:col-span-2 space-y-6">
        @foreach($posts as $post)
            <div class="bg-white shadow rounded p-6">
                <div class="flex items-center mb-4">
                    <img src="{{ $post->user->avatar ?? 'https://ui-avatars.com/api/?name='.urlencode($post->user->name) }}" class="w-10 h-10 rounded-full mr-3">
                    <div><a href="{{ route('profile.show', $post->user) }}" class="font-bold">{{ $post->user->name }}</a><p class="text-xs text-gray-500">{{ $post->created_at->diffForHumans() }}</p></div>
                </div>
                <p class="mb-3">{{ $post->description }}</p>
                @if($post->media_urls)
                    <div class="grid grid-cols-2 gap-2 mb-4">@foreach($post->media_urls as $url)<img src="{{ Storage::url($url) }}" class="rounded">@endforeach</div>
                @endif
                <div class="flex justify-between text-gray-600 text-sm">
                    <form action="{{ route('posts.like', $post) }}" method="POST">@csrf<button class="{{ $post->isLikedBy(auth()->user()) ? 'text-red-500' : '' }}"><i class="far fa-heart"></i> {{ $post->likes_count }}</button></form>
                    <a href="{{ route('posts.show', $post) }}" class="hover:text-blue-600"><i class="far fa-comment"></i> {{ $post->comments_count }}</a>
                </div>
            </div>
        @endforeach
        {{ $posts->links() }}
    </div>
    <div class="space-y-6">
        <div class="bg-white shadow rounded p-4"><h3 class="font-bold mb-2">Técnicos em Destaque</h3>
            @foreach($featuredTechnicians as $tech)
                <div class="flex items-center py-2 border-b"><img src="{{ $tech->avatar ?? 'https://ui-avatars.com/api/?name='.urlencode($tech->name) }}" class="w-8 h-8 rounded-full mr-2"><a href="{{ route('profile.show', $tech) }}" class="font-semibold">{{ $tech->name }}</a><span class="ml-auto text-yellow-500">{{ $tech->technicianProfile?->ranking_score }}</span></div>
            @endforeach
        </div>
    </div>
</div>
@endsection
'@

# 6.8 Admin dashboard
Set-Content -Path "resources\views\admin\dashboard.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Painel Admin')
@section('content')
<div class="max-w-7xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Painel Administrativo</h1>
    <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
        @foreach(['Técnicos'=>$stats['total_technicians'],'Clientes'=>$stats['total_clients'],'Certificados Pendentes'=>$stats['pending_certificates'],'Posts'=>$stats['total_posts'],'Avaliações'=>$stats['total_reviews'],'Verificados'=>$stats['verified_technicians']] as $label=>$value)
        <div class="bg-white shadow rounded p-4 text-center"><div class="text-2xl font-bold text-intelbras-blue">{{ $value }}</div><div class="text-gray-600">{{ $label }}</div></div>
        @endforeach
    </div>
    <div class="grid md:grid-cols-2 gap-8">
        <div class="bg-white shadow rounded p-4"><h2 class="font-bold text-lg mb-2">Top 10 Técnicos</h2><ul>@foreach($topTechnicians as $t)<li class="flex justify-between py-1"><span>{{ $t->name }}</span><span class="font-bold">{{ $t->technicianProfile?->ranking_score }}</span></li>@endforeach</ul></div>
        <div class="bg-white shadow rounded p-4"><h2 class="font-bold text-lg mb-2">Certificados Pendentes</h2><ul>@foreach($recentCertificates as $c)<li class="flex justify-between py-1"><span>{{ $c->user->name }} - {{ $c->title }}</span><a href="{{ route('admin.certificates') }}" class="text-blue-600 text-sm">Revisar</a></li>@endforeach</ul></div>
    </div>
</div>
@endsection
'@

# 6.9 Admin certificates
Set-Content -Path "resources\views\admin\certificates.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Gerenciar Certificados')
@section('content')
<div class="max-w-6xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Certificados</h1>
    <table class="w-full bg-white shadow rounded">
        <thead><tr class="bg-gray-100"><th class="p-2">Técnico</th><th>Título</th><th>Status</th><th>Ações</th></tr></thead>
        <tbody>
            @foreach($certificates as $cert)
                <tr class="border-t">
                    <td class="p-2">{{ $cert->user->name }}</td><td>{{ $cert->title }}</td>
                    <td><span class="px-2 py-1 rounded text-xs bg-{{ $cert->getStatusColor() }}-100 text-{{ $cert->getStatusColor() }}-700">{{ $cert->getStatusLabel() }}</span></td>
                    <td class="flex gap-2 p-2">
                        @if($cert->isPending())
                        <form action="{{ route('admin.certificates.approve', $cert) }}" method="POST">@csrf @method('PATCH')<button class="text-green-600">Aprovar</button></form>
                        <form action="{{ route('admin.certificates.reject', $cert) }}" method="POST">@csrf @method('PATCH')<input name="reason" placeholder="Motivo" class="border p-1 text-sm"><button class="text-red-600 ml-1">Rejeitar</button></form>
                        @endif
                    </td>
                </tr>
            @endforeach
        </tbody>
    </table>
    {{ $certificates->links() }}
</div>
@endsection
'@

# 6.10 Admin technicians
Set-Content -Path "resources\views\admin\technicians.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Gerenciar Técnicos')
@section('content')
<div class="max-w-6xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Técnicos</h1>
    <table class="w-full bg-white shadow rounded">
        <thead><tr class="bg-gray-100"><th class="p-2">Nome</th><th>Cidade</th><th>Especialidades</th><th>Ranking</th><th>Verificado</th><th>Premium</th><th>Ações</th></tr></thead>
        <tbody>
            @foreach($technicians as $tech)
                <tr class="border-t">
                    <td class="p-2">{{ $tech->name }}</td><td>{{ $tech->city }}/{{ $tech->state }}</td>
                    <td>{{ implode(', ', $tech->technicianProfile?->getSpecialtiesList() ?? []) }}</td>
                    <td>{{ $tech->technicianProfile?->ranking_score }}</td>
                    <td>{{ $tech->technicianProfile?->is_verified ? 'Sim' : 'Não' }}</td>
                    <td>{{ $tech->technicianProfile?->is_premium ? 'Sim' : 'Não' }}</td>
                    <td class="flex gap-2">
                        <form action="{{ route('admin.technicians.verify', $tech) }}" method="POST">@csrf @method('PATCH')<button class="text-blue-600">Toggle Verif.</button></form>
                        <form action="{{ route('admin.technicians.premium', $tech) }}" method="POST">@csrf @method('PATCH')<button class="text-yellow-600">Toggle Premium</button></form>
                    </td>
                </tr>
            @endforeach
        </tbody>
    </table>
    {{ $technicians->links() }}
</div>
@endsection
'@

# 6.11 Admin reports
Set-Content -Path "resources\views\admin\reports.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Relatórios')
@section('content')
<div class="max-w-5xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Relatórios</h1>
    <div class="grid md:grid-cols-2 gap-8">
        <div class="bg-white shadow rounded p-4"><h2 class="font-bold text-lg mb-2">Técnicos por Estado</h2><ul>@foreach($techniciansByState as $item)<li class="flex justify-between py-1"><span>{{ $item->state }}</span><span>{{ $item->count }}</span></li>@endforeach</ul></div>
        <div class="bg-white shadow rounded p-4"><h2 class="font-bold text-lg mb-2">Certificados por Status</h2><ul>@foreach($certificatesByStatus as $item)<li class="flex justify-between py-1"><span>{{ $item->status }}</span><span>{{ $item->count }}</span></li>@endforeach</ul></div>
    </div>
</div>
@endsection
'@

# 6.12 Search technicians
Set-Content -Path "resources\views\search\technicians.blade.php" -Value @'
@extends('layouts.app')
@section('title', 'Buscar Técnicos')
@section('content')
<div class="max-w-6xl mx-auto px-4 py-8">
    <h1 class="text-3xl font-bold mb-6">Encontrar Técnicos</h1>
    <form method="GET" class="grid md:grid-cols-4 gap-4 mb-8">
        <input type="text" name="city" placeholder="Cidade" class="border p-2 rounded" value="{{ request('city') }}">
        <select name="state" class="border p-2 rounded"><option value="">Estado</option>@foreach($states as $st)<option value="{{ $st }}" @if(request('state')==$st) selected @endif>{{ $st }}</option>@endforeach</select>
        <select name="specialty" class="border p-2 rounded"><option value="">Especialidade</option><option value="solar_energy">Energia Solar</option><option value="cctv">CFTV</option><option value="alarms">Alarmes</option><option value="access_control">Controle de Acesso</option><option value="home_automation">Automação</option></select>
        <button type="submit" class="bg-intelbras-blue text-white p-2 rounded">Filtrar</button>
    </form>
    <div class="grid md:grid-cols-3 gap-6">
        @foreach($technicians as $tech)
            <div class="bg-white shadow rounded p-4">
                <div class="flex items-center gap-3 mb-3">
                    <img src="{{ $tech->avatar ?? 'https://ui-avatars.com/api/?name='.urlencode($tech->name) }}" class="w-12 h-12 rounded-full">
                    <div><a href="{{ route('profile.show', $tech) }}" class="font-bold">{{ $tech->name }}</a><p class="text-sm text-gray-500">{{ $tech->city }}/{{ $tech->state }}</p></div>
                </div>
                <div class="text-sm"><span class="text-yellow-500">★ {{ number_format($tech->getAverageRating(),1) }}</span> | Ranking: {{ $tech->technicianProfile?->ranking_score }}</div>
                @if($tech->technicianProfile?->specialties)
                    <div class="flex flex-wrap gap-1 mt-2">@foreach($tech->technicianProfile->getSpecialtiesList() as $label)<span class="bg-blue-100 text-blue-700 text-xs px-2 py-1 rounded">{{ $label }}</span>@endforeach</div>
                @endif
            </div>
        @endforeach
    </div>
    {{ $technicians->links() }}
</div>
@endsection
'@

Write-Host "`n✅ Todos os arquivos foram criados com sucesso!" -ForegroundColor Cyan
Write-Host "Execute os comandos abaixo para finalizar:"
Write-Host "  php artisan migrate" -ForegroundColor Yellow
Write-Host "  php artisan storage:link" -ForegroundColor Yellow
Write-Host "  php artisan serve" -ForegroundColor Yellow
Write-Host "`nApós o servidor iniciar, acesse: http://127.0.0.1:8000" -ForegroundColor Green