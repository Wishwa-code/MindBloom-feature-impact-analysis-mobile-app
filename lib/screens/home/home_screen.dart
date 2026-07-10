// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../auth/login_screen.dart';
import '../root_scaffold.dart';
import '../assessment/assessment_center_screen.dart';
import '../therapy/weekly_plan_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // ---- Design tokens (from the new UI) ----
  static const Color pine = Color(0xFF123332);
  static const Color teal = Color(0xFF1C4B47);
  static const Color heroBg = Color(0xFF033A3C); // matches hero image bg
  static const Color mist = Color(0xFFEDF3EE);
  static const Color mintIcon = Color(0xFFE4F0E9);
  static const Color amber = Color(0xFFF2A65A);
  static const Color amberDeep = Color(0xFFE8842B);
  static const Color muted = Color(0xFF6E8480);

  String userName = '';
  List<Map<String, dynamic>> recentActivities = [];
  bool loadingRecent = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
    loadRecentActivities();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('name') ?? 'User';
    });
  }

  Future<void> loadRecentActivities() async {
    setState(() => loadingRecent = true);
    try {
      final response = await ApiService().get('/activity/recent');
      final data = response.data;
      final List<dynamic> list = data['activities'] ?? [];
      setState(() {
        recentActivities = list.cast<Map<String, dynamic>>();
        loadingRecent = false;
      });
    } catch (e) {
      setState(() => loadingRecent = false);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mist,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadRecentActivities,
          color: teal,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildHeroCard(),
                const SizedBox(height: 26),
                _sectionTitle('Quick actions'),
                const SizedBox(height: 13),
                _buildQuickActionsRow(),
                const SizedBox(height: 26),
                _buildRecentHeader(),
                const SizedBox(height: 13),
                _buildRecentCard(),
                const SizedBox(height: 26),
                _buildWellnessTip(),
                const SizedBox(height: 18),
                _buildDisclaimer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER  (no emoji)
  // ============================================================
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $userName',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: pine,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'How are you feeling today?',
              style: TextStyle(fontSize: 13, color: muted),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [teal, Color(0xFF2E6560)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14123332),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Color(0xFFEAF4EF),
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: logout,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.black.withOpacity(0.05)),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: teal,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // HERO: quote card + image on the right
  //
  // Add your uploaded illustration to the project:
  //   1. Save it as  assets/images/hero_meditation.png
  //   2. In pubspec.yaml:
  //        flutter:
  //          assets:
  //            - assets/images/hero_meditation.png
  // ============================================================
  Widget _buildHeroCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 120),
        color: heroBg,
        child: Stack(
          children: [
            // Illustration fills the right side
            Positioned(
              top: 0,
              right: 0,
              bottom: 0,
              width: 200,
              child: Image.asset(
                'assets/images/hero_meditation.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
            ),
            // Fade so text stays readable
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.45, 0.65, 0.9],
                    colors: [
                      heroBg,
                      heroBg,
                      heroBg.withOpacity(0.55),
                      heroBg.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Quote only
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 150, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '“Small steps every day\nlead to big changes.”',
                    style: TextStyle(
                      color: Color(0xFFEAF4EF),
                      fontSize: 16,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 30,
                    height: 3,
                    decoration: BoxDecoration(
                      color: amber,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS — single row, no scrolling
  // Take Assessment | Latest Insights | Daily Progress | My Progress
  // ============================================================
  Widget _buildQuickActionsRow() {
    return Row(
      children: [
        Expanded(
          child: _actionTile(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Take\nAssessment',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AssessmentCenterScreen(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _actionTile(
            icon: Icons.auto_awesome_outlined,
            title: 'Latest\nInsights',
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const RootScaffold(initialIndex: 1),
                ),
                (route) => false,
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _actionTile(
            icon: Icons.bar_chart_rounded,
            title: 'Daily\nProgress',
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final activePlan = prefs.getString('activePlan');
              if (activePlan != null && context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SinglePlanTrackerScreen(isActive: true),
                  ),
                );
              } else if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RootScaffold(initialIndex: 2),
                  ),
                  (route) => false,
                );
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _actionTile(
            icon: Icons.flag_outlined,
            title: 'My\nProgress',
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const RootScaffold(initialIndex: 3),
                ),
                (route) => false,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F123332),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: mintIcon,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: teal, size: 22),
            ),
            const SizedBox(height: 9),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: Color(0xFF17322E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // RECENT ACTIVITY (last assessment / daily check-in)
  // ============================================================
  Widget _buildRecentHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sectionTitle('Recent activity'),
        GestureDetector(
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const RootScaffold(initialIndex: 1)),
              (route) => false,
            );
          },
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View all',
                style: TextStyle(
                  fontSize: 13,
                  color: teal,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 14, color: teal),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentCard() {
    if (loadingRecent) {
      return _whiteCard(
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: teal),
          ),
        ),
      );
    }

    if (recentActivities.isEmpty) {
      return _whiteCard(
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(color: mintIcon, shape: BoxShape.circle),
              child: const Icon(Icons.assignment_outlined, color: teal, size: 20),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'No activity yet. Start your first check-in.',
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x0F123332), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentActivities.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 1,
          color: const Color(0xFFEEF4F0),
          indent: 68,
        ),
        itemBuilder: (context, index) {
          final item = recentActivities[index];
          return _buildActivityRow(item);
        },
      ),
    );
  }

  Widget _buildActivityRow(Map<String, dynamic> item) {
    final type = (item['type'] ?? '').toString();
    final title = (item['title'] ?? '').toString();
    final subtitle = (item['subtitle'] ?? '').toString();
    final riskLevel = (item['riskLevel'] ?? '').toString();
    final timestamp = item['timestamp'];

    // Type-based icon & colour
    IconData icon;
    Color iconBg;
    Color iconColor;
    switch (type) {
      case 'assessment':
        icon = Icons.assignment_turned_in_outlined;
        iconBg = const Color(0xFFE4F0E9);
        iconColor = teal;
        break;
      case 'symptom_analysis':
        icon = Icons.psychology_outlined;
        iconBg = const Color(0xFFEDE8F5);
        iconColor = const Color(0xFF5B3C99);
        break;
      case 'checkin':
        icon = Icons.today_outlined;
        iconBg = const Color(0xFFFFF3E0);
        iconColor = amberDeep;
        break;
      default:
        icon = Icons.circle_outlined;
        iconBg = mintIcon;
        iconColor = teal;
    }

    // Risk badge colour
    Color riskColor = teal;
    switch (riskLevel.toLowerCase()) {
      case 'severe':
      case 'high':
        riskColor = const Color(0xFFD85A30);
        break;
      case 'moderate':
        riskColor = amberDeep;
        break;
      case 'mild':
        riskColor = const Color(0xFF639922);
        break;
      case 'minimal':
      case 'low':
        riskColor = const Color(0xFF0F6E56);
        break;
    }

    // Format date
    String formattedDate = '';
    if (timestamp != null) {
      final date = DateTime.tryParse(timestamp.toString())?.toLocal();
      if (date != null) {
        formattedDate = '${date.day}/${date.month}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      }
    }

    return GestureDetector(
      onTap: () {
        final targetIndex = (type == 'checkin') ? 0 : 1;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => RootScaffold(initialIndex: targetIndex)),
          (route) => false,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF17322E),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (formattedDate.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      formattedDate,
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (riskLevel.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  riskLevel[0].toUpperCase() + riskLevel.substring(1),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: riskColor),
                ),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: muted, size: 18),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // WELLNESS TIP
  // ============================================================
  Widget _buildWellnessTip() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Wellness tip'),
        const SizedBox(height: 13),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFDFEDE4), Color(0xFFE9F3EB)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: teal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.format_quote_rounded,
                  color: Color(0xFFEAF4EF),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Take a deep breath.\n',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(
                        text: 'You\u2019ve got this. One moment at a time.',
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: Color(0xFF17322E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // DISCLAIMER
  // ============================================================
  Widget _buildDisclaimer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: muted, size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'This app is not a substitute for professional medical advice.',
              style: TextStyle(
                color: muted.withOpacity(0.95),
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Shared helpers
  // ============================================================
  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: pine,
      ),
    );
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F123332),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}