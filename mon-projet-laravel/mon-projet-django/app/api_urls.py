from django.urls import path
from . import views

urlpatterns = [
    path('health/', views.health_check_api, name='health_check'),
    path('users/', views.users_api, name='users'),
    path('users/create/', views.create_user_api, name='create_user'),
]

