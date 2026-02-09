from rest_framework import viewsets
from rest_framework.decorators import api_view, action, permission_classes
from rest_framework.response import Response
from rest_framework.permissions import AllowAny, IsAuthenticated
from django.contrib.auth.models import User
from django.contrib.auth import authenticate
from .models import Movie, Cinema, Schedule, Booking  # HAPUS Profile
from .serializers import *
from django.utils import timezone
from datetime import datetime, time, timedelta

# ===== PUBLIC VIEWS =====
class MovieViewSet(viewsets.ModelViewSet):
    queryset = Movie.objects.all()
    serializer_class = MovieSerializer
    permission_classes = [AllowAny]

    def perform_create(self, serializer):
        # Save the movie first
        movie = serializer.save()
        
        # Get target cinema (default to the first one available)
        cinema = Cinema.objects.first()
        if not cinema:
            # Fallback/Safety: Create a default cinema if none exists
            cinema = Cinema.objects.create(
                name="Flixora GCI",
                location="Main Mall 3rd Floor",
                city="Jakarta",
                total_seats=100,
                rows=10,
                cols=10
            )

        # Generate schedules for the next 14 days
        start_date = timezone.now().date()
        
        show_times = [
            time(13, 0), # Siang
            time(16, 0), # Sore
            time(19, 0), # Malam
        ]

        schedules_to_create = []
        for i in range(14):
            current_date = start_date + timedelta(days=i)
            for t in show_times:
                # Combine date and time, make it timezone aware
                dt = datetime.combine(current_date, t)
                dt_aware = timezone.make_aware(dt)
                
                schedules_to_create.append(
                    Schedule(
                        movie=movie,
                        cinema=cinema,
                        show_time=dt_aware,
                        price=50000,
                        available_seats=cinema.total_seats
                    )
                )
        
        # Bulk create for efficiency
        Schedule.objects.bulk_create(schedules_to_create)
        print(f"📅 Auto-scheduled movie '{movie.title}' for 14 days (42 showtimes)")

class CinemaViewSet(viewsets.ModelViewSet):
    queryset = Cinema.objects.all()
    serializer_class = CinemaSerializer
    permission_classes = [AllowAny]

class ScheduleViewSet(viewsets.ModelViewSet):
    queryset = Schedule.objects.all()
    serializer_class = ScheduleSerializer
    permission_classes = [AllowAny]

class BookingViewSet(viewsets.ModelViewSet):
    queryset = Booking.objects.all()
    serializer_class = BookingSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        # Handle schema generation and unauthenticated users
        if getattr(self, 'swagger_fake_view', False) or not self.request.user.is_authenticated:
            return Booking.objects.none()
            
        # User only sees their own bookings, staff sees all
        if self.request.user.is_staff:
            return Booking.objects.all().order_by('-created_at')
        return Booking.objects.filter(user=self.request.user).order_by('-created_at')
    
    def create(self, request, *args, **kwargs):
        schedule_id = request.data.get('schedule_id')
        seat_numbers = request.data.get('seat_numbers') # "A1,A2"
        
        try:
            schedule = Schedule.objects.get(id=schedule_id)
        except Schedule.DoesNotExist:
            return Response({'error': 'Schedule not found'}, status=404)
            
        seats_list = seat_numbers.split(',')
        total_price = schedule.price * len(seats_list)
        
        # Create booking
        booking = Booking.objects.create(
            user=request.user,
            schedule=schedule,
            seats=len(seats_list),
            seat_numbers=seat_numbers,
            total_price=total_price,
            status='pending' 
        )
        
        # Update available seats in schedule (simplified)
        schedule.available_seats -= len(seats_list)
        schedule.save()
        
        serializer = self.get_serializer(booking)
        return Response(serializer.data)

    @action(detail=True, methods=['post'], permission_classes=[IsAuthenticated])
    def confirm(self, request, pk=None):
        if not request.user.is_staff:
            return Response({'error': 'Only staff can confirm bookings'}, status=403)
            
        try:
            booking = Booking.objects.get(pk=pk)
            booking.status = 'confirmed'
            booking.save()
            return Response({'success': True, 'status': 'confirmed'})
        except Booking.DoesNotExist:
            return Response({'error': 'Booking not found'}, status=404)


@api_view(['GET'])
@permission_classes([AllowAny])
def get_movie_showtimes(request, movie_id):
    try:
        movie = Movie.objects.get(pk=movie_id)
    except Movie.DoesNotExist:
        return Response({'error': 'Movie not found'}, status=404)
        
    # Get schedules for this movie, organized by date
    schedules = Schedule.objects.filter(movie=movie, show_time__gte=timezone.now()).order_by('show_time')
    
    # Group by date
    grouped = {}
    # Track used labels per date to prevent duplicates (e.g. same time different cinema)
    seen_labels = {} 

    for schedule in schedules:
        date_str = schedule.show_time.strftime('%Y-%m-%d')
        if date_str not in grouped:
            grouped[date_str] = []
            seen_labels[date_str] = set()
        
        # Map time to label
        local_time = timezone.localtime(schedule.show_time)
        hour = local_time.hour
        time_label = ""
        if 11 <= hour < 15:
            time_label = "Siang"
        elif 15 <= hour < 18:
            time_label = "Sore"
        elif 18 <= hour < 24:
            time_label = "Malam"
        else:
            time_label = local_time.strftime('%H:%M')

        if time_label not in seen_labels[date_str]:
            seen_labels[date_str].add(time_label)
            
            # Show time is already in UTC, convert to local for display/ordering check if needed
            # But we used the hour from local_time for labeling
            
            grouped[date_str].append({
                'id': schedule.id,
                'cinema_name': schedule.cinema.name,
                'time': time_label,
                'price': schedule.price,
                'currency': 'IDR'
            })
        
    return Response(grouped)

@api_view(['GET'])
@permission_classes([AllowAny])
def get_schedule_seats(request, schedule_id):
    try:
        schedule = Schedule.objects.get(pk=schedule_id)
    except Schedule.DoesNotExist:
        return Response({'error': 'Schedule not found'}, status=404)

    # Get all bookings for this schedule
    bookings = Booking.objects.filter(schedule=schedule, status='confirmed')
    
    booked_seats = []
    for booking in bookings:
        if booking.seat_numbers:
            booked_seats.extend(booking.seat_numbers.split(','))
            
    return Response({
        'total_seats': schedule.cinema.total_seats,
        'rows': schedule.cinema.rows,
        'cols': schedule.cinema.cols,
        'booked_seats': booked_seats,
        'price': schedule.price
    })

@api_view(['POST'])
@permission_classes([AllowAny])
def login(request):
    try:
        username = request.data.get('username')
        password = request.data.get('password')
        
        print(f"🔑 Login attempt: username={username}, password={password}")
        
        # Cek dulu apakah user exists
        try:
            user = User.objects.get(username=username)
            print(f"✅ User found: {user.username}")
        except User.DoesNotExist:
            print("❌ User not found")
            return Response({
                'success': False, 
                'error': 'User tidak ditemukan'
            }, status=401)
        
        # Authenticate
        user = authenticate(username=username, password=password)
        print(f"🔐 Authenticate result: {user}")
        
        if user is not None:
            # Generate atau get token
            from rest_framework.authtoken.models import Token
            token, created = Token.objects.get_or_create(user=user)
            
            print(f"🎉 Login successful, token: {token.key}")
            
            return Response({
                'success': True,
                'token': token.key,
                'user_id': user.id,
                'username': user.username,
                'email': user.email,
                'is_staff': user.is_staff
            })
        else:
            print("❌ Authentication failed")
            return Response({
                'success': False, 
                'error': 'Password salah'
            }, status=401)
            
    except Exception as e:
        print(f"🔥 Login error: {str(e)}")
        return Response({
            'success': False,
            'error': f'Server error: {str(e)}'
        }, status=500)

@api_view(['POST'])
@permission_classes([AllowAny])
def register(request):
    username = request.data.get('username')
    password = request.data.get('password')
    email = request.data.get('email', '')
    
    if User.objects.filter(username=username).exists():
        return Response({'success': False, 'error': 'Username exists'})
    
    user = User.objects.create_user(username=username, password=password, email=email)
    return Response({'success': True, 'user_id': user.id})

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_profile(request):
    user = request.user
    return Response({
        'id': user.id,
        'username': user.username,
        'email': user.email,
    })

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def update_profile(request):
    user = request.user
    new_username = request.data.get('username')
    
    if not new_username:
        return Response({'success': False, 'error': 'Username cannot be empty'}, status=400)
    
    # Check if username is taken by another user
    if User.objects.filter(username=new_username).exclude(id=user.id).exists():
        return Response({'success': False, 'error': 'Username already taken'}, status=400)
        
    user.username = new_username
    user.save()
    
    return Response({
        'success': True,
        'username': user.username
    })


@api_view(['GET'])
def admin_dashboard(request):
    # Retrieve some stats or just return OK for now
    movie_count = Movie.objects.count()
    cinema_count = Cinema.objects.count()
    return Response({
        'movie_count': movie_count,
        'cinema_count': cinema_count
    })