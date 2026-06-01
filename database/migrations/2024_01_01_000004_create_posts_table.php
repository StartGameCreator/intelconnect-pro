<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::create('posts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->text('description');
            $table->enum('media_type', ['image', 'video', 'carousel', 'none'])->default('none');
            $table->json('media_urls')->nullable();
            $table->json('products_used')->nullable();
            $table->string('project_category')->nullable();
            $table->string('client_name')->nullable();
            $table->integer('execution_time')->nullable();
            $table->decimal('project_value', 10, 2)->nullable();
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

    public function down()
    {
        Schema::dropIfExists('posts');
    }
};