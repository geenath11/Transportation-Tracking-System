import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:transportation_tracking_system/core/theme/app_text_styles.dart';
import 'package:transportation_tracking_system/core/widgets/custom_button.dart';

import '../../../booking/train_ticket_quantity_screen.dart';
import '../service/train_service.dart';
import '../widgets/train_ticket_card.dart';
import '../widgets/date_selecting.dart';
import '../widgets/route_selector_card.dart';
import '../widgets/train_ticket_confirmation_sheet.dart';

class TrainSearchScreen extends StatefulWidget {
  const TrainSearchScreen({super.key});

  @override
  State<TrainSearchScreen> createState() => _TrainSearchScreenState();
}

class _TrainSearchScreenState extends State<TrainSearchScreen> {
  String? fromStation;
  String? toStation;
  DateTime? selectedDate;
  String? _searchError;
  String? _searchMessage;

  final TrainService _trainService = TrainService();

  List<Map<String, dynamic>> searchResults = [];

  bool _isLoading = false;
  bool _hasSearched = false;

  final List<String> stations = ['Badulla', 'Colombo Fort'];

  // Update departure station
  void _onFromStationSelected(String station) {
    setState(() {
      fromStation = station;
    });
  }

  // Update arrival station
  void _onToStationSelected(String station) {
    setState(() {
      toStation = station;
    });
  }

  // Swap departure and arrival stations
  void _swapStations() {
    setState(() {
      final temp = fromStation;
      fromStation = toStation;
      toStation = temp;
    });
  }

  List<Map<String, dynamic>> _filterTrainsByDate(
    List<Map<String, dynamic>> trains,
    DateTime date,
  ) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final selectedDay = weekdays[date.weekday - 1];

    return trains.where((train) {
      final operatingDays = train['operatingDays'];

      // If operating days are missing, do not assume
      // that the train operates every day.
      if (operatingDays is! List) {
        return false;
      }

      return operatingDays.contains(selectedDay);
    }).toList();
  }

  // Read Firestore prices safely
  int? _readPrice(dynamic value) {
    if (value is num) {
      return value.toInt();
    }

    return null;
  }

  // Search trains from Firestore
  Future<void> _searchTrains() async {
    if (fromStation == null || toStation == null || selectedDate == null) {
      setState(() {
        _searchError = 'Please select stations and travel date.';
      });
      return;
    }

    if (fromStation == toStation) {
      setState(() {
        _searchError = 'Departure and arrival stations must differ.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _searchError = null;
      _searchMessage = null;
      searchResults = [];
    });

    try {
      final results = await _trainService.searchTrains(
        fromStation: fromStation!,
        toStation: toStation!,
      );

      if (!mounted) return;

      setState(() {
        searchResults = results;
        _isLoading = false;

        if (results.isEmpty) {
          _searchMessage = 'No trains found for this route.';
        }
      });
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _searchError = 'Firestore error: ${e.message ?? e.code}';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _searchError = 'Unable to search trains. Please try again.';
      });
    }
  }

  // Display train search results
  Widget _buildTrainResults() {
    if (!_hasSearched) {
      return const SizedBox.shrink();
    }

    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (searchResults.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No trains found for this route.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Trains (${searchResults.length})',
          style: AppTextStyles.bold.copyWith(fontSize: 18, color: Colors.black),
        ),

        const SizedBox(height: 16),

        ...searchResults.map((train) {
          final ticketPrices = train['ticketPrices'];

          final prices = ticketPrices is Map
              ? ticketPrices
              : <String, dynamic>{};

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TrainTicketCard(
              routeId: train['routeId']?.toString() ?? '',
              trainName: train['trainName']?.toString() ?? 'Unknown Train',

              departureTime:
                  train['departureTime']?.toString() ?? 'Not available',

              arrivalTime: train['arrivalTime']?.toString() ?? 'Not available',

              departureStation: train['startStation']?.toString() ?? '',

              arrivalStation: train['endStation']?.toString() ?? '',

              firstClassPrice: _readPrice(prices['firstClass']),
              secondClassPrice: _readPrice(prices['secondClass']),
              thirdClassPrice: _readPrice(prices['thirdClass']),

              onGetTickets: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  useSafeArea: true,
                  builder: (sheetContext) {
                    return FractionallySizedBox(
                      heightFactor: 0.62,
                      child: TrainTicketConfirmationSheet(
                        trainName:
                            train['trainName']?.toString() ?? 'Unknown Train',
                        trainNumber:
                            train['trainNumber']?.toString() ?? 'Not available',
                        departureStation:
                            train['startStation']?.toString() ?? '',
                        arrivalStation: train['endStation']?.toString() ?? '',
                        departureTime: train['departureTime']?.toString() ?? '',
                        arrivalTime: train['arrivalTime']?.toString() ?? '',
                        date: selectedDate!.toIso8601String().split('T').first,
                        firstClassPrice: _readPrice(prices['firstClass']),
                        secondClassPrice: _readPrice(prices['secondClass']),
                        thirdClassPrice: _readPrice(prices['thirdClass']),
                        arrivalNextDay: train['arrivalDayOffset'] == 1,
                        onContinue: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TrainTicketQuantityScreen(
                                routeId: train['routeId']?.toString() ?? '',
                                trainName:
                                    train['trainName']?.toString() ??
                                    'Unknown Train',
                                trainNumber:
                                    train['trainNumber']?.toString() ?? '',
                                from: train['startStation']?.toString() ?? '',
                                to: train['endStation']?.toString() ?? '',
                                date: selectedDate!
                                    .toIso8601String()
                                    .split('T')
                                    .first,
                                departureTime:
                                    train['departureTime']?.toString() ?? '',
                                arrivalTime:
                                    train['arrivalTime']?.toString() ?? '',
                                firstClassPrice: _readPrice(
                                  prices['firstClass'],
                                ),
                                secondClassPrice: _readPrice(
                                  prices['secondClass'],
                                ),
                                thirdClassPrice: _readPrice(
                                  prices['thirdClass'],
                                ),
                                arrivalNextDay: train['arrivalDayOffset'] == 1,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Train Route Selection',
            style: AppTextStyles.bold.copyWith(
              fontSize: 18,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 16),

          RouteSelectorCard(
            fromValue: fromStation ?? '',
            toValue: toStation ?? '',
            destinations: stations,
            onFromSelected: _onFromStationSelected,
            onToSelected: _onToStationSelected,
            onSwap: _swapStations,
          ),

          const SizedBox(height: 14),

          DateSelector(
            daysAhead: 5,
            onDateSelected: (date) {
              setState(() {
                selectedDate = date;
              });
            },
          ),

          const SizedBox(height: 24),

          Center(
            child: AppButton(
              onPressed: _isLoading ? null : _searchTrains,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Search Tickets',
                      style: AppTextStyles.semiBold.copyWith(fontSize: 18),
                    ),
            ),
          ),

          const SizedBox(height: 30),
          if (_searchError != null || _searchMessage != null) ...[
            const SizedBox(height: 12),

            Text(
              _searchError ?? _searchMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _searchError != null ? Colors.red : Colors.orange,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          _buildTrainResults(),
        ],
      ),
    );
  }
}
