<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('technician_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('company_name')->nullable();
            $table->string('cnpj', 18)->nullable();
            $table->integer('experience_years')->default(0);
            $table->json('specialties')->nullable();
            $table->integer('ranking_score')->default(0);
            $table->boolean('is_verified')->default(false);
            $table->boolean('is_premium')->default(false);
            $table->integer('service_radius')->default(50);
            $table->integer('total_installations')->default(0);
            $table->integer('total_projects')->default(0);
            $table->decimal('average_rating', 3, 2)->default(0.00);
            $table->json('service_areas')->nullable();
            $table->json('business_hours')->nullable();
            $table->boolean('accepts_emergency')->default(false);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('technician_profiles');
    }
};