<?php

namespace Tests\Feature;

use Tests\TestCase;
use Illuminate\Foundation\Testing\RefreshDatabase;

class HealthCheckTest extends TestCase
{
    use RefreshDatabase;

    /** @test */
    public function health_check_endpoint_returns_ok()
    {
        $response = $this->get('/health');

        $response->assertStatus(200);
        $response->assertJson([
            'status' => 'healthy'
        ]);
    }

    /** @test */
    public function api_health_check_returns_ok()
    {
        $response = $this->get('/api/health');

        $response->assertStatus(200);
        $response->assertJson([
            'status' => 'OK',
            'message' => 'Laravel API is running'
        ]);
    }

    /** @test */
    public function api_users_endpoint_returns_users()
    {
        $response = $this->get('/api/users');

        $response->assertStatus(200);
        $response->assertJsonStructure([
            'users' => [
                '*' => ['id', 'name', 'email']
            ]
        ]);
    }
}
