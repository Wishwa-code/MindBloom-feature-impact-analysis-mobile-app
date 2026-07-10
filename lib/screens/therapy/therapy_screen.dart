import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class TherapyScreen extends StatefulWidget {
  final String selectedCategory;

  const TherapyScreen({
    super.key,
    this.selectedCategory = 'general',
  });

  @override
  State<TherapyScreen> createState() => _TherapyScreenState();
}

class _TherapyScreenState extends State<TherapyScreen> {
  bool _isLoading = true;
  String? _backendMessage;
  String? _error;

  // Local premium suggestions database
  final Map<String, List<Map<String, dynamic>>> _suggestions = {
    'anxiety': [
      {
        'title': '4-7-8 Breathing Technique',
        'desc': 'Inhale for 4 seconds, hold for 7 seconds, exhale for 8 seconds. This acts as a natural tranquilizer for the nervous system.',
        'duration': '5 mins',
        'icon': Icons.air_outlined,
      },
      {
        'title': '5-4-3-2-1 Grounding Method',
        'desc': 'Identify 5 things you see, 4 you can touch, 3 you hear, 2 you smell, and 1 you taste to pull yourself back to the present moment.',
        'duration': '10 mins',
        'icon': Icons.center_focus_strong_outlined,
      },
      {
        'title': 'Progressive Muscle Relaxation',
        'desc': 'Tense and then release each muscle group, starting from your toes up to your forehead, noting the difference in sensation.',
        'duration': '15 mins',
        'icon': Icons.accessibility_new_outlined,
      },
    ],
    'depression': [
      {
        'title': 'Behavioral Activation',
        'desc': 'Schedule one small, easily achievable positive activity (e.g. making your bed, short walk) to build positive momentum.',
        'duration': 'Daily',
        'icon': Icons.assignment_turned_in_outlined,
      },
      {
        'title': 'Daily Gratitude Log',
        'desc': 'Write down three specific things you are grateful for today. Focus on tiny details like the warmth of your coffee or a nice text.',
        'duration': '5 mins',
        'icon': Icons.favorite_border_rounded,
      },
      {
        'title': 'Safe Space Visualisation',
        'desc': 'Close your eyes and visualize a place where you feel completely safe, calm, and happy. Describe it to yourself in vivid detail.',
        'duration': '10 mins',
        'icon': Icons.wb_sunny_outlined,
      },
    ],
    'sleep': [
      {
        'title': 'Sleep Hygiene Audit',
        'desc': 'Ensure your room is cool, completely dark, and screen-free 45 minutes before sleep. Try reading a physical book instead.',
        'duration': 'Nightly',
        'icon': Icons.check_circle_outline_rounded,
      },
      {
        'title': 'Guided Wind Down',
        'desc': 'Focus on slow belly breathing while counting down from 100 with each out-breath, relaxing your body deeper on every count.',
        'duration': '15 mins',
        'icon': Icons.bedtime_outlined,
      },
      {
        'title': 'Whole Body Scan',
        'desc': 'Direct your awareness slowly through your body, noticing any areas of physical tension and consciously letting them go.',
        'duration': '20 mins',
        'icon': Icons.airline_seat_flat_angled_outlined,
      },
    ],
    'stress': [
      {
        'title': 'Box Breathing Exercise',
        'desc': 'Inhale for 4s, hold for 4s, exhale for 4s, hold for 4s. Repeat for several cycles to rapidly reduce stress hormones.',
        'duration': '4 mins',
        'icon': Icons.grid_3x3_outlined,
      },
      {
        'title': 'Time & Task Audit',
        'desc': 'Write down all current tasks, categorize them by priority, and delegate or remove tasks that are not urgent or important.',
        'duration': '15 mins',
        'icon': Icons.query_builder_outlined,
      },
      {
        'title': 'Mindful Nature Pause',
        'desc': 'Spend a few minutes observing the sky, trees, or wind without judging or naming them. Feel the space and peace in nature.',
        'duration': '10 mins',
        'icon': Icons.yard_outlined,
      },
    ],
    'general': [
      {
        'title': 'Daily Mindful Walk',
        'desc': 'Take a 10-minute walk focusing purely on the physical sensations of your feet hitting the ground and the air on your skin.',
        'duration': '10 mins',
        'icon': Icons.directions_walk_outlined,
      },
      {
        'title': 'Hydration & Nutrition Check',
        'desc': 'Ensure you drink at least 8 glasses of water today. Physical dehydration often mimics cognitive stress or fatigue.',
        'duration': 'All day',
        'icon': Icons.local_drink_outlined,
      },
      {
        'title': 'Light Stretching Session',
        'desc': 'Gentle neck rolls, shoulder shrugs, and forward bends to release accumulated desk tension and boost blood flow.',
        'duration': '8 mins',
        'icon': Icons.self_improvement_outlined,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _fetchTherapyData();
  }

  Future<void> _fetchTherapyData() async {
    try {
      final response = await ApiService().get('/therapy');
      if (mounted) {
        final data = response.data as Map<String, dynamic>;
        setState(() {
          _backendMessage = data['message'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _backendMessage = 'Therapy Suggestions (Offline mode)';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);
    const border = Color(0xFFDCE8E8);

    final cat = widget.selectedCategory.toLowerCase();
    final list = _suggestions[cat] ?? _suggestions['general']!;

    return Scaffold(
      backgroundColor: bg,
      body: Column(
        children: [
          // Header Block
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: brand,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.maybePop(context),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.14),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: Colors.white.withOpacity(.22)),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 15),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              'STEP 3',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withOpacity(.6),
                                letterSpacing: 2.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Suggested Steps & Plan',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -.3,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 38),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable Plan Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Info banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    decoration: BoxDecoration(
                      color: brand.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: brand.withOpacity(0.12)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, color: brand),
                        const SizedBox(width: 12),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: 'Custom plan generated for ',
                              style: const TextStyle(color: textMid, fontSize: 13),
                              children: [
                                TextSpan(
                                  text: widget.selectedCategory.toUpperCase(),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: brand),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Backend status chip
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Center(child: CircularProgressIndicator(color: brand)),
                    )
                  else if (_backendMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_done_outlined, color: Colors.green, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Backend Sync: $_backendMessage',
                              style: const TextStyle(fontSize: 12, color: textMid, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Suggestions list
                  const Text(
                    'Step-by-Step Activities',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...list.map((item) {
                    final title = item['title'] as String;
                    final desc = item['desc'] as String;
                    final dur = item['duration'] as String;
                    final icon = item['icon'] as IconData;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: border),
                        boxShadow: [
                          BoxShadow(
                            color: brand.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: brand.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(icon, color: brand, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: textDark,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: brand.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        dur,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: brand,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  desc,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: textMid,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 40),

                  // Complete CTA
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        // Pop all screens back to the root bottom navigation scaffold
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brand,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                      child: const Text(
                        'Return to Dashboard',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
