import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../widgets/movie_card.dart';

class AllMoviesScreen extends StatelessWidget {
  final List<dynamic> movies;

  AllMoviesScreen({required this.movies});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Semua Film',
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Color(0xFF0F172A),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: movies.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.movie_creation_outlined, size: 80, color: AppColors.textSecondary),
                  SizedBox(height: 16),
                  Text(
                    'Tidak ada film tersedia',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: EdgeInsets.all(16),
              physics: BouncingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.5,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return MovieCard(movie: movie);
              },
            ),
    );
  }
}