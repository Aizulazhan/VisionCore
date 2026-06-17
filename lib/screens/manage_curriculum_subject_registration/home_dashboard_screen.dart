import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/registration.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/registration_service.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<HomeDashboardScreen>
    with TickerProviderStateMixin {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  late AnimationController _bannerController;
  late AnimationController _cardsController;
  late Animation<double> _bannerFade;
  late Animation<Offset> _bannerSlide;
  late Animation<double> _cardsFade;

  @override
  void initState() {
    super.initState();

    // Live clock
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    // Banner animation
    _bannerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bannerFade = CurvedAnimation(
      parent: _bannerController,
      curve: Curves.easeOut,
    );
    _bannerSlide =
        Tween<Offset>(begin: const Offset(0, -0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _bannerController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Cards animation
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _cardsFade = CurvedAnimation(
      parent: _cardsController,
      curve: Curves.easeOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bannerController.forward();
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _cardsController.forward();
      });
      Provider.of<RegistrationService>(
        context,
        listen: false,
      ).seedInitialSubjects();
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _bannerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m:$s $period';
  }

  String _formatDate(DateTime dt) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'registrar':
        return 'Registrar';
      case 'pusat_adab':
        return 'Pusat Adab';
      case 'treasury':
        return 'Treasury';
      default:
        return 'Student';
    }
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'registrar':
        return const Color(0xFF7C3AED);
      case 'pusat_adab':
        return const Color(0xFF0EA5E9);
      case 'treasury':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF00ACB8);
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.logout, color: Colors.red),
            const SizedBox(width: 10),
            Text(
              'Confirm Logout',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to log out of VisionCore?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.outfit(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthService>(context, listen: false).signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Logout',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationsPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        minChildSize: 0.3,
        builder: (_, controller) => Consumer<NotificationService>(
          builder: (context, notificationService, _) {
            final notifications = notificationService.notifications;
            final unreadCount = notificationService.unreadCount;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(
                        Icons.notifications_active,
                        color: Color(0xFF003D7C),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Notifications',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF003D7C),
                        ),
                      ),
                      const Spacer(),
                      if (notifications.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF003D7C),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$unreadCount New',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: notifications.isEmpty
                        ? Center(
                            child: Text(
                              'No notifications yet.',
                              style: GoogleFonts.inter(color: Colors.grey[600]),
                            ),
                          )
                        : ListView.separated(
                            controller: controller,
                            itemCount: notifications.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final notification = notifications[index];
                              return _buildNotifCard(
                                icon: notification.type == 'warning'
                                    ? Icons.warning_amber_rounded
                                    : notification.type == 'error'
                                    ? Icons.error_outline
                                    : Icons.notifications,
                                iconColor: notification.type == 'warning'
                                    ? const Color(0xFFFFA000)
                                    : notification.type == 'error'
                                    ? Colors.red
                                    : const Color(0xFF003D7C),
                                title: notification.title,
                                body: notification.body,
                                time: notification.timeAgo,
                                isNew: !notification.isRead,
                              );
                            },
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

  Widget _buildNotifCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
    required String time,
    required bool isNew,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isNew
            ? const Color(0xFF003D7C).withValues(alpha: 0.04)
            : Colors.grey[50],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNew
              ? const Color(0xFF003D7C).withValues(alpha: 0.12)
              : Colors.grey.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: const Color(0xFF003D7C),
                        ),
                      ),
                    ),
                    if (isNew)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF00ACB8),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  time,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF003D7C)),
        ),
      );
    }

    final roleLabel = _roleLabel(user.role);
    final roleColor = _roleColor(user.role);
    final isStudent = user.role == 'student';
    final avatarInitials = user.name
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0] : '')
        .join()
        .toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ═══════════════════════ WELCOME BANNER ═══════════════════════
          SliverToBoxAdapter(
            child: SlideTransition(
              position: _bannerSlide,
              child: FadeTransition(
                opacity: _bannerFade,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 0),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF003D7C),
                        Color(0xFF006B80),
                        Color(0xFF00ACB8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(36),
                      bottomRight: Radius.circular(36),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top action bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'VisionCore',
                                    style: GoogleFonts.outfit(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    'Student Academic Portal',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  // Notification bell
                                  Consumer<NotificationService>(
                                    builder: (context, notificationService, _) {
                                      return _TopBarButton(
                                        icon: Icons.notifications_outlined,
                                        badgeCount:
                                            notificationService.unreadCount,
                                        onTap: () =>
                                            _showNotificationsPanel(context),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  // Logout
                                  _TopBarButton(
                                    icon: Icons.logout,
                                    onTap: () => _showLogoutDialog(context),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Welcome section
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar
                              Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.15),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    width: 2.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    avatarInitials,
                                    style: GoogleFonts.outfit(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Name & role
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Welcome, ',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        const Text(
                                          '👋',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      user.name.toUpperCase(),
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.3,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    // Role badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.25,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        roleLabel,
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    // Quick actions row
                                    Row(
                                      children: [
                                        _BannerActionChip(
                                          label: 'My Profile',
                                          icon: Icons.person_outline,
                                          onTap: () => Navigator.pushNamed(
                                            context,
                                            '/profile',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _BannerActionChip(
                                          label: 'Change Password',
                                          icon: Icons.lock_reset,
                                          onTap: () => Navigator.pushNamed(
                                            context,
                                            '/profile',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Info row: Matric ID | Date & Time
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.badge_outlined,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  user.matricId,
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today,
                                          color: Colors.white70,
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _formatDate(_now),
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.access_time,
                                          color: Colors.white,
                                          size: 12,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _formatTime(_now),
                                          style: GoogleFonts.outfit(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ═══════════════════════ STATUS BADGES (students only) ═══════════════════════
          if (isStudent)
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _cardsFade,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatusBadge(
                          label: 'Conduct Status',
                          value: user.statusAdab,
                          icon: user.statusAdab == 'Cleared'
                              ? Icons.verified_user
                              : Icons.gpp_bad,
                          isGood: user.statusAdab == 'Cleared',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatusBadge(
                          label: 'Fee Status',
                          value: user.statusFee,
                          icon: user.statusFee == 'Paid'
                              ? Icons.check_circle
                              : Icons.warning_amber,
                          isGood: user.statusFee == 'Paid',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ═══════════════════════ STATS ROW (students only) ═══════════════════════
          if (isStudent)
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _cardsFade,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: StreamBuilder<List<Registration>>(
                    stream: Provider.of<RegistrationService>(
                      context,
                      listen: false,
                    ).getRegisteredSubjectsStream(user.uid),
                    builder: (context, snapshot) {
                      int totalCredits = 0;
                      int coursesCount = 0;
                      if (snapshot.hasData && snapshot.data != null) {
                        coursesCount = snapshot.data!.length;
                        for (var r in snapshot.data!) {
                          totalCredits += r.creditHours;
                        }
                      }
                      return Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: 'Registered Credits',
                              value: '$totalCredits',
                              suffix: '/ 20 CR',
                              icon: Icons.menu_book_outlined,
                              color: const Color(0xFFFFA000),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: 'Active Subjects',
                              value: '$coursesCount',
                              suffix: 'Courses',
                              icon: Icons.fact_check_outlined,
                              color: const Color(0xFF00ACB8),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: 'Credit Load',
                              value: totalCredits >= 15
                                  ? 'Full'
                                  : (totalCredits >= 9 ? 'Normal' : 'Low'),
                              icon: Icons.speed_outlined,
                              color: totalCredits >= 15
                                  ? Colors.green
                                  : (totalCredits >= 9
                                        ? const Color(0xFF003D7C)
                                        : Colors.orange),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

          // ═══════════════════════ SECTION TITLE ═══════════════════════
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _cardsFade,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 14),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 22,
                      decoration: BoxDecoration(
                        color: roleColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Your Menus as',
                      style: GoogleFonts.outfit(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A2B4A),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      roleLabel.toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: roleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ═══════════════════════ MENU GRID ═══════════════════════
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.92,
              children: _buildMenuItems(context, user.role),
            ),
          ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context, String role) {
    if (role == 'student') {
      return [
        _MenuCard(
          title: 'Module Booking',
          subtitle: 'Enroll in subjects',
          icon: Icons.event_available_outlined,
          gradientColors: [const Color(0xFF003D7C), const Color(0xFF0057B8)],
          emoji: '📚',
          onTap: () => Navigator.pushNamed(context, '/register-subjects'),
        ),
        _MenuCard(
          title: 'Curriculum',
          subtitle: 'Subject Registration',
          icon: Icons.groups_outlined,
          gradientColors: [const Color(0xFF00838F), const Color(0xFF00ACB8)],
          emoji: '🏆',
          onTap: () => Navigator.pushNamed(context, '/curriculum-subjects'),
        ),
        _MenuCard(
          title: 'Tuition Fee',
          subtitle: 'Billing & payment',
          icon: Icons.account_balance_wallet_outlined,
          gradientColors: [const Color(0xFFF59E0B), const Color(0xFFFFA000)],
          emoji: '💳',
          onTap: () => Navigator.pushNamed(context, '/tuition-fee'),
        ),
        _MenuCard(
          title: 'Credit Claim',
          subtitle: 'Transfer & APEL',
          icon: Icons.history_edu_outlined,
          gradientColors: [const Color(0xFF7C3AED), const Color(0xFF9333EA)],
          emoji: '📋',
          onTap: () => Navigator.pushNamed(context, '/credit-claiming'),
        ),
        _MenuCard(
          title: 'My Subjects',
          subtitle: 'View & drop courses',
          icon: Icons.assignment_turned_in_outlined,
          gradientColors: [const Color(0xFF059669), const Color(0xFF10B981)],
          emoji: '✅',
          onTap: () => Navigator.pushNamed(context, '/registered-subjects'),
        ),
        _MenuCard(
          title: 'My Profile',
          subtitle: 'Account settings',
          icon: Icons.manage_accounts_outlined,
          gradientColors: [const Color(0xFFDB2777), const Color(0xFFEC4899)],
          emoji: '👤',
          onTap: () => Navigator.pushNamed(context, '/profile'),
        ),
      ];
    } else if (role == 'registrar') {
      return [
        _MenuCard(
          title: 'Manage Subjects',
          subtitle: 'Add, edit, or remove',
          icon: Icons.library_books_outlined,
          gradientColors: [const Color(0xFF003D7C), const Color(0xFF0057B8)],
          emoji: '📖',
          onTap: () => Navigator.pushNamed(context, '/registrar-dashboard'),
        ),
        _MenuCard(
          title: 'My Profile',
          subtitle: 'Account settings',
          icon: Icons.manage_accounts_outlined,
          gradientColors: [const Color(0xFF7C3AED), const Color(0xFF9333EA)],
          emoji: '👤',
          onTap: () => Navigator.pushNamed(context, '/profile'),
        ),
      ];
    } else if (role == 'pusat_adab') {
      return [
        _MenuCard(
          title: 'Student Conduct',
          subtitle: 'Manage student records',
          icon: Icons.gavel_outlined,
          gradientColors: [const Color(0xFF0EA5E9), const Color(0xFF0284C7)],
          emoji: '⚖️',
          onTap: () => Navigator.pushNamed(context, '/pusat-adab-dashboard'),
        ),
        _MenuCard(
          title: 'My Profile',
          subtitle: 'Account settings',
          icon: Icons.manage_accounts_outlined,
          gradientColors: [const Color(0xFF7C3AED), const Color(0xFF9333EA)],
          emoji: '👤',
          onTap: () => Navigator.pushNamed(context, '/profile'),
        ),
      ];
    } else if (role == 'treasury') {
      return [
        _MenuCard(
          title: 'Fee Management',
          subtitle: 'Manage student payments',
          icon: Icons.account_balance_outlined,
          gradientColors: [const Color(0xFFD97706), const Color(0xFFF59E0B)],
          emoji: '💰',
          onTap: () => Navigator.pushNamed(context, '/treasury-dashboard'),
        ),
        _MenuCard(
          title: 'My Profile',
          subtitle: 'Account settings',
          icon: Icons.manage_accounts_outlined,
          gradientColors: [const Color(0xFF7C3AED), const Color(0xFF9333EA)],
          emoji: '👤',
          onTap: () => Navigator.pushNamed(context, '/profile'),
        ),
      ];
    }
    return [];
  }
}

// ════════════════════════════════════════════════
// Supporting Widgets
// ════════════════════════════════════════════════

class _TopBarButton extends StatelessWidget {
  final IconData icon;
  final int? badgeCount;
  final VoidCallback onTap;

  const _TopBarButton({
    required this.icon,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          if (badgeCount != null && badgeCount! > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFA000),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BannerActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _BannerActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 12),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isGood;

  const _StatusBadge({
    required this.label,
    required this.value,
    required this.icon,
    required this.isGood,
  });

  @override
  Widget build(BuildContext context) {
    final color = isGood ? const Color(0xFF059669) : const Color(0xFFDC2626);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? suffix;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    this.suffix,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A2B4A),
                  ),
                ),
                if (suffix != null)
                  TextSpan(
                    text: ' $suffix',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[500]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final String emoji;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.emoji,
    required this.onTap,
  });

  @override
  State<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<_MenuCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTapDown: (_) => _hoverController.forward(),
        onTapUp: (_) {
          _hoverController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _hoverController.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: widget.gradientColors.first.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gradient top accent
              Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: widget.gradientColors),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(22),
                    topRight: Radius.circular(22),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Icon circle
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: widget.gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: widget.gradientColors.first.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(widget.icon, color: Colors.white, size: 24),
                      ),
                      // Labels
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A2B4A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
