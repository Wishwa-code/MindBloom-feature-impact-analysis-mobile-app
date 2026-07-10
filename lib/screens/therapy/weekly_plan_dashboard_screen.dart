import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../assessment/assessment_center_screen.dart';
import 'session_player_screen.dart';

class WeeklyPlanDashboardScreen extends StatefulWidget {
  const WeeklyPlanDashboardScreen({super.key});

  @override
  State<WeeklyPlanDashboardScreen> createState() => _WeeklyPlanDashboardScreenState();
}

class _WeeklyPlanDashboardScreenState extends State<WeeklyPlanDashboardScreen> {
  bool _isLoading = true;
  String? _activePlan;
  String? _activePlanTitle;
  int _activePlanDay = 1;
  int _activePlanProgress = 0;
  String? _connectedAssessmentId;

  List<Map<String, dynamic>> _completedPlans = [];

  @override
  void initState() {
    super.initState();
    _loadPlanState();
  }

  Future<void> _loadPlanState() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();

    final activePlan = prefs.getString('activePlan');
    final activePlanTitle = prefs.getString('activePlanTitle');
    final activePlanDay = prefs.getInt('activePlanDay') ?? 1;
    final activePlanProgress = prefs.getInt('activePlanProgress') ?? 0;
    final connectedAssessmentId = prefs.getString('connectedAssessmentId');

    final archiveList = prefs.getStringList('completedPlansList') ?? [];
    final List<Map<String, dynamic>> parsedList = [];
    for (var item in archiveList) {
      try {
        parsedList.add(jsonDecode(item) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Failed to decode archived plan: $e');
      }
    }

    setState(() {
      _activePlan = activePlan;
      _activePlanTitle = activePlanTitle;
      _activePlanDay = activePlanDay;
      _activePlanProgress = activePlanProgress;
      _connectedAssessmentId = connectedAssessmentId;
      _completedPlans = parsedList.reversed.toList(); // Newest first
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);
    const border = Color(0xFFDCE8E8);

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(child: CircularProgressIndicator(color: brand)),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('My Wellness Plans'),
        backgroundColor: brand,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadPlanState,
        color: brand,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Section 1: Active/Ongoing Plan
              _buildSectionHeader('Ongoing Plan', textDark),
              const SizedBox(height: 10),
              _buildActivePlanSection(textDark, textMid, border, brand),
              const SizedBox(height: 24),

              // Section 2: Completed Plans History
              _buildSectionHeader('Completed Plans History', textDark),
              const SizedBox(height: 10),
              _buildCompletedPlansSection(textDark, textMid, border, brand),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: textDark,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildActivePlanSection(Color textDark, Color textMid, Color border, Color brand) {
    if (_activePlan == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            const Icon(Icons.assignment_outlined, size: 48, color: Color(0xFF98A6A4)),
            const SizedBox(height: 12),
            Text(
              'No Active Wellness Plan',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textDark),
            ),
            const SizedBox(height: 6),
            Text(
              'Generate a customized 7-Day Plan by taking a conversational AI Check-In assessment.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: textMid, height: 1.45),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AssessmentCenterScreen()),
                );
                _loadPlanState();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: brand,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 44),
              ),
              child: const Text('Go to Assessment Center', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }

    final double progressPercent = _activePlanProgress / 3.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: brand.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                _activePlanTitle!,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textDark),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: brand.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Day $_activePlanDay/7',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: brand),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Progress',
                style: TextStyle(fontSize: 12, color: textMid),
              ),
              Text(
                '${(progressPercent * 100).toInt()}%',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textDark),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progressPercent,
              backgroundColor: const Color(0xFFEDF2F2),
              valueColor: AlwaysStoppedAnimation<Color>(brand),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SinglePlanTrackerScreen(isActive: true),
                ),
              );
              _loadPlanState();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 44),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Open Plan Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedPlansSection(Color textDark, Color textMid, Color border, Color brand) {
    if (_completedPlans.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            const Icon(Icons.history, size: 40, color: Color(0xFF98A6A4)),
            const SizedBox(height: 12),
            Text(
              'No Completed Plans Yet',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
            ),
            const SizedBox(height: 4),
            Text(
              'Plans you finish in full (7 Days) will be saved in your records.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: textMid),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _completedPlans.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final plan = _completedPlans[index];
        final completedDate = DateTime.parse(plan['completedAt'] ?? DateTime.now().toIso8601String()).toLocal();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C8A4B).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.emoji_events_outlined, color: Color(0xFF2C8A4B), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan['planTitle'] ?? 'Wellness Plan',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Completed on: ${completedDate.month}/${completedDate.day}/${completedDate.year}',
                      style: TextStyle(fontSize: 11, color: textMid),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SinglePlanTrackerScreen(
                        isActive: false,
                        archiveData: plan,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEDF2F2),
                  foregroundColor: brand,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('View Summary', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SinglePlanTrackerScreen extends StatefulWidget {
  final bool isActive;
  final Map<String, dynamic>? archiveData;

  const SinglePlanTrackerScreen({
    super.key,
    required this.isActive,
    this.archiveData,
  });

  @override
  State<SinglePlanTrackerScreen> createState() => _SinglePlanTrackerScreenState();
}

class _SinglePlanTrackerScreenState extends State<SinglePlanTrackerScreen> {
  bool _isLoading = true;
  String? _activePlan;
  String? _activePlanTitle;
  int _activePlanDay = 1;
  int _activePlanProgress = 0;
  String? _connectedAssessmentId;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    if (widget.isActive) {
      setState(() => _isLoading = true);
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _activePlan = prefs.getString('activePlan');
        _activePlanTitle = prefs.getString('activePlanTitle');
        _activePlanDay = prefs.getInt('activePlanDay') ?? 1;
        _activePlanProgress = prefs.getInt('activePlanProgress') ?? 0;
        _connectedAssessmentId = prefs.getString('connectedAssessmentId');
        _isLoading = false;
      });
    } else {
      final data = widget.archiveData!;
      setState(() {
        _activePlan = data['planType'];
        _activePlanTitle = data['planTitle'];
        _activePlanDay = 7;
        _activePlanProgress = 3;
        _connectedAssessmentId = data['id'];
        _isLoading = false;
      });
    }
  }

  Future<void> _proceedToNextDay() async {
    if (!widget.isActive) return;
    final prefs = await SharedPreferences.getInstance();
    if (_activePlanDay < 7) {
      final nextDay = _activePlanDay + 1;
      await prefs.setInt('activePlanDay', nextDay);
      await prefs.setInt('activePlanProgress', 0);
      setState(() {
        _activePlanDay = nextDay;
        _activePlanProgress = 0;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome to Day $nextDay! Today\'s exercises are unlocked.'),
            backgroundColor: const Color(0xFF174143),
          ),
        );
      }
    }
  }

  Future<void> _archiveActivePlan() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> list = prefs.getStringList('completedPlansList') ?? [];

    final newArchive = {
      'id': _connectedAssessmentId ?? 'Plan-${DateTime.now().millisecondsSinceEpoch}',
      'planType': _activePlan!,
      'planTitle': _activePlanTitle!,
      'completedAt': DateTime.now().toIso8601String(),
    };

    list.add(jsonEncode(newArchive));
    await prefs.setStringList('completedPlansList', list);

    // Clear active plan
    await prefs.remove('activePlan');
    await prefs.remove('activePlanTitle');
    await prefs.remove('activePlanDay');
    await prefs.remove('activePlanProgress');
    await prefs.remove('connectedAssessmentId');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plan completed & archived to history! 🌱'),
          backgroundColor: Color(0xFF2C8A4B),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);
    const border = Color(0xFFDCE8E8);

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(child: CircularProgressIndicator(color: brand)),
      );
    }

    final isDayComplete = _activePlanProgress >= 3;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            elevation: 0,
            backgroundColor: brand,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _activePlanTitle ?? 'Wellness Plan',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              background: Container(
                decoration: const BoxDecoration(color: brand),
                padding: const EdgeInsets.only(left: 48, bottom: 48),
                alignment: Alignment.bottomLeft,
                child: _connectedAssessmentId != null
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Assessment ID: #${_connectedAssessmentId!.substring(0, _connectedAssessmentId!.length > 12 ? 12 : _connectedAssessmentId!.length)}',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      )
                    : const SizedBox(),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. Horizontal Day tracker
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '7-Day Progress Map',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textDark),
                          ),
                          Text(
                            widget.isActive ? 'Day $_activePlanDay of 7' : 'Completed 🌱',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: brand),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (index) {
                          final dayNum = index + 1;
                          final isCompleted = !widget.isActive || dayNum < _activePlanDay;
                          final isActive = widget.isActive && dayNum == _activePlanDay;

                          Color circleColor = const Color(0xFFEDF2F2);
                          Color textColor = textMid;
                          Widget centerWidget = Text('$dayNum', style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 12));

                          if (isCompleted) {
                            circleColor = const Color(0xFF2C8A4B).withOpacity(0.12);
                            textColor = const Color(0xFF2C8A4B);
                            centerWidget = const Icon(Icons.check, color: Color(0xFF2C8A4B), size: 14);
                          } else if (isActive) {
                            circleColor = brand;
                            textColor = Colors.white;
                            centerWidget = Text('$dayNum', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12));
                          }

                          return Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: circleColor,
                              shape: BoxShape.circle,
                              border: isActive ? Border.all(color: const Color(0xFFEAF4EF), width: 2) : null,
                            ),
                            child: Center(child: centerWidget),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Today's checklist / Archived checklist
                Text(
                  widget.isActive ? 'Today\'s Routine Activities' : 'Completed Activities Checklist',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textDark),
                ),
                const SizedBox(height: 12),
                _buildActivityTile(
                  index: 1,
                  title: 'Deep Breathing Session',
                  desc: 'A guided breath exercise to stabilize heart rate variability and calm neurological pathways.',
                  duration: 5,
                  icon: Icons.air,
                  isDone: !widget.isActive || _activePlanProgress >= 1,
                  border: border,
                  textDark: textDark,
                  textMid: textMid,
                ),
                const SizedBox(height: 10),
                _buildActivityTile(
                  index: 2,
                  title: 'Lotus Reflection Meditation',
                  desc: 'A serene mindfulness practice focusing on emotional grounding and grounding visual markers.',
                  duration: 5,
                  icon: Icons.self_improvement,
                  isDone: !widget.isActive || _activePlanProgress >= 2,
                  border: border,
                  textDark: textDark,
                  textMid: textMid,
                ),
                const SizedBox(height: 10),
                _buildActivityTile(
                  index: 3,
                  title: 'Gratitude Reflection Journal',
                  desc: 'Write down self-reflections to build cognitive restructuring and log thoughts.',
                  duration: 5,
                  icon: Icons.edit_note,
                  isDone: !widget.isActive || _activePlanProgress >= 3,
                  border: border,
                  textDark: textDark,
                  textMid: textMid,
                ),

                const SizedBox(height: 24),

                // 3. CTA Action buttons
                if (widget.isActive)
                  if (isDayComplete)
                    _activePlanDay == 7
                        ? Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4EF),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF2C8A4B).withOpacity(0.3)),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.emoji_events, color: Color(0xFFE8842B), size: 48),
                                const SizedBox(height: 12),
                                const Text(
                                  'Congratulations!',
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: textDark),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'You have successfully finished the entire 7-day program. Archive the plan now to save it in your history.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, color: textMid, height: 1.45),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _archiveActivePlan,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2C8A4B),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    minimumSize: const Size(double.infinity, 48),
                                  ),
                                  child: const Text('Complete & Archive Plan', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _proceedToNextDay,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2C8A4B),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Unlock Day ${_activePlanDay + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.lock_open, size: 18),
                                ],
                              ),
                            ),
                          )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SessionPlayerScreen(
                                planType: _activePlan!,
                                currentDay: _activePlanDay,
                                startProgressIndex: _activePlanProgress,
                              ),
                            ),
                          );
                          _loadState();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brand,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_activePlanProgress > 0 ? 'Resume Today\'s Session' : 'Start Today\'s Session',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            const Icon(Icons.play_arrow, size: 18),
                          ],
                        ),
                      ),
                    )
                else ...[
                  // Read only return button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: brand, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Back to Wellness Dashboard', style: TextStyle(color: brand, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile({
    required int index,
    required String title,
    required String desc,
    required int duration,
    required IconData icon,
    required bool isDone,
    required Color border,
    required Color textDark,
    required Color textMid,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDone ? const Color(0xFF2C8A4B).withOpacity(0.08) : const Color(0xFF174143).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isDone ? const Color(0xFF2C8A4B) : const Color(0xFF174143), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(desc, style: TextStyle(fontSize: 11, color: textMid, height: 1.35)),
                const SizedBox(height: 6),
                Text('$duration mins', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF174143))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          isDone
              ? const Icon(Icons.check_circle, color: Color(0xFF2C8A4B), size: 22)
              : const Icon(Icons.radio_button_unchecked, color: Colors.grey, size: 22),
        ],
      ),
    );
  }
}
