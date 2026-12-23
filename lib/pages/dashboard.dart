import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'loginPage.dart';
import '../models/dashboardModel.dart';
import '../services/dashboardServices.dart';
import '../services/appointmentService.dart';

// ── Appointment model (keep exactly as is) ────────────────────────────────────
class Appointment {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final String customerName;
  final String customerPhone;
  final String serviceName;
  final int totalPrice;
  final DateTime createdAt; // ← add this

  Appointment({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.customerName,
    required this.customerPhone,
    required this.serviceName,
    required this.totalPrice,
    required this.createdAt, // ← add this
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final meta = json['metadata'] as Map<String, dynamic>? ?? {};
    return Appointment(
      id: json['id'] ?? '',
      startTime: DateTime.parse(json['start_time']).toLocal(),
      endTime: DateTime.parse(json['end_time']).toLocal(),
      status: json['status'] ?? '',
      customerName: meta['customer_name'] ?? 'Unknown',
      customerPhone: meta['customer_phone'] ?? '',
      serviceName: meta['service_name'] ?? 'Service',
      totalPrice: (meta['total_price'] ?? 0) is int
          ? meta['total_price']
          : (meta['total_price'] as num).toInt(),
      createdAt:
          json['created_at'] !=
              null // ← add this
          ? DateTime.parse(json['created_at']).toLocal()
          : DateTime.now(),
    );
  }
}

// ── Dashboard Page ─────────────────────────────────────────────────────────────
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  late Future<DashboardData> _dashboardFuture;
  List<Appointment> _allAppointments = [];
  Set<String> _seenIds = {};
  Timer? _pollTimer;

  bool _sidebarOpen = false;
  late AnimationController _sidebarAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = DashboardService.fetchDashboard();
    _loadSeenIds().then((_) => _fetchAppointments());

    // poll every 5 minutes
    _pollTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _fetchAppointments();
    });

    _sidebarAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _sidebarAnim, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _sidebarAnim.dispose();
    super.dispose();
  }

  // ── Seen IDs persistence ─────────────────────────────────────────────────
  Future<void> _loadSeenIds() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('seen_booking_ids') ?? [];
    setState(() => _seenIds = saved.toSet());
  }

  Future<void> _saveSeenIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('seen_booking_ids', _seenIds.toList());
  }

  // ── Fetch appointments ───────────────────────────────────────────────────
  Future<void> _fetchAppointments() async {
    try {
      final appointments = await AppointmentService.fetchUpcoming();
      if (mounted) {
        setState(() => _allAppointments = appointments);
      }
    } catch (e) {
      print('Poll error: $e');
    }
  }

  // ── New bookings = created in last 24 hours + not yet seen ───────────────
  List<Appointment> get _newBookings {
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    return _allAppointments
        .where((a) => a.createdAt.isAfter(cutoff) && !_seenIds.contains(a.id))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // ── Upcoming = future bookings for notification sheet ────────────────────
  List<Appointment> get _upcomingBookings {
    final now = DateTime.now();
    return _allAppointments
        .where((a) => a.startTime.isAfter(now) && a.status != 'cancelled')
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  bool get _hasUnread => _newBookings.isNotEmpty;

  // ── Mark all as seen ─────────────────────────────────────────────────────
  Future<void> _markAllSeen() async {
    final newIds = _newBookings.map((a) => a.id).toSet();
    setState(() => _seenIds.addAll(newIds));
    await _saveSeenIds();
  }

  void _refresh() {
    setState(() => _dashboardFuture = DashboardService.fetchDashboard());
    _fetchAppointments();
  }

  void _toggleSidebar() {
    setState(() => _sidebarOpen = !_sidebarOpen);
    _sidebarOpen ? _sidebarAnim.forward() : _sidebarAnim.reverse();
  }

  void _closeSidebar() {
    setState(() => _sidebarOpen = false);
    _sidebarAnim.reverse();
  }

  // ── Open notifications + mark seen ──────────────────────────────────────
  void _openNotifications() async {
    await _markAllSeen(); // mark as seen immediately when bell is tapped

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF13131A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        minChildSize: 0.3,
        builder: (_, ctrl) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    color: Color(0xFFFFC107),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Upcoming Bookings',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (_upcomingBookings.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC107).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_upcomingBookings.length} upcoming',
                        style: const TextStyle(
                          color: Color(0xFFFFC107),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _upcomingBookings.isEmpty
                  ? Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              color: Colors.grey[700],
                              size: 40,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No upcoming bookings',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Expanded(
                      child: ListView.separated(
                        controller: ctrl,
                        itemCount: _upcomingBookings.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) =>
                            _NotifCard(appointment: _upcomingBookings[i]),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFF0A0A0F),
          body: SafeArea(
            child: FutureBuilder<DashboardData>(
              future: _dashboardFuture,
              builder: (context, snapshot) {
                final d =
                    snapshot.data ??
                    DashboardData(
                      todayRevenue: 0,
                      todayCount: 0,
                      avgTicket: 0,
                      yesterdayRevenue: 0,
                      weekSales: 0,
                      monthSales: 0,
                      hourlyData: List.generate(9, (i) {
                        const labels = [
                          '9AM',
                          '10AM',
                          '11AM',
                          '12PM',
                          '1PM',
                          '2PM',
                          '3PM',
                          '4PM',
                          '5PM',
                        ];
                        return HourlyData(time: labels[i], customers: 0);
                      }),
                      revenueData: [
                        'TUE',
                        'WED',
                        'THU',
                        'FRI',
                        'SAT',
                        'SUN',
                        'MON',
                      ].map((day) => RevenueData(day: day, rev: 0)).toList(),
                    );

                final revenueFlow = d.revenueData
                    .map((e) => e.rev.toDouble())
                    .toList();
                final revenueLabels = d.revenueData
                    .map((e) => e.day.toUpperCase())
                    .toList();
                final trafficData = d.hourlyData
                    .map((e) => e.customers.toDouble())
                    .toList();
                final trafficLabels = d.hourlyData.map((e) => e.time).toList();

                return Stack(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Header ──
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Dashboard',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Overview of your salon's performance.",
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // 🔔 Bell with red dot
                              GestureDetector(
                                onTap: _openNotifications,
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFFFC107,
                                        ).withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(
                                            0xFFFFC107,
                                          ).withOpacity(0.3),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.notifications_outlined,
                                        color: Color(0xFFFFC107),
                                        size: 20,
                                      ),
                                    ),
                                    if (_hasUnread)
                                      Positioned(
                                        top: 6,
                                        right: 6,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Colors.redAccent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10),

                              // ☰ Hamburger
                              GestureDetector(
                                onTap: _toggleSidebar,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1E2A),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.08),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.menu,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // ── Stat cards ──
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'TODAY',
                                  badge: '—',
                                  value: '₹${d.todayRevenue}',
                                  sub: 'Revenue',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _StatCard(
                                  label: 'WEEK',
                                  badge: '7d',
                                  value: '₹${d.weekSales}',
                                  sub: 'Revenue',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'MONTH',
                                  badge: '30d',
                                  value: '₹${d.monthSales}',
                                  sub: 'Revenue',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _StatCard(
                                  label: 'BOOKINGS',
                                  badge: '#',
                                  value: '${d.todayCount}',
                                  sub: 'Today',
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          _ChartCard(
                            title: 'REVENUE FLOW',
                            subtitle: 'Weekly performance',
                            child: _BarChart(
                              values: revenueFlow,
                              labels: revenueLabels,
                              barColor: const Color(0xFF6C63FF),
                              yPrefix: '₹',
                            ),
                          ),

                          const SizedBox(height: 16),

                          _ChartCard(
                            title: 'TRAFFIC (9AM - 5PM)',
                            subtitle: 'Hourly bookings',
                            child: _BarChart(
                              values: trafficData,
                              labels: trafficLabels,
                              barColor: const Color(0xFF4A90E2),
                              yPrefix: '',
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                    if (snapshot.connectionState == ConnectionState.waiting)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.purple[300],
                            strokeWidth: 2,
                          ),
                        ),
                      ),

                    if (snapshot.hasError)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: GestureDetector(
                          onTap: _refresh,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.wifi_off,
                                  color: Colors.redAccent,
                                  size: 12,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Retry',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),

        // ── Dim overlay ──
        if (_sidebarOpen)
          GestureDetector(
            onTap: _closeSidebar,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 280),
              opacity: _sidebarOpen ? 1.0 : 0.0,
              child: Container(color: Colors.black54),
            ),
          ),

        // ── Sidebar ──
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: 260,
          child: SlideTransition(
            position: _slideAnim,
            child: Material(
              color: const Color(0xFF13131A),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 16, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Menu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: _closeSidebar,
                            child: const Icon(
                              Icons.close,
                              color: Colors.grey,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.white.withOpacity(0.07)),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'YOUR SALON',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SidebarItem(
                      icon: Icons.help_outline_rounded,
                      label: 'Help / Support',
                      onTap: () {
                        _closeSidebar();
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: const Color(0xFF1E1E2A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            title: const Text(
                              'Help & Support',
                              style: TextStyle(color: Colors.white),
                            ),
                            content: Text(
                              'For support, reach us at:\nriyoshi.salon@gmail.com',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 14,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  'Close',
                                  style: TextStyle(color: Color(0xFF6C63FF)),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    _SidebarItem(
                      icon: Icons.logout_rounded,
                      label: 'Logout',
                      iconColor: Colors.redAccent,
                      labelColor: Colors.redAccent,
                      onTap: () {
                        _closeSidebar();
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: const Color(0xFF1E1E2A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            title: const Text(
                              'Logout?',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: Text(
                              'Are you sure you want to log out?',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 14,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(color: Colors.grey[400]),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LoginPage(),
                                    ),
                                    (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF3A1A1A),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Yes, Logout',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: Text(
                        'v1.0.0',
                        style: TextStyle(color: Colors.grey[700], fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Sidebar menu item ─────────────────────────────────────────────────────────
class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final Color labelColor;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = Colors.white70,
    this.labelColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Notification card (uses real Appointment model) ───────────────────────────
class _NotifCard extends StatelessWidget {
  final Appointment appointment;
  const _NotifCard({required this.appointment});

  String _fmtTime(DateTime t) {
    final h = t.hour > 12
        ? t.hour - 12
        : t.hour == 0
        ? 12
        : t.hour;
    final m = t.minute.toString().padLeft(2, '0');
    final ampm = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  String _fmtDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final isPending = appointment.status == 'scheduled';
    final Color statusColor = isPending
        ? const Color(0xFFFFB74D)
        : const Color(0xFF4CAF82);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          // left accent bar
          Container(
            width: 3,
            height: 48,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.customerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  appointment.serviceName,
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmtDate(appointment.startTime),
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                '${_fmtTime(appointment.startTime)} - ${_fmtTime(appointment.endTime)}',
                style: TextStyle(
                  color: Colors.grey[300],
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isPending ? '● Scheduled' : '● Confirmed',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String badge;
  final String value;
  final String sub;

  const _StatCard({
    required this.label,
    required this.badge,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF13131A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(sub, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        ],
      ),
    );
  }
}

// ── Chart Card ────────────────────────────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF13131A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[600], fontSize: 11),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

// ── Bar Chart ─────────────────────────────────────────────────────────────────
class _BarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color barColor;
  final String yPrefix;

  const _BarChart({
    required this.values,
    required this.labels,
    required this.barColor,
    required this.yPrefix,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox();

    final maxVal = values.reduce((a, b) => a > b ? a : b);
    const chartHeight = 120.0;
    const ySteps = 4;

    final yLabels = List.generate(ySteps + 1, (i) {
      final val = (maxVal / ySteps) * i;
      return '$yPrefix${val.toStringAsFixed(0)}';
    }).reversed.toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 36,
          height: chartHeight + 20,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: yLabels
                .map(
                  (l) => Text(
                    l,
                    style: TextStyle(color: Colors.grey[600], fontSize: 8),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            children: [
              SizedBox(
                height: chartHeight,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final barWidth = (constraints.maxWidth / values.length) - 4;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: values.map((v) {
                        final barH = maxVal == 0
                            ? 3.0
                            : ((v / maxVal) * chartHeight).clamp(
                                3.0,
                                chartHeight,
                              );
                        return Container(
                          width: barWidth.clamp(4.0, 24.0),
                          height: barH,
                          decoration: BoxDecoration(
                            color: maxVal == 0
                                ? barColor.withOpacity(0.3)
                                : barColor.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 16,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = constraints.maxWidth / labels.length;
                    return Row(
                      children: labels.map((l) {
                        return SizedBox(
                          width: itemWidth,
                          child: Text(
                            l,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 7,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
