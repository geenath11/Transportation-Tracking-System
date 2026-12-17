
import 'package:flutter/material.dart';
import 'package:transportation_tracking_system/core/theme/app_text_styles.dart';
import 'package:transportation_tracking_system/core/widgets/custom_button.dart';

import '../../../booking/train_ticket_quantity_screen.dart';

class TrainTicketConfirmationSheet extends StatelessWidget {
  const TrainTicketConfirmationSheet({
    super.key,
    required this.trainName,
    required this.departureStation,
    required this.arrivalStation,
    required this.departureTime,
    required this.arrivalTime,
    required this.date,
    required this.firstClassPrice,
    required this.secondClassPrice,
    required this.thirdClassPrice,
    required this.onContinue,
    this.trainNumber = 'Not available',
    this.arrivalNextDay = false,
  });

  final String trainName;
  final String trainNumber;

  final String departureStation;
  final String arrivalStation;

  final String departureTime;
  final String arrivalTime;
  final String date;

  final int? firstClassPrice;
  final int? secondClassPrice;
  final int? thirdClassPrice;

  final bool arrivalNextDay;
  final VoidCallback onContinue;


  static const Color _primary = Color(0xFF1E4FFF);
  static const Color _lightBackground = Color(0xFFEFF1FF);
  static const Color _darkBackground = Color(0xFF2A3547);

  static const double _cardRadius = 14;
  static const double _sectionSpacing = 16;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 12, 26, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sheet handle
          _buildSheetHandle(),

          const SizedBox(height: 12),

          // Title
          Text(
            'Confirm Train Ticket',
            style: AppTextStyles.bold.copyWith(
              fontSize: 19,
            ),
          ),

          const SizedBox(height: 14),


          _buildTrainInformation(),

          const SizedBox(height: _sectionSpacing),

          _buildJourneyRoute(),

          const SizedBox(height: _sectionSpacing),


          _buildPriceSection(),

          const SizedBox(height: _sectionSpacing),

          _buildJourneyDetails(),

          const SizedBox(height: 16),


      SizedBox(
        width: double.infinity,
        height: 48,
        child: AppButton(
          onPressed: () {
            Navigator.pop(context);
            onContinue();
          },
          borderRadius: 30,
          child: Text(
            'Continue',
            style: AppTextStyles.semiBold.copyWith(
              fontSize: 18,
            ),
          ),
        ),
      ),

        ],
      ),
    );
  }


  Widget _buildSheetHandle() {
    return Container(
      width: 38,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }


  Widget _buildTrainInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: _lightBackground,
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.train,
            color: _primary,
            size: 28,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trainName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bold.copyWith(
                    fontSize: 15,
                  ),
                ),

                if (trainNumber != 'Not available')
                  Text(
                    'Train No: $trainNumber',
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyRoute() {
    return Row(
      children: [
        Expanded(
          child: _stationBlock(
            label: 'Departure',
            station: departureStation,
            time: departureTime,
            alignment: CrossAxisAlignment.start,
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.arrow_forward,
            color: _primary,
            size: 22,
          ),
        ),

        Expanded(
          child: _stationBlock(
            label: 'Arrival',
            station: arrivalStation,
            time: arrivalTime,
            alignment: CrossAxisAlignment.end,
          ),
        ),
      ],
    );
  }

  Widget _stationBlock({
    required String label,
    required String station,
    required String time,
    required CrossAxisAlignment alignment,
  }) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          time,
          maxLines: 1,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          station,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: alignment == CrossAxisAlignment.end
              ? TextAlign.end
              : TextAlign.start,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
          ),
        ),

        if (label == 'Arrival' && arrivalNextDay)
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Text(
              'Following day',
              style: TextStyle(
                color: _primary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }


  Widget _buildPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Ticket Prices',
          style: AppTextStyles.bold.copyWith(
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 3),

        const Text(
          'Choose your preferred travel class.',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _buildClassPriceCard(
                travelClass: 'First',
                price: firstClassPrice,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: _buildClassPriceCard(
                travelClass: 'Second',
                price: secondClassPrice,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: _buildClassPriceCard(
                travelClass: 'Third',
                price: thirdClassPrice,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildClassPriceCard({
    required String travelClass,
    required int? price,
  }) {
    final bool isAvailable = price != null && price > 0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: _darkBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAvailable
                ? Icons.check_circle_outline
                : Icons.cancel_outlined,
            color: isAvailable
                ? Colors.greenAccent
                : Colors.redAccent,
            size: 19,
          ),

          const SizedBox(height: 5),

          Text(
            '$travelClass Class',
            maxLines: 1,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              isAvailable ? 'Rs. $price' : 'N/A',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            isAvailable ? 'Available' : 'Unavailable',
            maxLines: 1,
            style: TextStyle(
              color: isAvailable
                  ? Colors.greenAccent
                  : Colors.redAccent,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildJourneyDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.black12,
        ),
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: _detailRow(
        Icons.calendar_month_outlined,
        'Travel Date',
        date,
      ),
    );
  }


  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color: _primary,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}