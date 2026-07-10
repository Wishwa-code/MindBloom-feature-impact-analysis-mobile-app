import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../services/impact_service.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/trend_chart.dart';
import '../root_scaffold.dart';

class BehavioralAnalysisScreen extends StatefulWidget {
  final Map<String, dynamic>? pendingAssessment;
  final String? pendingJournalText;
  final String? highlightSymptomId;

  const BehavioralAnalysisScreen({
    super.key,
    this.pendingAssessment,
    this.pendingJournalText,
    this.highlightSymptomId,
  });

  @override
  State<BehavioralAnalysisScreen> createState() => _BehavioralAnalysisScreenState();
}

class _BehavioralAnalysisScreenState extends State<BehavioralAnalysisScreen> {
  bool _isLoading = true;
  String? _error;
  List<dynamic> _symptomHistory = [];
  Map<String, dynamic>? _activeAnalysis;
  bool _hasNavigatedToDetail = false;

  // Impact Analysis / Dashboard fields
  Map<String, dynamic> _dashboard = {};
  Map<String, dynamic> _insights = {};
  Map<String, dynamic> _monthlyReport = {};
  Map<String, dynamic> _chartsData = {};

  // Active Plan / Shared Preferences fields
  String? _activePlanTitle;
  int _activePlanDay = 1;
  int _activePlanProgress = 0;
  double _planWellnessScore = 0.0;   // 0.0 – 1.0 — based on total activities done across all days
  int _completedPlansCount = 0;      // how many 7-day plans have been finished

  @override
  void initState() {
    super.initState();
    _initFlow();
  }

  Future<void> _initFlow() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // 1. Fetch History
      final historyRes = await ApiService().get('/symptom/history');
      final list = historyRes.data['symptoms'] as List<dynamic>? ?? [];

      setState(() {
        _symptomHistory = list;
      });

      // 2. Fetch Impact/Dashboard metrics
      await _loadImpactData();

      // 3. Check if we need to run a new analysis
      if (widget.pendingAssessment != null) {
        await _runAssessmentAnalysis(widget.pendingAssessment!);
      } else if (widget.pendingJournalText != null && widget.pendingJournalText!.isNotEmpty) {
        await _runSymptomAnalysis(widget.pendingJournalText!);
      } else if (widget.highlightSymptomId != null) {
        final found = list.firstWhere(
          (s) => s['_id'] == widget.highlightSymptomId,
          orElse: () => null,
        );
        if (found != null) {
          setState(() {
            _activeAnalysis = found;
          });
        }
      } else if (list.isNotEmpty) {
        setState(() {
          _activeAnalysis = list.first;
        });
      }

      setState(() {
        _isLoading = false;
      });

      // 4. Trigger auto-navigation to detail screen if we have an active analysis from route
      if ((widget.pendingAssessment != null || widget.pendingJournalText != null || widget.highlightSymptomId != null) && !_hasNavigatedToDetail) {
        _hasNavigatedToDetail = true;
        if (_activeAnalysis != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SymptomAnalysisDetailScreen(
                  analysis: _activeAnalysis!,
                ),
              ),
            );
          });
        }
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load analysis logs';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadImpactData() async {
    try {
      final dashboardRes = await ImpactService.getDashboard();
      final insightsRes  = await ImpactService.getInsights();
      final reportRes    = await ImpactService.getMonthlyReport();
      final chartsRes    = await ImpactService.getCharts();

      final prefs = await SharedPreferences.getInstance();
      final planTitle    = prefs.getString('activePlanTitle');
      final planDay      = prefs.getInt('activePlanDay') ?? 1;
      final planProgress = prefs.getInt('activePlanProgress') ?? 0;

      // Total activities completed across the entire current 7-day plan:
      // Each day has 3 activities → max = 7 × 3 = 21
      final totalDone = ((planDay - 1) * 3) + planProgress;
      final wellnessScore = (totalDone / 21.0).clamp(0.0, 1.0);

      // Completed plans contribute +14% floor each (each full plan = 21/21 activities)
      final completedList = prefs.getStringList('completedPlansList') ?? [];

      setState(() {
        _dashboard           = dashboardRes['data'] ?? {};
        _insights            = insightsRes['data']  ?? {};
        _monthlyReport       = reportRes['data']    ?? {};
        _chartsData          = chartsRes['data']    ?? {};
        _activePlanTitle     = planTitle;
        _activePlanDay       = planDay;
        _activePlanProgress  = planProgress;
        _planWellnessScore   = wellnessScore;
        _completedPlansCount = completedList.length;
      });
    } catch (e) {
      debugPrint('Error loading impact/progress data: $e');
    }
  }

  Future<void> _runAssessmentAnalysis(Map<String, dynamic> assessment) async {
    final type = assessment['type'] ?? 'clinical';
    final score = assessment['score'] ?? 0;
    final riskLevel = assessment['riskLevel'] ?? 'mild';
    final message = assessment['message'] ?? '';

    final text = 'I completed a $type screening. I scored $score. Classification risk level is $riskLevel. Core symptoms indicated: $message.';
    await _runSymptomAnalysis(text, assessmentId: assessment['_id']);
  }

  Future<void> _runSymptomAnalysis(String text, {String? assessmentId}) async {
    try {
      final res = await ApiService().post('/symptom/analyze', data: {'text': text});
      final symptomData = res.data;

      if (symptomData['success'] == true) {
        if (assessmentId != null && symptomData['symptomId'] != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('link_$assessmentId', symptomData['symptomId']);
        }

        // Reload history
        final historyRes = await ApiService().get('/symptom/history');
        final list = historyRes.data['symptoms'] as List<dynamic>? ?? [];

        setState(() {
          _symptomHistory = list;
          _activeAnalysis = list.firstWhere(
            (s) => s['_id'] == symptomData['symptomId'],
            orElse: () => {
              '_id': symptomData['symptomId'],
              'text': text,
              'keywords': symptomData['keywords'] ?? [],
              'detectedIssue': symptomData['detectedIssue'] ?? 'general',
              'riskLevel': symptomData['riskLevel'] ?? 'low',
              'createdAt': DateTime.now().toIso8601String(),
            },
          );
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error running symptom analysis: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);
    const border = Color(0xFFDCE8E8);

    final showBack = widget.pendingAssessment != null || widget.pendingJournalText != null || widget.highlightSymptomId != null;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Behavioral Insights & Impact'),
        backgroundColor: brand,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: showBack,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: brand),
                  SizedBox(height: 16),
                  Text(
                    'Loading dashboard and insights...',
                    style: TextStyle(color: textMid, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _initFlow,
              color: brand,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Active Plan Progress
                    _buildSectionHeader('Current Wellness Plan & Mood Progress', textDark),
                    const SizedBox(height: 10),
                    _buildActivePlanProgressCard(textDark, textMid, border, brand),
                    const SizedBox(height: 24),

                    // Section 2: Metrics Grid
                    _buildSectionHeader('Overall Wellness Metrics Averages', textDark),
                    const SizedBox(height: 10),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        SummaryCard(
                          title: 'Average Mood',
                          value: _dashboard['avgMood']?.toString() ?? '0.0',
                        ),
                        SummaryCard(
                          title: 'Average Stress',
                          value: _dashboard['avgStress']?.toString() ?? '0.0',
                        ),
                        SummaryCard(
                          title: 'Average Sleep',
                          value: _dashboard['avgSleep']?.toString() ?? '0.0',
                        ),
                        SummaryCard(
                          title: 'Total Records',
                          value: _dashboard['totalRecords']?.toString() ?? '0',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Plan Wellness Score — computed from plan adherence
                    _buildPlanWellnessBanner(textDark, textMid, border, brand),
                    const SizedBox(height: 24),

                    // Section 3: AI Insight
                    if (_insights['insight'] != null) ...[
                      InsightCard(
                        insight: _insights['insight']!.toString(),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Section 4: Monthly Summary Report
                    if (_monthlyReport['summary'] != null) ...[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.assignment_outlined, color: brand, size: 22),
                                SizedBox(width: 8),
                                Text(
                                  'Monthly Report Summary',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _monthlyReport['summary']!.toString(),
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: textMid,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Section 5: Trend Charts
                    _buildSectionHeader('Wellness Trends', textDark),
                    const SizedBox(height: 10),
                    TrendChart(
                      title: 'Mood Trend (higher is better)',
                      values: _chartsData['mood'] ?? [],
                    ),
                    const SizedBox(height: 10),
                    TrendChart(
                      title: 'Stress Trend (lower is better)',
                      values: _chartsData['stress'] ?? [],
                    ),
                    const SizedBox(height: 10),
                    TrendChart(
                      title: 'Sleep Trend (hours per night)',
                      values: _chartsData['sleep'] ?? [],
                    ),
                    const SizedBox(height: 24),

                    // Section 6: Historical Analysis Logs List
                    _buildSectionHeader('Behavioral Analysis History Logs', textDark),
                    const SizedBox(height: 10),
                    _symptomHistory.isEmpty
                        ? Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: border),
                            ),
                            child: const Center(
                              child: Text(
                                'No analysis logs yet. Take your first AI Check-In to generate one!',
                                style: TextStyle(color: textMid, fontSize: 13),
                              ),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: border),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _symptomHistory.length,
                              separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFEDF2F2)),
                              itemBuilder: (context, index) {
                                final item = _symptomHistory[index];
                                final date = DateTime.parse(item['createdAt'] ?? DateTime.now().toIso8601String()).toLocal();
                                final issue = item['detectedIssue'] ?? 'general';
                                final risk = item['riskLevel'] ?? 'low';

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: brand.withOpacity(0.08),
                                    child: const Icon(Icons.psychology, color: brand, size: 20),
                                  ),
                                  title: Text(
                                    '${issue.toString().toUpperCase()} ANALYSIS',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: textDark,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Date: ${date.month}/${date.day}/${date.year} • Risk: ${risk.toString().toUpperCase()}',
                                    style: TextStyle(fontSize: 11, color: textMid),
                                  ),
                                  trailing: const Icon(Icons.chevron_right, color: textMid, size: 18),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SymptomAnalysisDetailScreen(
                                          analysis: item,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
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

  Widget _buildPlanWellnessBanner(Color textDark, Color textMid, Color border, Color brand) {
    final pct = (_planWellnessScore * 100).toInt();
    final Color scoreColor;
    final String scoreLabel;
    if (pct >= 80) {
      scoreColor = const Color(0xFF2C8A4B);
      scoreLabel = 'Excellent';
    } else if (pct >= 50) {
      scoreColor = const Color(0xFFE8842B);
      scoreLabel = 'Good Progress';
    } else if (pct > 0) {
      scoreColor = const Color(0xFF174143);
      scoreLabel = 'Getting Started';
    } else {
      scoreColor = const Color(0xFF8BADB0);
      scoreLabel = 'No Active Plan';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: brand.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.self_improvement, size: 20, color: Color(0xFF174143)),
              const SizedBox(width: 8),
              Text(
                'Plan Wellness Score',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textDark),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scoreColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  scoreLabel,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: scoreColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _planWellnessScore,
                    minHeight: 12,
                    backgroundColor: const Color(0xFFEDF2F2),
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$pct%',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: scoreColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _statChip(
                Icons.calendar_today_outlined,
                _activePlanTitle != null ? 'Day $_activePlanDay / 7' : 'No plan active',
                textMid,
              ),
              const SizedBox(width: 10),
              _statChip(
                Icons.emoji_events_outlined,
                '$_completedPlansCount plan${_completedPlansCount == 1 ? '' : 's'} completed',
                textMid,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildActivePlanProgressCard(Color textDark, Color textMid, Color border, Color brand) {
    if (_activePlanTitle == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFF4A7274), size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No active wellness plan. Complete a check-in and activate a plan to track progress.',
                style: TextStyle(color: textMid, fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      );
    }

    final double progressPercent = _activePlanProgress / 3.0; // 3 steps per day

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
                'ACTIVE PLAN',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 1.2),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4EF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'In Progress',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF2C8A4B)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _activePlanTitle!,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textDark),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Day $_activePlanDay of 7',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textDark),
              ),
              Text(
                '${(progressPercent * 100).toInt()}% Done Today',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textMid),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progressPercent,
              backgroundColor: const Color(0xFFEDF2F2),
              valueColor: AlwaysStoppedAnimation<Color>(brand),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class SymptomAnalysisDetailScreen extends StatelessWidget {
  final Map<String, dynamic> analysis;

  const SymptomAnalysisDetailScreen({super.key, required this.analysis});

  Future<void> _activatePlan(BuildContext context, String planType, String planTitle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('activePlan', planType);
    await prefs.setString('activePlanTitle', planTitle);
    await prefs.setInt('activePlanDay', 1);
    await prefs.setInt('activePlanProgress', 0);
    await prefs.setString('connectedAssessmentId', analysis['_id'] ?? '');

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Activated $planTitle! Redirecting to plan tracker...'),
          backgroundColor: const Color(0xFF174143),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const RootScaffold(initialIndex: 2)),
        (route) => false,
      );
    }
  }

  Future<void> _callHelpline() async {
    final uri = Uri.parse('tel:1926');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  List<Map<String, String>> _getDetailedBehavioralIssues(List<dynamic> keywords, String text) {
    final List<Map<String, String>> issues = [];
    final textLower = text.toLowerCase();

    final Map<String, List<String>> keywordToIssues = {
      'hopeless': ['Hopelessness & Future Pessimism', 'Feeling that things will not improve; risk of negative expectancy bias.'],
      'worthless': ['Negative Self-Evaluation', 'Engaging in self-deprecating thoughts or feeling like a failure.'],
      'empty': ['Emotional Numbness / Void', 'Experiencing a lack of emotional response or feelings of inner emptiness.'],
      'sad': ['Persistent Low Mood', 'Experiencing ongoing feelings of sadness, sorrow, or melancholia.'],
      'depressed': ['Depressive Affect', 'Symptomatic expressions consistent with clinical low mood.'],
      'lonely': ['Social Isolation / Loneliness', 'Feelings of isolation or lack of supportive social connection.'],
      'tired': ['Psychomotor Fatigue', 'Experiencing low physical or mental energy, leading to task avoidance.'],
      'exhausted': ['Burnout / Vital Exhaustion', 'Near-complete depletion of adaptive reserves and emotional energy.'],
      'panic': ['Autonomic Hyperarousal', 'Surges of acute panic, fear, or physical adrenaline responses.'],
      'anxious': ['Cognitive Anxiety / Worry', 'Persistent apprehension, mental scanning for threats, or uneasiness.'],
      'worried': ['Catastrophizing / Worry', 'Repetitive negative thoughts about potential future threats.'],
      'fear': ['Threat Detection Bias', 'Heightened sensitivity to perceived threats or danger.'],
      'stress': ['High Allostatic Load', 'Chronic stress overwhelming immediate psychological coping capacities.'],
      'overwhelmed': ['Cognitive Overload', 'Feeling that daily demands exceed available psychological resources.'],
      'tense': ['Somatic Tension', 'Physical manifestation of stress through muscle tightness or stiffness.'],
      'insomnia': ['Sleep Architecture Disruption', 'Difficulty initiating or maintaining restorative sleep.'],
      'sleep': ['Sleep Disruption', 'Irregular sleep patterns affecting diurnal rhythms and recovery.'],
      'irritable': ['Affective Irritability', 'Heightened emotional sensitivity and lower thresholds for frustration.'],
      'angry': ['Anger Management / Frustration', 'Feelings of frustration or anger indicating high distress levels.'],
    };

    for (var k in keywords) {
      final keyStr = k.toString().toLowerCase();
      if (keywordToIssues.containsKey(keyStr)) {
        final pair = keywordToIssues[keyStr]!;
        if (!issues.any((element) => element['title'] == pair[0])) {
          issues.add({'title': pair[0], 'desc': pair[1]});
        }
      }
    }

    keywordToIssues.forEach((word, pair) {
      if (textLower.contains(word)) {
        if (!issues.any((element) => element['title'] == pair[0])) {
          issues.add({'title': pair[0], 'desc': pair[1]});
        }
      }
    });

    if (issues.isEmpty) {
      issues.add({
        'title': 'General Distressed State',
        'desc': 'Subtle indicators of emotional stress or cognitive fatigue detected in the check-in text.'
      });
    }

    return issues;
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);
    const border = Color(0xFFDCE8E8);

    final issue = analysis['detectedIssue']?.toString() ?? 'general';
    final risk = analysis['riskLevel']?.toString() ?? 'low';
    final keywords = analysis['keywords'] as List<dynamic>? ?? [];
    final textContent = analysis['text']?.toString() ?? '';

    final isSevere = risk.toLowerCase().contains('high') || risk.toLowerCase().contains('severe');
    final isDepression = issue.toLowerCase().contains('depress');

    final detectedIssues = _getDetailedBehavioralIssues(keywords, textContent);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Analysis Detail'),
        backgroundColor: brand,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${issue.toUpperCase()} ANALYSIS',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF174143)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSevere ? Colors.red.withOpacity(0.12) : const Color(0xFF4A7274).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Risk: ${risk.toUpperCase()}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      color: isSevere ? Colors.red : const Color(0xFF174143),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Excerpt Analyzed',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF4A7274)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    textContent,
                    style: TextStyle(fontSize: 12, color: textDark, height: 1.45, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Behavioral & Cognitive Issues Identified',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0D2B2D)),
            ),
            const SizedBox(height: 10),
            ...detectedIssues.map((issueItem) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.psychology_outlined, color: Color(0xFFB06A1F), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            issueItem['title']!,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0D2B2D)),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            issueItem['desc']!,
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF4A7274), height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 20),
            if (keywords.isNotEmpty) ...[
              const Text(
                'Extracted Sentiment Indicators',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0D2B2D)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: keywords.map((k) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF3F3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border),
                    ),
                    child: Text(
                      k.toString(),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF174143), fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
            if (isSevere && isDepression)
              _buildCrisisCard()
            else
              _buildPlanSelectionPanel(context, issue, brand, border, textDark, textMid),
          ],
        ),
      ),
    );
  }

  Widget _buildCrisisCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFECEB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text(
                'Safety Advisory',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Your screening results indicate severe levels of distress. Wellness plans are self-guided and not suitable for crisis management. Please reach out for professional support immediately.',
            style: TextStyle(color: Color(0xFF6B1D1D), fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _callHelpline,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone, size: 18),
                SizedBox(width: 8),
                Text('Call National Helpline (1926)', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanSelectionPanel(BuildContext context, String issue, Color brand, Color border, Color textDark, Color textMid) {
    String planType = 'general';
    String planTitle = 'General Wellness Plan';
    String planDesc = 'Build overall emotional resilience through daily breathing, guided nature meditation, and mental health journaling.';

    if (issue.toLowerCase().contains('anx')) {
      planType = 'anxiety';
      planTitle = 'Anxiety Relief Plan';
      planDesc = 'Calm your nervous system using horizontal 4-7-8 breathing exercises, grounding visual audio, and thought records.';
    } else if (issue.toLowerCase().contains('stress')) {
      planType = 'stress';
      planTitle = 'Stress Reduction Plan';
      planDesc = 'Mitigate work and daily stressors using Box Breathing, mental load auditing, and reflective journaling.';
    } else if (issue.toLowerCase().contains('sleep')) {
      planType = 'sleep';
      planTitle = 'Sleep Restoration Plan';
      planDesc = 'Wind down peacefully before bedtime with whole body scan meditations, breathing intervals, and gratitude logs.';
    } else if (issue.toLowerCase().contains('depress')) {
      planType = 'depression';
      planTitle = 'Depression Support Plan';
      planDesc = 'Gently build activation and mood lifting routines through daily gratitude journals and simple lotus meditations.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recommended Wellness Program',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0D2B2D)),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: brand.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.assignment_turned_in, color: brand, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      planTitle,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                planDesc,
                style: TextStyle(fontSize: 12, color: textMid, height: 1.45),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => _activatePlan(context, planType, planTitle),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brand,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text(
                  'Activate 7-Day Plan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
