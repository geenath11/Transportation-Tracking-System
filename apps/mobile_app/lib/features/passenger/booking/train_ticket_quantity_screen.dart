
import 'package:flutter/material.dart';

import 'package:transportation_tracking_system/core/theme/app_text_styles.dart';

// Adjust this import if your PaymentScreen is stored in a different folder.
import 'package:transportation_tracking_system/features/passenger/payment/presentation/screens/payment_screen.dart';

class TrainTicketQuantityScreen extends StatefulWidget {
  const TrainTicketQuantityScreen({
    super.key,
    required this.routeId,
    required this.trainName,
    required this.trainNumber,
    required this.from,
    required this.to,
    required this.date,
    required this.departureTime,
    required this.arrivalTime,
    required this.firstClassPrice,
    required this.secondClassPrice,
    required this.thirdClassPrice,
    this.arrivalNextDay = false,
  });

  final String routeId;
  final String trainName;
  final String trainNumber;

  final String from;
  final String to;
  final String date;

  final String departureTime;
  final String arrivalTime;
  final bool arrivalNextDay;

  final int? firstClassPrice;
  final int? secondClassPrice;
  final int? thirdClassPrice;

  @override
  State<TrainTicketQuantityScreen> createState() =>
      _TrainTicketQuantityScreenState();
}

class _TrainTicketQuantityScreenState
    extends State<TrainTicketQuantityScreen> {
  static const int firstClassLimit = 4;
  static const int secondClassLimit = 4;
  static const int thirdClassLimit = 5;

  String? _selectedClass;
  int _quantity = 1;

  int? get _selectedPrice {
    switch (_selectedClass) {
      case 'First Class':
        return widget.firstClassPrice;
      case 'Second Class':
        return widget.secondClassPrice;
      case 'Third Class':
        return widget.thirdClassPrice;
      default:
        return null;
    }
  }

  int get _quantityLimit {
    switch (_selectedClass) {
      case 'First Class':
        return firstClassLimit;
      case 'Second Class':
        return secondClassLimit;
      case 'Third Class':
        return thirdClassLimit;
      default:
        return 0;
    }
  }

  int get _totalPrice => (_selectedPrice ?? 0) * _quantity;

  bool _isAvailable(int? price) => price != null && price > 0;

  void _selectClass(String travelClass) {
    setState(() {
      _selectedClass = travelClass;
      _quantity = 1;
    });
  }

  void _increaseQuantity() {
    if (_quantity >= _quantityLimit) return;

    setState(() {
      _quantity++;
    });
  }

  void _decreaseQuantity() {
    if (_quantity <= 1) return;

    setState(() {
      _quantity--;
    });
  }

  void _continueToPayment() {
    if (_selectedClass == null || _selectedPrice == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          date: widget.date,
          from: widget.from,
          to: widget.to,
          ticketPrice: _selectedPrice!,
          totalPrice: _totalPrice,
          arrivalTime: widget.arrivalTime,
          departureTime: widget.departureTime,

          transportType: 'train',

          routeId: widget.routeId,
          trainName: widget.trainName,
          trainNumber: widget.trainNumber,
          trainClass: _selectedClass,
          passengerCount: _quantity,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    if (_isAvailable(widget.firstClassPrice)) {
      _selectedClass = 'First Class';
    } else if (_isAvailable(widget.secondClassPrice)) {
      _selectedClass = 'Second Class';
    } else if (_isAvailable(widget.thirdClassPrice)) {
      _selectedClass = 'Third Class';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasAvailableClass = _selectedClass != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Select Train Tickets',
          style: AppTextStyles.semiBold.copyWith(fontSize: 19),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.trainName,
                style: AppTextStyles.bold.copyWith(fontSize: 20),
              ),

              const SizedBox(height: 6),

              Text(
                '${widget.from} → ${widget.to}',
                style: AppTextStyles.regular.copyWith(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Choose Your Travel Class',
                style: AppTextStyles.semiBold.copyWith(fontSize: 17),
              ),

              const SizedBox(height: 14),

              _buildClassCard(
                name: 'First Class',
                price: widget.firstClassPrice,
                limit: firstClassLimit,
              ),

              const SizedBox(height: 12),

              _buildClassCard(
                name: 'Second Class',
                price: widget.secondClassPrice,
                limit: secondClassLimit,
              ),

              const SizedBox(height: 12),

              _buildClassCard(
                name: 'Third Class',
                price: widget.thirdClassPrice,
                limit: thirdClassLimit,
              ),

              const SizedBox(height: 28),

              Text(
                'Number of Tickets',
                style: AppTextStyles.semiBold.copyWith(fontSize: 17),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Passengers',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: !hasAvailableClass || _quantity <= 1
                          ? null
                          : _decreaseQuantity,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),

                    Text(
                      '$_quantity',
                      style: AppTextStyles.bold.copyWith(fontSize: 18),
                    ),

                    IconButton(
                      onPressed: !hasAvailableClass ||
                          _quantity >= _quantityLimit
                          ? null
                          : _increaseQuantity,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              if (hasAvailableClass)
                Text(
                  'Maximum $_quantityLimit tickets for $_selectedClass.',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),

              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF1FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fare Summary',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _fareRow(
                      'Travel Class',
                      _selectedClass ?? 'Not selected',
                    ),

                    const SizedBox(height: 8),

                    _fareRow(
                      'Price per ticket',
                      hasAvailableClass ? 'Rs. $_selectedPrice' : 'N/A',
                    ),

                    const SizedBox(height: 8),

                    _fareRow(
                      'Quantity',
                      '$_quantity',
                    ),

                    const Divider(height: 24),

                    _fareRow(
                      'Total Fare',
                      'Rs. $_totalPrice',
                      isTotal: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: hasAvailableClass ? _continueToPayment : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3339EC),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Continue to Payment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassCard({
    required String name,
    required int? price,
    required int limit,
  }) {
    final bool available = _isAvailable(price);
    final bool selected = _selectedClass == name;

    return InkWell(
      onTap: available ? () => _selectClass(name) : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFEFF1FF)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF1E4FFF)
                : Colors.black12,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: available
                  ? const Color(0xFF1E4FFF)
                  : Colors.grey,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.semiBold.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    available
                        ? 'Maximum $limit tickets'
                        : 'Currently unavailable',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            Text(
              available ? 'Rs. $price' : 'N/A',
              style: AppTextStyles.bold.copyWith(
                fontSize: 15,
                color: available ? Colors.black : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fareRow(
      String label,
      String value, {
        bool isTotal = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 17 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
