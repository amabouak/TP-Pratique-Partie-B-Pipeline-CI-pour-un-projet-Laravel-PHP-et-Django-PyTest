import pytest
from django.test import Client
from django.urls import reverse
from django.contrib.auth.models import User
from app.models import User as AppUser, Task


@pytest.mark.django_db
class TestDjangoAPI:
    """Test Django API endpoints."""
    
    def setup_method(self):
        """Set up test data."""
        self.client = Client()
        self.test_user = AppUser.objects.create(
            name="Test User",
            email="test@example.com"
        )
    
    def test_health_check_endpoint(self):
        """Test health check endpoint."""
        response = self.client.get('/health/')
        assert response.status_code == 200
        
        data = response.json()
        assert data['status'] == 'healthy'
        assert data['service'] == 'Django API'
        assert 'timestamp' in data
    
    def test_users_api_endpoint(self):
        """Test users API endpoint."""
        # Create additional test users
        AppUser.objects.create(
            name="User 2",
            email="user2@example.com"
        )
        AppUser.objects.create(
            name="User 3",
            email="user3@example.com"
        )
        
        response = self.client.get('/api/users/')
        assert response.status_code == 200
        
        data = response.json()
        assert 'users' in data
        assert len(data['users']) >= 1
        
        # Check first user structure
        user = data['users'][0]
        assert 'id' in user
        assert 'name' in user
        assert 'email' in user
        assert 'created_at' in user
    
    def test_create_user_api_endpoint(self):
        """Test create user API endpoint."""
        data = {
            'name': 'New User',
            'email': 'new@example.com'
        }
        
        response = self.client.post(
            '/api/users/create/',
            data=data,
            content_type='application/json'
        )
        assert response.status_code == 200
        
        response_data = response.json()
        assert response_data['success'] is True
        assert 'user' in response_data
        
        user = response_data['user']
        assert user['name'] == 'New User'
        assert user['email'] == 'new@example.com'
        assert 'id' in user
        assert 'created_at' in user
    
    def test_create_user_api_invalid_data(self):
        """Test create user API with invalid data."""
        # Missing required fields
        response = self.client.post(
            '/api/users/create/',
            data={'name': 'Test User'},  # Missing email
            content_type='application/json'
        )
        assert response.status_code == 400
        
        response_data = response.json()
        assert response_data['success'] is False
        assert 'error' in response_data
    
    def test_home_page(self):
        """Test home page renders correctly."""
        response = self.client.get('/')
        assert response.status_code == 200
        assert 'title' in response.context
        assert response.context['title'] == 'Welcome to Django'


@pytest.mark.django_db
class TestModels:
    """Test Django models."""
    
    def test_user_model(self):
        """Test User model creation and properties."""
        user = AppUser.objects.create(
            name="Test User",
            email="test@example.com"
        )
        
        assert user.name == "Test User"
        assert user.email == "test@example.com"
        assert user.id is not None
        assert user.created_at is not None
        assert user.updated_at is not None
        
        # Test string representation
        assert str(user) == "Test User"
    
    def test_task_model(self):
        """Test Task model creation and relationships."""
        user = AppUser.objects.create(
            name="Test User",
            email="test@example.com"
        )
        
        task = Task.objects.create(
            title="Test Task",
            description="Test Description",
            user=user
        )
        
        assert task.title == "Test Task"
        assert task.description == "Test Description"
        assert task.completed is False
        assert task.user == user
        assert str(task) == "Test Task"
    
    def test_user_task_relationship(self):
        """Test relationship between User and Task."""
        user = AppUser.objects.create(
            name="Test User",
            email="test@example.com"
        )
        
        # Create multiple tasks for the user
        task1 = Task.objects.create(
            title="Task 1",
            user=user
        )
        task2 = Task.objects.create(
            title="Task 2",
            completed=True,
            user=user
        )
        
        # Test reverse relationship
        assert user.tasks.count() == 2
        assert task1 in user.tasks.all()
        assert task2 in user.tasks.all()
        
        # Test query filtering
        completed_tasks = user.tasks.filter(completed=True)
        assert completed_tasks.count() == 1
        assert completed_tasks.first() == task2


@pytest.mark.django_db
class TestIntegration:
    """Integration tests for the full application."""
    
    def test_full_user_workflow(self):
        """Test complete user creation and task management workflow."""
        client = Client()
        
        # 1. Create a user via API
        user_data = {
            'name': 'Integration Test User',
            'email': 'integration@example.com'
        }
        
        response = client.post(
            '/api/users/create/',
            data=user_data,
            content_type='application/json'
        )
        assert response.status_code == 200
        assert response.json()['success'] is True
        
        # 2. Retrieve users via API
        response = client.get('/api/users/')
        assert response.status_code == 200
        users = response.json()['users']
        
        # Find our created user
        created_user = next(
            (u for u in users if u['email'] == 'integration@example.com'),
            None
        )
        assert created_user is not None
        assert created_user['name'] == 'Integration Test User'
        
        # 3. Check home page still works
        response = client.get('/')
        assert response.status_code == 200
        
        # 4. Health check still works
        response = client.get('/health/')
        assert response.status_code == 200
        assert response.json()['status'] == 'healthy'

