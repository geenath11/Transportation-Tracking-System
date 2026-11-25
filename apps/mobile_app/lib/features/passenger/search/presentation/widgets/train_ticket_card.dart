import 'package:flutter/material.dart';
import 'package:transportation_tracking_system/core/theme/app_colors.dart';
import 'package:transportation_tracking_system/core/theme/app_text_styles.dart';
import 'package:transportation_tracking_system/features/passenger/home/presentation/data/services/favorite_route_service.dart';

import '../../../../../core/widgets/custom_button.dart';

class TrainTicketCard extends StatefulWidget {
  const TrainTicketCard({
    super.key,
    required this.departureTime,
    required this.departureStation,
    required this.arrivalTime,
    required this.arrivalStation,
    required this.trainName,
    required this.onGetTickets,
    required this.routeId,
    this.firstClassPrice,
    this.secondClassPrice,
    this.thirdClassPrice,
  });

  final String routeId;

  final String departureTime;
  final String departureStation;

  final String arrivalTime;
  final String arrivalStation;

  final String trainName;

  final int? firstClassPrice;
  final int? secondClassPrice;
  final int? thirdClassPrice;

  final VoidCallback onGetTickets;

  static const Color brandBlue = Color(0xFF3339EC);

  @override
  State<TrainTicketCard> createState() => _TrainTicketCardState();
}

class _TrainTicketCardState extends State<TrainTicketCard> {
  bool _isFavorite = false;
  bool _isLoadingFavorite = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      final isFavorite =
      await FavoriteRouteService.isFavorite(widget.routeId);

      if (!mounted) return;

      setState(() {
        _isFavorite = isFavorite;
        _isLoadingFavorite = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingFavorite = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isLoadingFavorite) return;

    setState(() {
      _isLoadingFavorite = true;
    });

    try {
      if (_isFavorite) {
        await FavoriteRouteService.removeFavorite(widget.routeId);
      } else {
        await FavoriteRouteService.addFavorite(widget.routeId);
      }

      if (!mounted) return;

      setState(() {
        _isFavorite = !_isFavorite;
        _isLoadingFavorite = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingFavorite = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update favorite train route.'),
        ),
      );
    }
  }

  Widget _buildClassPrice(String className, int? price) {
    return Expanded(
      child: Column(
        children: [
          Text(
            className,
            style: AppTextStyles.regular.copyWith(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            price != null ? 'Rs. $price' : 'N/A',
            style: AppTextStyles.bold.copyWith(
              fontSize: 14,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.black,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Departure',
                      style: AppTextStyles.regular.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.departureTime,
                      style: AppTextStyles.bold.copyWith(
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      widget.departureStation,
                      style: AppTextStyles.regular.copyWith(
                        color: Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 5,
                ),
                child: IconButton(
                  onPressed: _toggleFavorite,
                  tooltip: _isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  icon: _isLoadingFavorite
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : Icon(
                    _isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: _isFavorite
                        ? AppColors.secondary
                        : Colors.black,
                    size: 25,
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 15,
                ),
                child: Icon(
                  Icons.train_rounded,
                  size: 28,
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Arrival',
                      style: AppTextStyles.regular.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.arrivalTime,
                      style: AppTextStyles.bold.copyWith(
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      widget.arrivalStation,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.regular.copyWith(
                        color: Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.trainName,
              style: AppTextStyles.semiBold.copyWith(
                fontSize: 15,
                color: Colors.black,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 8,
            ),
            decoration: BoxDecoration(
              color: TrainTicketCard.brandBlue.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _buildClassPrice('1st Class', widget.firstClassPrice),
                _buildClassPrice('2nd Class', widget.secondClassPrice),
                _buildClassPrice('3rd Class', widget.thirdClassPrice),
              ],
            ),
          ),

          const SizedBox(height: 14),

          AppButton(
            borderRadius: 36,
            height: 50,
            width: size.width * .45,
            onPressed: widget.onGetTickets,
            child: Text(
              'Get Tickets',
              style: AppTextStyles.semiBold.copyWith(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}