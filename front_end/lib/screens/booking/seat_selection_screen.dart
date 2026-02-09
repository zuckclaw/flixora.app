import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/api_service.dart';
import 'order_confirmation_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> movie;
  final Map<String, dynamic> schedule;

  const SeatSelectionScreen({
    Key? key,
    required this.movie,
    required this.schedule,
  }) : super(key: key);

  @override
  _SeatSelectionScreenState createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  List<String> _reservedSeats = [];
  final List<String> _selectedSeats = [];
  bool _isProcessing = false;
  bool _isLoading = true;
  int _rows = 10;
  int _cols = 10;

  @override
  void initState() {
    super.initState();
    _loadReservedSeats();
  }

  Future<void> _loadReservedSeats() async {
    final scheduleId = widget.schedule['id'];
    final data = await ApiService.getScheduleSeats(scheduleId);
    
    if (mounted) {
      setState(() {
        if (data.isNotEmpty) {
          _rows = data['rows'] ?? 10;
          _cols = data['cols'] ?? 10;
          _reservedSeats = List<String>.from(data['booked_seats'] ?? []);
        }
        _isLoading = false;
      });
    }
  }

  void _toggleSeat(String seatId) {
    setState(() {
      if (_selectedSeats.contains(seatId)) {
        _selectedSeats.remove(seatId);
      } else {
        _selectedSeats.add(seatId);
      }
    });
  }

  void _navigateToConfirmation() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(
          movie: widget.movie,
          schedule: widget.schedule,
          selectedSeats: _selectedSeats,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.schedule['price'] as int;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.movie['title'] ?? 'Select Seats',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Screen Visual
          Container(
            height: 40,
            margin: EdgeInsets.symmetric(vertical: 20),
            alignment: Alignment.topCenter,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  height: 40,
                  width: 300,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.accentCyan.withOpacity(0.3), Colors.transparent],
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.elliptical(300, 60)),
                  ),
                ),
                Text('SCREEN', style: TextStyle(color: AppColors.textSecondary, letterSpacing: 4)),
              ],
            ),
          ),

          // Zoomable Grid
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                : InteractiveViewer(
                    constrained: false, // Allow child to be larger than screen
                    boundaryMargin: EdgeInsets.all(20),
                    minScale: 0.5,
                    maxScale: 3.0,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildSeatGrid(),
                          SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
          ),
          
          _buildLegend(),
          SizedBox(height: 10),

          // Checkout Panel
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Seat: ${_selectedSeats.length > 5 ? '${_selectedSeats.length} Selected' : _selectedSeats.join(', ')}',
                        style: TextStyle(color: AppColors.textLight, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'IDR ${_selectedSeats.length * price}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedSeats.isNotEmpty && !_isProcessing
                        ? _navigateToConfirmation
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      disabledBackgroundColor: AppColors.bgCardLight,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isProcessing
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'CHECKOUT (${_selectedSeats.length})',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _selectedSeats.isNotEmpty ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatGrid() {
    // Dynamic Rows and Cols
    return Column(
      children: [
        for (var row = 0; row < _rows; row++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Row Label Left
                SizedBox(
                  width: 20, 
                  child: Text(
                    String.fromCharCode('A'.codeUnitAt(0) + row), 
                    style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                  )
                ),
                
                for (var col = 1; col <= _cols; col++) ...[
                  if (col == (_cols ~/ 2) + 1) SizedBox(width: 20), // Center Aisle approximation
                  _buildSeatBase(String.fromCharCode('A'.codeUnitAt(0) + row), col),
                  SizedBox(width: 4), // Tighter spacing
                ]
              ],
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildSeatBase(String rowStr, int col) {
    final seatId = '$rowStr$col';
    final isReserved = _reservedSeats.contains(seatId);
    final isSelected = _selectedSeats.contains(seatId);

    Color seatColor = AppColors.bgCardLight;
    if (isReserved) seatColor = AppColors.error.withOpacity(0.5);
    if (isSelected) seatColor = AppColors.accentCyan;

    return GestureDetector(
      onTap: isReserved ? null : () => _toggleSeat(seatId),
      child: Container(
        width: 20, // Smaller seats
        height: 20,
        decoration: BoxDecoration(
          color: seatColor,
          borderRadius: BorderRadius.circular(4),
          border: isSelected
              ? Border.all(color: Colors.white, width: 1.5)
              : null,
        ),
        child: Center(
          child: Text(
            '$col',
            style: TextStyle(
              fontSize: 8,
              color: isReserved || isSelected ? Colors.white : AppColors.textSecondary.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        _legendItem(AppColors.bgCardLight, 'Available'),
        _legendItem(AppColors.accentCyan, 'Selected'),
        _legendItem(AppColors.error.withOpacity(0.5), 'Reserved'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        SizedBox(width: 8),
        Text(label, style: TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}