from django.shortcuts import render
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods
import json
import datetime


def home(request):
    """Home page view."""
    return render(request, 'home.html', {
        'title': 'Welcome to Django',
        'message': 'This is a Django application for CI/CD pipeline testing'
    })


@csrf_exempt
@require_http_methods(["GET"])
def health_check_api(request):
    """Health check API endpoint."""
    return JsonResponse({
        'status': 'healthy',
        'service': 'Django API',
        'version': '1.0.0',
        'timestamp': str(datetime.datetime.now())
    })


@csrf_exempt
@require_http_methods(["GET"])
def users_api(request):
    """Users API endpoint."""
    from .models import User
    users = User.objects.all()[:10]
    user_list = [
        {
            'id': user.id,
            'name': user.name,
            'email': user.email,
            'created_at': user.created_at.isoformat()
        }
        for user in users
    ]
    return JsonResponse({'users': user_list})


@csrf_exempt
@require_http_methods(["POST"])
def create_user_api(request):
    """Create user API endpoint."""
    try:
        data = json.loads(request.body)
        from .models import User
        user = User.objects.create(
            name=data['name'],
            email=data['email']
        )
        return JsonResponse({
            'success': True,
            'user': {
                'id': user.id,
                'name': user.name,
                'email': user.email,
                'created_at': user.created_at.isoformat()
            }
        })
    except Exception as e:
        return JsonResponse({
            'success': False,
            'error': str(e)
        }, status=400)

