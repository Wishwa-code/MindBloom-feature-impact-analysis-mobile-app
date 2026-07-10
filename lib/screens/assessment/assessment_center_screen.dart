import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import 'phq9_screen.dart';
import 'gad7_screen.dart';
import 'assessment_home.dart';
import 'behavioral_analysis_screen.dart';

class AssessmentCenterScreen extends StatefulWidget {
  const AssessmentCenterScreen({super.key});

  @override
  State<AssessmentCenterScreen> createState() => _AssessmentCenterScreenState();
}

class _AssessmentCenterScreenState extends State<AssessmentCenterScreen> {
  bool _isLoading = true;
  String? _error;
  List<dynamic> _assessments = [];
  List<dynamic> _symptomHistory = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final historyRes = await ApiService().get('/assessment/history');
      final assessments = historyRes.data['assessments'] as List<dynamic>? ?? [];

      List<dynamic> symptoms = [];
      try {
        final symptomRes = await ApiService().get('/symptom/history');
        symptoms = symptomRes.data['symptoms'] as List<dynamic>? ?? [];
      } catch (e) {
        debugPrint('Failed to load symptom history: $e');
      }

      setState(() {
        _assessments = assessments;
        _symptomHistory = symptoms;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load assessment records';
        _isLoading = false;
      });
    }
  }

  // Returns matching symptom analysis ID if found in local prefs or by chronological proximity
  Future<String?> _findLinkedSymptomId(String assessmentId) async {
    final prefs = await SharedPreferences.getInstance();
    final localSymptomId = prefs.getString('link_$assessmentId');
    if (localSymptomId != null) return localSymptomId;

    // Fallback: match by date proximity (within 5 minutes)
    final assessment = _assessments.firstWhere((a) => a['_id'] == assessmentId, orElse: () => null);
    if (assessment == null) return null;

    final aTime = DateTime.parse(assessment['createdAt']).toUtc();
    for (var symptom in _symptomHistory) {
      final sTime = DateTime.parse(symptom['createdAt']).toUtc();
      final diff = sTime.difference(aTime).abs().inMinutes;
      if (diff < 5) {
        return symptom['_id'];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);
    const border = Color(0xFFDCE8E8);

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            elevation: 0,
            backgroundColor: brand,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Assessment Center',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  letterSpacing: -0.5,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  color: brand,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Text(
                  'Start New Diagnostic Phase',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                _buildNewAssessmentCard(
                  title: 'AI Journal Check-In',
                  desc: 'Answer free-text check-ins in your own words. Our neural network detects mental wellness stages.',
                  icon: Icons.auto_awesome_outlined,
                  color: const Color(0xFF5A7A66),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AssessmentHome()),
                    );
                    _loadData();
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your Assessment History',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: CircularProgressIndicator(color: brand),
                    ),
                  )
                else if (_error != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(_error!, style: const TextStyle(color: Colors.red)),
                    ),
                  )
                else if (_assessments.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: const Center(
                      child: Text(
                        'No assessments taken yet. Start a new assessment above!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textMid, fontSize: 13),
                      ),
                    ),
                  )
                else
                  ..._assessments.map((a) => _buildHistoryItem(context, a, border, textDark, textMid, brand)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewAssessmentCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDCE8E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0D2B2D),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF4A7274), height: 1.35),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF4A7274), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context,
    dynamic a,
    Color border,
    Color textDark,
    Color textMid,
    Color brand,
  ) {
    final type = a['type']?.toString() ?? 'Assessment';
    final score = a['score'] ?? 0;
    final riskLevel = a['riskLevel']?.toString() ?? 'Mild';
    final createdAt = a['createdAt'] != null
        ? DateTime.parse(a['createdAt']).toLocal().toString().substring(0, 16)
        : '';
    final assessmentId = a['_id'] ?? '';

    // Color code based on riskLevel
    Color riskColor = Colors.green;
    if (riskLevel.toLowerCase().contains('severe') || riskLevel.toLowerCase().contains('high')) {
      riskColor = Colors.red;
    } else if (riskLevel.toLowerCase().contains('moderate')) {
      riskColor = Colors.orange;
    } else if (riskLevel.toLowerCase().contains('mild')) {
      riskColor = Colors.blue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                type == 'PHQ9'
                    ? 'PHQ-9 Depression Screener'
                    : type == 'GAD7'
                        ? 'GAD-7 Anxiety Screener'
                        : 'AI Journal Check-In',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  riskLevel.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: riskColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Score: $score | Date: $createdAt',
                style: TextStyle(fontSize: 11.5, color: textMid),
              ),
              FutureBuilder<String?>(
                future: _findLinkedSymptomId(assessmentId),
                builder: (context, snapshot) {
                  final linkedId = snapshot.data;
                  if (linkedId != null) {
                    return TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: brand.withOpacity(0.08),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        // Navigate to Behavioral Analysis Screen details
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BehavioralAnalysisScreen(
                              highlightSymptomId: linkedId,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View Insights',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: brand,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.visibility_outlined, size: 12, color: brand),
                        ],
                      ),
                    );
                  } else {
                    return TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: const Color(0xFFF2A65A).withOpacity(0.15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () async {
                        // Trigger behavioral analysis via Step 2 Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BehavioralAnalysisScreen(
                              pendingAssessment: a as Map<String, dynamic>,
                            ),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Analyze Issues',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFB06A1F),
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(Icons.bolt, size: 12, color: Color(0xFFB06A1F)),
                        ],
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
