import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'flixora_backend.settings')
django.setup()

from django.contrib.auth.models import User

def create_admin():
    username = 'Flixora'
    email = 'flixora@support.id'
    password = 'Admin123'
    
    if not User.objects.filter(username=username).exists():
        User.objects.create_superuser(username=username, email=email, password=password)
        print(f"✅ Admin user '{username}' created successfully.")
    else:
        user = User.objects.get(username=username)
        user.email = email
        user.set_password(password)
        user.is_superuser = True
        user.is_staff = True
        user.save()
        print(f"🔄 Admin user '{username}' already exists. Updated credentials.")

if __name__ == '__main__':
    create_admin()
