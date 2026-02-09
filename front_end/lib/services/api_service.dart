import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // CONFIGURATION
  // Use http://10.0.2.2:8000 for Android Emulator
  // Use http://127.0.0.1:8000 for iOS Simulator
  // Use http://YOUR_PC_IP:8000 for Real Device
  static const String baseUrl = 'http://10.0.2.2:8000/api'; 

  // ============ AUTH ============
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', data['token'] ?? '');
          await prefs.setString('username', username);
          await prefs.setInt('user_id', data['user_id'] ?? 0);
          await prefs.setBool('is_staff', data['is_staff'] ?? false);
          
          return {
            'success': true, 
            'message': 'Login berhasil',
            'is_staff': data['is_staff'] ?? false
          };
        }
      }
      return {'success': false, 'message': 'Username atau password salah'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  static Future<Map<String, dynamic>> register(
    String username, String email, String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {'success': true, 'message': 'Registrasi berhasil'};
        } else {
          return {'success': false, 'message': data['error'] ?? 'Registrasi gagal'};
        }
      }
      return {'success': false, 'message': 'Registrasi gagal'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }
  // ============ USER ============
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print('Error get profile: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> updateProfile(String username) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/auth/profile/update/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
        body: jsonEncode({'username': username}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'success': false, 'error': 'Failed to update'};
    } catch (e) {
      return {'success': false, 'error': '$e'};
    }
  }

  // ============ MOVIES ============
  static Future<List<dynamic>> getMovies() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/movies/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) return decoded;
        if (decoded is Map && decoded.containsKey('results')) return decoded['results'];
      }
      return [];
    } catch (e) {
      print('Error get movies: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> createMovie(Map<String, dynamic> movieData) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/movies/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
        body: jsonEncode(movieData),
      );

      if (response.statusCode == 201) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to create movie: ${response.body}'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateMovie(int id, Map<String, dynamic> movieData) async {
    try {
      final token = await _getToken();
      final response = await http.put(
        Uri.parse('$baseUrl/movies/$id/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
        body: jsonEncode(movieData),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Failed to update movie: ${response.body}'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteMovie(int id) async {
    try {
      final token = await _getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl/movies/$id/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 204) {
        return {'success': true};
      }
      return {'success': false, 'message': 'Failed to delete movie'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  // ============ SCHEDULES & SEATS ============
  
  // NEW: Get showtimes for specific movie grouped by date
  static Future<Map<String, dynamic>> getMovieShowtimes(int movieId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/movies/$movieId/showtimes/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print('Error get showtimes: $e');
      return {};
    }
  }

  // NEW: Get seat layout and status
  static Future<Map<String, dynamic>> getScheduleSeats(int scheduleId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/schedules/$scheduleId/seats/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print('Error get seats: $e');
      return {};
    }
  }

  // ============ CINEMAS ============
  static Future<List<dynamic>> getCinemas() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/cinemas/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Error get cinemas: $e');
      return [];
    }
  }
  
  // Deprecated usage but kept for compatibility if needed elsewhere
  static Future<List<dynamic>> getSchedules() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/schedules/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      return [];
    }
  }

  // ============ BOOKINGS ============
  static Future<Map<String, dynamic>> createBooking(
      int scheduleId, List<String> seatNumbers, int totalPrice) async {
    try {
      final token = await _getToken();
      
      final body = {
        'schedule_id': scheduleId,
        'seat_numbers': seatNumbers.join(','), // "A1,A2"
        'total_price': totalPrice,
      };
      
      print('Creating booking: $body');

      final response = await http.post(
        Uri.parse('$baseUrl/bookings/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
        body: jsonEncode(body),
      );
      
      print('Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Booking failed'};
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<List<dynamic>> getBookings() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/bookings/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) return decoded;
        if (decoded is Map && decoded.containsKey('results')) {
          return decoded['results'];
        }
      }
      return [];
    } catch (e) {
      print('Error get bookings: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> confirmBooking(int bookingId) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/bookings/$bookingId/confirm/'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'success': false, 'error': 'Failed to confirm booking'};
    } catch (e) {
      return {'success': false, 'error': '$e'};
    }
  }

  // ============ HELPER ============
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
    await prefs.remove('user_id');
    await prefs.remove('is_staff');
  }
}