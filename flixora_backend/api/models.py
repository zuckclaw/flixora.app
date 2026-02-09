from django.db import models
from django.contrib.auth.models import User

class Movie(models.Model):
    title = models.CharField(max_length=200)
    description = models.TextField()
    duration = models.IntegerField()
    genre = models.CharField(max_length=100)
    rating = models.FloatField(default=0)
    poster_url = models.URLField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return self.title

class Cinema(models.Model):
    name = models.CharField(max_length=200)
    location = models.CharField(max_length=300)
    city = models.CharField(max_length=100)
    total_seats = models.IntegerField(default=100)
    rows = models.IntegerField(default=10) # Added
    cols = models.IntegerField(default=10) # Added
    contact_phone = models.CharField(max_length=20, default="081234567890")
    created_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"{self.name} - {self.city}"

class Schedule(models.Model):
    movie = models.ForeignKey(Movie, on_delete=models.CASCADE)
    cinema = models.ForeignKey(Cinema, on_delete=models.CASCADE)
    show_time = models.DateTimeField()
    price = models.IntegerField(default=50000)
    available_seats = models.IntegerField(default=100)
    created_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"{self.movie.title} at {self.cinema.name}"

class Booking(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('confirmed', 'Confirmed'),
        ('cancelled', 'Cancelled'),
    ]
    
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    schedule = models.ForeignKey(Schedule, on_delete=models.CASCADE)
    seats = models.IntegerField(default=1)
    seat_numbers = models.CharField(max_length=200, default="") # Added
    total_price = models.IntegerField(default=0)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    booking_code = models.CharField(max_length=20, unique=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"Booking #{self.booking_code}"
    
    def save(self, *args, **kwargs):
        if not self.booking_code:
            import uuid
            self.booking_code = str(uuid.uuid4())[:8].upper()
        super().save(*args, **kwargs)