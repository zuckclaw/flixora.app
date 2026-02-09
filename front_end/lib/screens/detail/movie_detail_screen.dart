import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/api_service.dart';
import '../booking/seat_selection_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final Map<String, dynamic> movie;

  const MovieDetailScreen({Key? key, required this.movie}) : super(key: key);

  @override
  _MovieDetailScreenState createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  Map<String, dynamic> _schedules = {}; // Changed to Map
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();
  int? _selectedScheduleId;
  Map<String, dynamic>? _selectedSchedule;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final groupedSchedules = await ApiService.getMovieShowtimes(widget.movie['id']);
    
    setState(() {
      _schedules = groupedSchedules;
      _isLoading = false;
    });
  }

  List<dynamic> _getFilteredSchedules() {
    // Format date to YYYY-MM-DD
    final dateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    
    if (_schedules.containsKey(dateStr)) {
      return _schedules[dateStr] as List<dynamic>;
    }
    return [];
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // Background Image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 400,
            child: ShaderMask(
              shaderCallback: (rect) {
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black, Colors.transparent, AppColors.bgDark],
                  stops: [0.0, 0.5, 1.0],
                ).createShader(rect);
              },
              blendMode: BlendMode.dstOut,
              child: widget.movie['poster_url'] != null
                  ? Image.network(
                      widget.movie['poster_url'],
                      fit: BoxFit.cover,
                    )
                  : Container(color: AppColors.bgCard),
            ),
          ),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
                IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 200), // Push content down
                        
                        // Title & Rating
                        Text(
                          widget.movie['title'] ?? 'Unknown Title',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 4),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.warning,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                'IMDb ${widget.movie['rating'] ?? 'N/A'}',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              widget.movie['genre'] ?? 'Genre',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.circle, size: 5, color: AppColors.textSecondary),
                            SizedBox(width: 10),
                            Text(
                              '${widget.movie['duration'] ?? 120} min', 
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: 24),
                        
                        // Description
                        Text(
                          'Storyline',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          widget.movie['description'] ?? 'No description available for this movie.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        
                        SizedBox(height: 30),
                        
                        // Date Selection
                        Text(
                          'Select Date',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        SizedBox(
                          height: 80,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 14,
                            separatorBuilder: (context, index) => SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final date = DateTime.now().add(Duration(days: index));
                              // Simple date comparison: check if year, month, day matches selected
                              final isSelected = _selectedDate.year == date.year &&
                                  _selectedDate.month == date.month &&
                                  _selectedDate.day == date.day;

                              final dayName = _getDayName(date.weekday);
                              final dayNum = date.day.toString();

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedDate = date;
                                    _selectedScheduleId = null; // Reset selection on date change
                                  });
                                },
                                child: Container(
                                  width: 60,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primaryBlue : AppColors.bgCardLight,
                                    borderRadius: BorderRadius.circular(12),
                                    border: isSelected ? Border.all(color: AppColors.accentCyan, width: 2) : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        dayName,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white70 : AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        dayNum,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : AppColors.textPrimary,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        SizedBox(height: 30),
                        
                        // Schedules
                        Text(
                          'Showtimes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 16),
                        _isLoading
                          ? Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                          : _getFilteredSchedules().isEmpty
                              ? Container(
                                  padding: EdgeInsets.all(20),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.bgCard,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.bgCardLight),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'No schedules available for this date.',
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ),
                                  ),
                                )
                              : Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: _getFilteredSchedules().map((schedule) {
                                    final isSelected = _selectedScheduleId == schedule['id'];
                                    final timeString = schedule['time'] ?? 'N/A';
                                    
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedScheduleId = schedule['id'];
                                          _selectedSchedule = schedule;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: isSelected ? AppColors.primaryBlue : AppColors.bgCard,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isSelected ? AppColors.accentCyan : AppColors.bgCardLight,
                                          ),
                                          boxShadow: isSelected
                                              ? [BoxShadow(color: AppColors.primaryBlue.withOpacity(0.4), blurRadius: 8)]
                                              : [],
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              timeString,
                                              style: TextStyle(
                                                color: isSelected ? Colors.white : AppColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              'IDR ${schedule['price']}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: isSelected ? Colors.white70 : AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                
                        SizedBox(height: 100), // Bottom padding
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Book Button Sticky Bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _selectedScheduleId != null
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SeatSelectionScreen(
                              movie: widget.movie,
                              schedule: _selectedSchedule!,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  disabledBackgroundColor: AppColors.bgCardLight,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'SELECT SEATS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _selectedScheduleId != null ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
