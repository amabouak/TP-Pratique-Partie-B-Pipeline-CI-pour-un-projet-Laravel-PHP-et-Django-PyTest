<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title ?? 'Laravel' }}</title>
</head>
<body>
    <h1>{{ $message ?? 'Welcome to Laravel!' }}</h1>
    <p>This page was rendered at: {{ $timestamp ?? now() }}</p>
    <p><a href="{{ url('/health') }}">Health Check</a> | <a href="{{ url('/about') }}">About</a></p>
</body>
</html>

