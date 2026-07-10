import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'symptom_result_screen.dart';

class SymptomInputScreen extends StatefulWidget {
  const SymptomInputScreen({super.key});

  @override
  State<SymptomInputScreen> createState() => _SymptomInputScreenState();
}

class _SymptomInputScreenState extends State<SymptomInputScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String _loadingMessage = 'Analyzing text patterns...';
  String? _error;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  final List<String> _quickTags = [
    'Feeling anxious',
    'Struggled to sleep',
    'Exhausted from work',
    'Feeling lonely',
    'Sad for no reason',
    'Under a lot of pressure',
    'Exhausted and tired',
    'Feeling hopeless',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _analyzeSymptoms() async {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length < 10) {
      setState(() {
        _error = 'Please write at least 10 characters to describe your feelings.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _loadingMessage = 'Mapping emotional patterns...';
    });

    try {
      final response = await ApiService().post('/symptom/analyze', data: {'text': text});

      if (mounted) {
        final data = response.data as Map<String, dynamic>;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SymptomResultScreen(
              symptomData: data,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to analyze symptoms. Please check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _addTag(String tag) {
    setState(() {
      if (_controller.text.isEmpty) {
        _controller.text = tag;
      } else {
        _controller.text = '${_controller.text.trim()} and $tag';
      }
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
      _error = null;
    });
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
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            // Custom Header Block (approx 20%)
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
                                'STEP 2',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white.withOpacity(.6),
                                  letterSpacing: 2.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Behavioral Analysis',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -.3,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 38), // spacer
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Content
            Expanded(
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: brand),
                          const SizedBox(height: 20),
                          Text(
                            _loadingMessage,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textDark,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'How are you feeling today?',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Describe your thoughts, physical feelings, or journals below. MindBloom\'s NLP analyzer will map key keywords to suggest structured therapies.',
                            style: TextStyle(fontSize: 13, color: textMid, height: 1.4),
                          ),
                          const SizedBox(height: 20),

                          // Text input box
                          Container(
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
                            child: TextField(
                              controller: _controller,
                              maxLines: 8,
                              style: const TextStyle(fontSize: 14, color: textDark),
                              decoration: InputDecoration(
                                hintText: 'Start writing about your day, stressors, or sleep quality...',
                                hintStyle: TextStyle(color: textMid.withOpacity(0.5)),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(18),
                              ),
                              onChanged: (val) {
                                if (_error != null && val.trim().length >= 10) {
                                  setState(() => _error = null);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 10),

                          if (_error != null) ...[
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Text(
                                _error!,
                                style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          // Quick tags header
                          const Text(
                            'Quick Phrases',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Wrap of quick tags
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _quickTags.map((tag) {
                              return GestureDetector(
                                onTap: () => _addTag(tag),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: border),
                                  ),
                                  child: Text(
                                    tag,
                                    style: const TextStyle(fontSize: 12, color: textMid, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 40),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _analyzeSymptoms,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brand,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 2,
                              ),
                              child: const Text(
                                'Analyze Feelings',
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
      ),
    );
  }
}
