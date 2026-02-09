import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/api_service.dart';
import 'admin_edit_movie_screen.dart';

class AdminMoviesScreen extends StatefulWidget {
  @override
  _AdminMoviesScreenState createState() => _AdminMoviesScreenState();
}

class _AdminMoviesScreenState extends State<AdminMoviesScreen> {
  List<dynamic> _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMovies();
  }

  Future<void> _fetchMovies() async {
    setState(() => _isLoading = true);
    final movies = await ApiService.getMovies();
    setState(() {
      _movies = movies;
      _isLoading = false;
    });
  }

  Future<void> _deleteMovie(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: Text('Delete Movie?', style: TextStyle(color: Colors.white)),
        content: Text('This action cannot be undone.', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('CANCEL')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: Text('DELETE', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await ApiService.deleteMovie(id);
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Movie deleted')));
        _fetchMovies();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Delete failed')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text('Manage Movies'),
        backgroundColor: AppColors.primaryDark,
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => AdminEditMovieScreen())
              );
              if (result == true) _fetchMovies();
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : RefreshIndicator(
              onRefresh: _fetchMovies,
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: _movies.length,
                itemBuilder: (context, index) {
                  final movie = _movies[index];
                  return _buildMovieTile(movie);
                },
              ),
            ),
    );
  }

  Widget _buildMovieTile(dynamic movie) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            movie['poster_url'] ?? '',
            width: 50,
            height: 70,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 50, height: 70, color: AppColors.bgCardLight, 
              child: Icon(Icons.movie, color: AppColors.textSecondary)
            ),
          ),
        ),
        title: Text(movie['title'] ?? '', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('${movie['genre']} • ${movie['duration']}m', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: AppColors.accentCyan, size: 20),
              onPressed: () async {
                final result = await Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => AdminEditMovieScreen(movie: movie))
                );
                if (result == true) _fetchMovies();
              },
            ),
            IconButton(
              icon: Icon(Icons.delete, color: AppColors.error, size: 20),
              onPressed: () => _deleteMovie(movie['id']),
            ),
          ],
        ),
      ),
    );
  }
}
