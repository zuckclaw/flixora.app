import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'flixora_backend.settings')
import django
django.setup()

from api.models import Movie, Cinema, Schedule
from datetime import datetime, timedelta
import random

# Add sample movies
movies_data = [
    {'title': 'Avatar 2', 'genre': 'SCIFI', 'duration': 192},
    {'title': 'Spider-Man', 'genre': 'ACTION', 'duration': 148},
    {'title': 'Fast X', 'genre': 'ACTION', 'duration': 141},
    {'title': 'The Nun 2', 'genre': 'HORROR', 'duration': 110},
    {'title': 'Barbie', 'genre': 'COMEDY', 'duration': 114},
]

for data in movies_data:
    Movie.objects.get_or_create(
        title=data['title'],
        defaults={
            'description': f'Description for {data["title"]}',
            'genre': data['genre'],
            'duration': data['duration'],
            'rating': round(random.uniform(6.5, 8.5), 1),
            'poster_url': f'https://via.placeholder.com/300x450?text={data["title"]}'
        }
    )
    print(f'Added: {data["title"]}')

# Add sample cinemas
cinemas_data = [
    {'name': 'Flixora GI', 'city': 'Jakarta'},
    {'name': 'Flixora TP', 'city': 'Surabaya'},
    {'name': 'Flixora PVJ', 'city': 'Bandung'},
]

for data in cinemas_data:
    Cinema.objects.get_or_create(
        name=data['name'],
        defaults={
            'location': f'{data["name"]} Location',
            'city': data['city'],
            'rows': 10,
            'cols': 15
        }
    )
    print(f'Added: {data["name"]}')

# Add sample schedules
print("Creating schedules...")
from django.utils import timezone
import datetime

# Clear existing schedules to prevent duplicates/legacy data
Schedule.objects.all().delete()
print("Cleared old schedules.")

movies = Movie.objects.all()
cinemas = Cinema.objects.all()

today = timezone.localtime(timezone.now()).date() # Get local date
for i in range(7):
    date = today + timedelta(days=i)
    for cinema in cinemas:
        for movie in movies:
            # Showtimes at 13:00 (Siang), 16:00 (Sore), 19:00 (Malam)
            for hour in [13, 16, 19]:
                # Construct datetime in local timezone
                dt_unaware = datetime.datetime.combine(date, datetime.time(hour, 0))
                show_time = timezone.make_aware(dt_unaware)
                
                schedule, created = Schedule.objects.get_or_create(
                    cinema=cinema,
                    movie=movie,
                    show_time=show_time,
                    defaults={
                        'price': 50000,
                        'available_seats': cinema.total_seats
                    }
                )
                if created:
                    print(f"  + Schedule: {movie.title} @ {cinema.name} [{show_time}]")

print('Sample data added!')