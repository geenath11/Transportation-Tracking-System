
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:transportation_tracking_system/core/theme/app_colors.dart';
import 'package:transportation_tracking_system/core/theme/app_text_styles.dart';
import 'package:transportation_tracking_system/core/widgets/custom_button.dart';
import 'package:transportation_tracking_system/features/passenger/search/presentation/widgets/route_selector_card.dart';

import '../widgets/date_selecting.dart';
import '../widgets/ticket_card.dart';
import '../controller/search_controller.dart';
import '../widgets/ticket_confirmation_sheet.dart';
import 'train_search_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TicketSearchController ticketSearchController =
      TicketSearchController.instance;


  int _selectedTransportIndex = 0;

  String fromLocation = '';
  String toLocation = '';
  DateTime? selectedDate;

  final List<String> destinations = [
    'Badulla',
    'Kandy',
    'Colombo',
    'Bandarawela',
  ];

  @override
  void initState() {
    super.initState();

    ticketSearchController.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    ticketSearchController.removeListener(_onControllerChanged);
    super.dispose();
  }


  void _swapLocations() {
    setState(() {
      final temp = fromLocation;
      fromLocation = toLocation;
      toLocation = temp;
    });

    ticketSearchController.swapLocations();
  }


  Future<void> _searchTickets() async {
    await ticketSearchController.searchTickets();
  }


  void _showTicketConfirmation(
      TicketModel ticket,
      DateTime? selectedDate,
      ) {
    final String formattedDate = selectedDate != null
        ? DateFormat('EEEE, d MMMM').format(selectedDate)
        : 'Date not selected';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.69,
          child: TicketConfirmationSheet(
            routeId: ticket.routeId,
            departureCity: ticket.departureCity,
            arrivalCity: ticket.arrivalCity,
            departureTime: ticket.departureTime,
            arrivalTime: ticket.arrivalTime,
            date: formattedDate,
            busType: ticket.busType,
            adultPrice: ticket.adultPrice,
            childPrice: ticket.childPrice,
          ),
        );
      },
    );
  }




  Widget _buildTransportSelector() {
    final items = [
      (
      icon: Icons.directions_bus_outlined,
      activeIcon: Icons.directions_bus_rounded,
      label: 'Bus',
      ),
      (
      icon: Icons.train_outlined,
      activeIcon: Icons.train_rounded,
      label: 'Train',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final bool isSelected =
                _selectedTransportIndex == index;

            return Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () {
                    setState(() {
                      _selectedTransportIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.10)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedScale(
                          scale: isSelected ? 1.12 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          child: Icon(
                            isSelected
                                ? item.activeIcon
                                : item.icon,
                            size: 25,
                            color: isSelected
                                ? AppColors.primary
                                : Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 3),

                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.primary
                                : Colors.grey.shade600,
                          ),
                          child: Text(item.label),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }


  Widget _buildBusSearchContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Route Selection',
            style: AppTextStyles.bold.copyWith(
              fontSize: 18,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 10),

          RouteSelectorCard(
            fromValue: fromLocation,
            toValue: toLocation,
            destinations: destinations,

            onFromSelected: (destination) {
              setState(() {
                fromLocation = destination;
              });

              ticketSearchController.setFromLocation(destination);
            },

            onToSelected: (destination) {
              setState(() {
                toLocation = destination;
              });

              ticketSearchController.setToLocation(destination);
            },

            onSwap: _swapLocations,
          ),

          const SizedBox(height: 5),

          DateSelector(
            onDateSelected: (date) {
              setState(() {
                selectedDate = date;
              });

              ticketSearchController.setSelectedDate(date);
            },
          ),

          const SizedBox(height: 20),

          Center(
            child: AppButton(
              onPressed: ticketSearchController.isLoading
                  ? null
                  : _searchTickets,
              child: ticketSearchController.isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
                  : Text(
                'Search Tickets',
                style: AppTextStyles.semiBold.copyWith(
                  fontSize: 18,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          if (ticketSearchController.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                ticketSearchController.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          Column(
            children: ticketSearchController.tickets.map((ticket) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: TicketCard(
                  routeId: ticket.routeId,
                  departureTime: ticket.departureTime,
                  departureCity: ticket.departureCity,
                  arrivalTime: ticket.arrivalTime,
                  arrivalCity: ticket.arrivalCity,
                  busType: ticket.busType,
                  adultPrice: ticket.adultPrice,
                  childPrice: ticket.childPrice,

                  onGetTickets: () {
                    _showTicketConfirmation(ticket, selectedDate);
                  },
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [

            _buildTransportSelector(),


            Expanded(
              child: IndexedStack(
                index: _selectedTransportIndex,
                children: [
                  _buildBusSearchContent(),
                  const TrainSearchScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
