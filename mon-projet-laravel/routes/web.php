<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "web" middleware group. Make something great!
|
*/

Route::get('/', function () {
    return view('welcome', [
        'message' => 'Welcome to Laravel!',
        'timestamp' => now()
    ]);
});

Route::get('/about', function () {
    return view('about', [
        'title' => 'About Us',
        'description' => 'This is a Laravel application for CI/CD pipeline testing'
    ]);
});

// Health check route
Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'timestamp' => now(),
        'environment' => app()->environment()
    ]);
});
