import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/api_service.dart';
import 'payment_success_screen.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> movie;
  final Map<String, dynamic> schedule;
  final List<String> selectedSeats;

  const OrderConfirmationScreen({
    Key? key,
    required this.movie,
    required this.schedule,
    required this.selectedSeats,
  }) : super(key: key);

  @override
  _OrderConfirmationScreenState createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  String _selectedPaymentMethod = 'Cash';
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    final totalPrice = widget.selectedSeats.length * (widget.schedule['price'] as int);
    
    final result = await ApiService.createBooking(
      widget.schedule['id'],
      widget.selectedSeats,
      totalPrice,
    );

    setState(() {
      _isProcessing = false;
    });

    if (result['success']) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PaymentSuccessScreen()),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Booking failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _getTimeOfDay(String? timeStr) {
    if (timeStr == null || !timeStr.contains(':')) return '';
    try {
      final hour = int.parse(timeStr.split(':')[0]);
      if (hour >= 5 && hour < 11) return 'Pagi';
      if (hour >= 11 && hour < 15) return 'Siang';
      if (hour >= 15 && hour < 18) return 'Sore';
      return 'Malam';
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.schedule['price'] as int;
    final subtotal = widget.selectedSeats.length * price;
    final fees = 0; // Matching design "Order fees Rp0"
    final total = subtotal + fees;

    final scheduleTime = widget.schedule['time'] ?? widget.schedule['start_time'] ?? '';
    final timeCategory = _getTimeOfDay(scheduleTime);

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
          'Order Confirmation',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // Movie Info Card
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  // Poster Placeholder
                  Container(
                    width: 100,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppColors.bgCardLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: widget.movie['poster_url'] != null
                        ? Image.network(
                            widget.movie['poster_url'],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => 
                              Icon(Icons.movie_outlined, color: AppColors.textSecondary, size: 40),
                          )
                        : Icon(Icons.movie_outlined, color: AppColors.textSecondary, size: 40),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.movie['title'] ?? 'Movie Title',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 18),
                            SizedBox(width: 4),
                            Text(
                              'Flixora GCI', // Hardcoded or from cinema model
                              style: TextStyle(color: AppColors.textLight, fontSize: 14),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 18),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${widget.schedule['date'] ?? ''}, $scheduleTime${timeCategory.isNotEmpty ? ', $timeCategory' : ''}',
                                style: TextStyle(color: AppColors.textLight, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Ticket Summary
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.textSecondary),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${widget.selectedSeats.length}',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ticket',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        widget.selectedSeats.join(', '),
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${widget.selectedSeats.length} x Rp${price}',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    Text(
                      'Rp$subtotal',
                      style: TextStyle(color: AppColors.textLight, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 40),

            // Payment Summary
            _buildPriceRow('Subtotal', 'Rp$subtotal'),
            SizedBox(height: 8),
            _buildPriceRow('Order fees', 'Rp$fees'),
            SizedBox(height: 16),
            _buildPriceRow('Total Payment', 'Rp$total', isTotal: true),
            
            SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 10, 20, 30),
        decoration: BoxDecoration(
          color: AppColors.bgDark,
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Payment Method Selector
            GestureDetector(
              onTap: _showPaymentMethodSelector,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryBlue.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.bgCardLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(Icons.payments_outlined, color: AppColors.textSecondary, size: 20),
                    ),
                    SizedBox(width: 16),
                    Text(
                      _selectedPaymentMethod.isEmpty ? 'Select Payment Method' : _selectedPaymentMethod,
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            // Continue Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Continue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? Colors.white : AppColors.textSecondary,
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _showPaymentMethodSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Payment Method',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.money, color: Colors.green),
                title: const Text('Cash', style: TextStyle(color: Colors.white)),
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'Cash';
                  });
                  Navigator.pop(context);
                },
                trailing: _selectedPaymentMethod == 'Cash' 
                  ? const Icon(Icons.check_circle, color: AppColors.accentCyan)
                  : null,
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
