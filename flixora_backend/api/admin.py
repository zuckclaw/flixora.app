from django.contrib import admin
from .models import Movie, Cinema, Schedule, Booking  # HAPUS Profile

@admin.register(Movie)
class MovieAdmin(admin.ModelAdmin):
    list_display = ['title', 'genre', 'duration', 'rating', 'created_at']
    search_fields = ['title', 'genre']

@admin.register(Cinema)
class CinemaAdmin(admin.ModelAdmin):
    list_display = ['name', 'city', 'location', 'total_seats', 'contact_phone']
    search_fields = ['name', 'city']

@admin.register(Schedule)
class ScheduleAdmin(admin.ModelAdmin):
    list_display = ['movie', 'cinema', 'show_time', 'price', 'available_seats']
    list_filter = ['show_time']

@admin.register(Booking)
class BookingAdmin(admin.ModelAdmin):
    list_display = ['booking_code', 'user', 'schedule', 'seats', 'total_price', 'status']
    search_fields = ['booking_code', 'user__username']