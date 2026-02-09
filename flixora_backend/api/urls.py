from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r'movies', views.MovieViewSet, basename='movie')
router.register(r'cinemas', views.CinemaViewSet, basename='cinema')
router.register(r'schedules', views.ScheduleViewSet, basename='schedule')
router.register(r'bookings', views.BookingViewSet, basename='booking')

urlpatterns = [
    # Authentication
    path('auth/register/', views.register, name='register'),
    path('auth/login/', views.login, name='login'),
    path('auth/profile/', views.get_profile, name='profile'),
    path('auth/profile/update/', views.update_profile, name='update_profile'),
    
    # Public endpoints
    path('movies/<int:movie_id>/showtimes/', views.get_movie_showtimes, name='movie_showtimes'),
    path('schedules/<int:schedule_id>/seats/', views.get_schedule_seats, name='schedule_seats'),
    
    # Admin
    path('admin/dashboard/', views.admin_dashboard, name='admin_dashboard'),
    
    # Include router URLs
    path('', include(router.urls)),
]