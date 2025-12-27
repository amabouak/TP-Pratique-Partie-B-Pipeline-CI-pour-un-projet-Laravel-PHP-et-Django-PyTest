<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title ?? 'About' }}</title>
</head>
<body>
    <h1>{{ $title ?? 'About' }}</h1>
    <p>{{ $description ?? 'This is the about page' }}</p>
    <p>This Laravel application demonstrates a complete CI/CD pipeline with:</p>
    <ul>
        <li>Automated testing with PHPUnit</li>
        <li>Code quality checks</li>
        <li>Security scanning</li>
        <li>Deployment automation</li>
    </ul>
    <p><a href="{{ url('/') }}">Home</a> | <a href="{{ url('/health') }}">Health Check</a></p>
</body>
</html>

