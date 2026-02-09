import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/api_service.dart';

class AdminEditMovieScreen extends StatefulWidget {
  final Map<String, dynamic>? movie;

  const AdminEditMovieScreen({Key? key, this.movie}) : super(key: key);

  @override
  _AdminEditMovieScreenState createState() => _AdminEditMovieScreenState();
}

class _AdminEditMovieScreenState extends State<AdminEditMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _durationController;
  late TextEditingController _genreController;
  late TextEditingController _ratingController;
  late TextEditingController _posterUrlController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.movie?['title'] ?? '');
    _descriptionController = TextEditingController(text: widget.movie?['description'] ?? '');
    _durationController = TextEditingController(text: widget.movie?['duration']?.toString() ?? '');
    _genreController = TextEditingController(text: widget.movie?['genre'] ?? '');
    _ratingController = TextEditingController(text: widget.movie?['rating']?.toString() ?? '');
    _posterUrlController = TextEditingController(text: widget.movie?['poster_url'] ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _genreController.dispose();
    _ratingController.dispose();
    _posterUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveMovie() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final movieData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'duration': int.parse(_durationController.text),
        'genre': _genreController.text,
        'rating': double.parse(_ratingController.text),
        'poster_url': _posterUrlController.text,
      };

      Map<String, dynamic> result;
      if (widget.movie != null) {
        result = await ApiService.updateMovie(widget.movie!['id'], movieData);
      } else {
        result = await ApiService.createMovie(movieData);
      }

      setState(() => _isLoading = false);

      if (result['success']) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Save failed'), backgroundColor: AppColors.error)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.movie != null;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Movie' : 'Add New Movie'),
        backgroundColor: AppColors.primaryDark,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_titleController, 'Movie Title', Icons.movie),
              SizedBox(height: 16),
              _buildTextField(_descriptionController, 'Description', Icons.description, maxLines: 3),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField(_durationController, 'Duration (m)', Icons.timer, keyboardType: TextInputType.number)),
                  SizedBox(width: 16),
                  Expanded(child: _buildTextField(_ratingController, 'Rating', Icons.star, keyboardType: TextInputType.number)),
                ],
              ),
              SizedBox(height: 16),
              _buildTextField(_genreController, 'Genre', Icons.category),
              SizedBox(height: 16),
              _buildTextField(_posterUrlController, 'Poster URL', Icons.image),
              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMovie,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(isEditing ? 'UPDATE MOVIE' : 'CREATE MOVIE', 
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, 
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.bgCard,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Cannot be empty';
        return null;
      },
    );
  }
}
