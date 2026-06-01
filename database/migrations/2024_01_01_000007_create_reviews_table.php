<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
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

    public function down()
    {
        Schema::dropIfExists('reviews');
    }
};