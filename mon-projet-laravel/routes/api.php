<?php

use Illuminate\Http\Request;

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// API Routes pour les tests
Route::get('/health', function () {
    return response()->json(['status' => 'OK', 'message' => 'Laravel API is running']);
});

Route::get('/api/users', function () {
    return response()->json([
        'users' => [
            ['id' => 1, 'name' => 'John Doe', 'email' => 'john@example.com'],
            ['id' => 2, 'name' => 'Jane Smith', 'email' => 'jane@example.com']
        ]
    ]);
});
