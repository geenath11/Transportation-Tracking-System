
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../data/model/train_ticket_model.dart';
import '../../data/services/ticket_service.dart';

class TrainTicketScreen extends StatelessWidget {
  const TrainTicketScreen({
    super.key,
    required this.ticketId,
  });

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Train Ticket',
          style: AppTextStyles.semiBold.copyWith(fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<TrainTicketModel?>(
          future: TicketService.instance.getTrainTicket(ticketId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return _message('Failed to load train ticket.');
            }

            final ticket = snapshot.data;

            if (ticket == null) {
              return _message('Train ticket not found.');
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _ticketCard(ticket),
                  const SizedBox(height: 20),
                  _qrCard(ticket),
                  const SizedBox(height: 20),
                  Text(
                    'Please show this QR code when requested by the conductor.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.regular.copyWith(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _ticketCard(TrainTicketModel ticket) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CEYGO TRAIN',
                style: AppTextStyles.semiBold.copyWith(fontSize: 18),
              ),
              _statusBadge(ticket.ticketStatus),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            ticket.trainName,
            style: AppTextStyles.semiBold.copyWith(fontSize: 19),
          ),

          if (ticket.trainNumber.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Train No: ${ticket.trainNumber}',
              style: AppTextStyles.regular.copyWith(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _routeInfo(
                  'FROM',
                  ticket.from,
                  ticket.departureTime,
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 22),
              Expanded(
                child: _routeInfo(
                  'TO',
                  ticket.to,
                  ticket.arrivalTime,
                  alignEnd: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),
          const Divider(color: Colors.black12),
          const SizedBox(height: 14),

          _detailRow('Journey Date', ticket.date),
          _detailRow('Class', ticket.trainClass),
          _detailRow('Passengers', '${ticket.passengerCount}'),
          _detailRow(
            'Fare per Passenger',
            'Rs. ${ticket.farePerPassenger.toStringAsFixed(2)}',
          ),

          const SizedBox(height: 12),
          const Divider(color: Colors.black12),
          const SizedBox(height: 12),

          _detailRow(
            'Total Amount',
            'Rs. ${ticket.totalPrice.toStringAsFixed(2)}',
            isBold: true,
          ),

          _detailRow(
            'Payment',
            ticket.paymentStatus.toUpperCase(),
          ),

          const SizedBox(height: 10),

          Text(
            'Ticket ID: ${ticket.ticketId}',
            style: AppTextStyles.regular.copyWith(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _qrCard(TrainTicketModel ticket) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          Text(
            'YOUR TRAIN TICKET QR',
            style: AppTextStyles.semiBold.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 20),
          QrImageView(
            data: ticket.ticketId,
            size: 210,
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 12),
          Text(
            ticket.ticketId,
            textAlign: TextAlign.center,
            style: AppTextStyles.regular.copyWith(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final isValid = status == 'valid';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isValid
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.semiBold.copyWith(
          fontSize: 11,
          color: isValid ? AppColors.secondary : Colors.red,
        ),
      ),
    );
  }

  Widget _routeInfo(
      String label,
      String value,
      String time, {
        bool alignEnd = false,
      }) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.regular.copyWith(
            fontSize: 10,
            color: Colors.black45,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: AppTextStyles.semiBold.copyWith(fontSize: 17),
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: AppTextStyles.regular.copyWith(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _detailRow(
      String label,
      String value, {
        bool isBold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.regular.copyWith(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: isBold
                  ? AppTextStyles.semiBold.copyWith(fontSize: 14)
                  : AppTextStyles.regular.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.regular.copyWith(
            fontSize: 15,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }
}
