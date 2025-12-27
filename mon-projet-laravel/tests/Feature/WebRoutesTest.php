<?php

namespace Tests\Feature;

use Tests\TestCase;
use Illuminate\Foundation\Testing\RefreshDatabase;

class WebRoutesTest extends TestCase
{
    use RefreshDatabase;

    /** @test */
    public function home_page_returns_welcome_view()
    {
        $response = $this->get('/');

        $response->assertStatus(200);
        $response->assertViewIs('welcome');
        $response->assertViewHas('message');
    }

    /** @test */
    public function about_page_returns_about_view()
    {
        $response = $this->get('/about');

        $response->assertStatus(200);
        $response->assertViewIs('about');
        $response->assertViewHas('title');
        $response->assertViewHas('description');
    }

    /** @test */
    public function console_commands_work()
    {
        $this->artisan('test:ci')
            ->expectsOutput('CI test command executed successfully!')
            ->assertExitCode(0);
    }
}
