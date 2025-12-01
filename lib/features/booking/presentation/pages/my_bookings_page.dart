import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/presentation/providers/booking_provider.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/class_list_item.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({Key? key}) : super(key: key);

  @override
  _MyBookingsPageState createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(_onScroll);
    // Load bookings when the page is first opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BookingProvider>();
      provider.loadMyBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
            'My Bookings',
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _BookingsList(showUpcoming: true),
          _BookingsList(showUpcoming: false),
        ],
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  final bool showUpcoming;

  const _BookingsList({Key? key, required this.showUpcoming}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.myBookings.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Failed to load bookings',
                  style: AppTextStyles.subtitle1,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: provider.loadMyBookings,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final now = DateTime.now();
        final bookings = showUpcoming
            ? provider.myBookings.where((b) => b.startTime.isAfter(now) && !b.isCancelled).toList()
            : provider.myBookings.where((b) => b.endTime.isBefore(now) || b.isCancelled).toList();

        if (bookings.isEmpty) {
          return _buildEmptyState(showUpcoming);
        }

        // Group bookings by date
        final Map<DateTime, List<GymClass>> groupedBookings = {};
        for (var booking in bookings) {
          final date = DateTime(booking.startTime.year, booking.startTime.month, booking.startTime.day);
          if (groupedBookings[date] == null) {
            groupedBookings[date] = [];
          }
          groupedBookings[date]!.add(booking);
        }

        // Sort dates in ascending order for upcoming, descending for past
        final sortedDates = groupedBookings.keys.toList()
          ..sort(showUpcoming 
              ? (a, b) => a.compareTo(b)
              : (a, b) => b.compareTo(a));

        return RefreshIndicator(
          onRefresh: provider.loadMyBookings,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDates.length,
            itemBuilder: (context, index) {
              final date = sortedDates[index];
              final dateBookings = groupedBookings[date]!;
              
              // Sort bookings by time
              dateBookings.sort((a, b) => a.startTime.compareTo(b.startTime));
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      _formatDateHeader(date, showUpcoming, now),
                      style: AppTextStyles.subtitle1.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  
                  // Bookings for this date
                  ...dateBookings.map((booking) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ClassListItem(
                      gymClass: booking,
                      onTap: () => _navigateToClassDetails(context, booking),
                    ),
                  )).toList(),
                  
                  if (index < sortedDates.length - 1) 
                    const Divider(height: 32),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool showUpcoming) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            showUpcoming ? Icons.calendar_today_outlined : Icons.history_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            showUpcoming 
                ? 'No upcoming bookings' 
                : 'No booking history',
            style: AppTextStyles.subtitle1,
          ),
          const SizedBox(height: 8),
          Text(
            showUpcoming
                ? 'Book a class to get started!'
                : 'Your past bookings will appear here',
            style: AppTextStyles.bodyText2.copyWith(color: Colors.grey),
          ),
          if (showUpcoming) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Navigate to book a class
                Navigator.pushReplacementNamed(context, '/book-class');
              },
              child: const Text('Book a Class'),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateHeader(DateTime date, bool showUpcoming, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) return 'Today';
    if (dateOnly == tomorrow) return 'Tomorrow';
    
    final formatter = DateFormat('EEEE, MMMM d');
    return formatter.format(date);
  }

  void _navigateToClassDetails(BuildContext context, GymClass gymClass) {
    // Navigate to class details
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => ClassDetailsPage(
    //       classId: gymClass.id,
    //       initialClass: gymClass,
    //     ),
    //   ),
    // ).then((_) {
    //   // Refresh bookings when returning from details
    //   context.read<BookingProvider>().loadMyBookings();
    // });
  }
}
