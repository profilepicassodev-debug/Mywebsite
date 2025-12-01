import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/features/booking/presentation/providers/booking_provider.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/class_list_item.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/filter_sheet.dart';

class BookingHomePage extends StatefulWidget {
  const BookingHomePage({Key? key}) : super(key: key);

  @override
  State<BookingHomePage> createState() => _BookingHomePageState();
}

class _BookingHomePageState extends State<BookingHomePage> {
  final _scrollController = ScrollController();
  bool _showAppBarTitle = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BookingProvider>();
      provider.initialize();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 100 && !_showAppBarTitle) {
      setState(() => _showAppBarTitle = true);
    } else if (_scrollController.offset <= 100 && _showAppBarTitle) {
      setState(() => _showAppBarTitle = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: AnimatedOpacity(
          opacity: _showAppBarTitle ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            'Book a Class',
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _showDatePicker,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.upcomingClasses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error loading classes',
                    style: AppTextStyles.subtitle1,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: provider.initialize,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.upcomingClasses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No classes available',
                    style: AppTextStyles.subtitle1,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Check back later or try a different date',
                    style: AppTextStyles.bodyText2,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadUpcomingClasses(),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: provider.upcomingClasses.length,
              itemBuilder: (context, index) {
                final gymClass = provider.upcomingClasses[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ClassListItem(
                    gymClass: gymClass,
                    onTap: () => _navigateToClassDetails(context, gymClass),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToMyBookings,
        icon: const Icon(Icons.bookmark_border),
        label: const Text('My Bookings'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _showDatePicker() async {
    final provider = context.read<BookingProvider>();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    
    if (selectedDate != null) {
      provider.setSelectedDate(selectedDate);
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const FilterSheet(),
    );
  }

  void _navigateToClassDetails(BuildContext context, GymClass gymClass) {
    // TODO: Navigate to class details
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => ClassDetailsPage(gymClass: gymClass),
    //   ),
    // );
  }

  void _navigateToMyBookings() {
    // TODO: Navigate to my bookings
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => const MyBookingsPage()),
    // );
  }
}
