<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('product_specialties', function (Blueprint $table) {
            $table->id();
            $table->foreignId('technician_id')->constrained('users')->onDelete('cascade');
            $table->string('product_name');
            $table->string('product_category');
            $table->integer('installations_count')->default(0);
            $table->enum('expertise_level', ['beginner', 'intermediate', 'advanced', 'expert'])->default('beginner');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('product_specialties');
    }
};