import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class SessionPlayerScreen extends StatefulWidget {
  final String planType;
  final int currentDay;
  final int startProgressIndex;

  const SessionPlayerScreen({
    super.key,
    required this.planType,
    required this.currentDay,
    required this.startProgressIndex,
  });

  @override
  State<SessionPlayerScreen> createState() => _SessionPlayerScreenState();
}

class _SessionPlayerScreenState extends State<SessionPlayerScreen> with TickerProviderStateMixin {
  int _currentPhase = 1; // 1: Breathing, 2: Meditation, 3: Journaling
  int _timeLeft = 10; // 10 seconds per phase for fast testing and responsive feel
  Timer? _timer;
  bool _timerRunning = false;
  final TextEditingController _journalController = TextEditingController();
  bool _isSubmitting = false;

  // Animation controller for breathing pulse
  late AnimationController _breathController;
  late Animation<double> _breathAnimation;

  @override
  void initState() {
    super.initState();
    _currentPhase = widget.startProgressIndex + 1;
    if (_currentPhase > 3) _currentPhase = 1;

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _breathAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    _journalController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 10; // Reset timer for the phase
    _timerRunning = true;

    if (_currentPhase == 1) {
      _breathController.repeat(reverse: true);
    } else {
      _breathController.stop();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _timerRunning = false;
          _timer?.cancel();
        }
      });
    });
  }

  Future<void> _nextPhase() async {
    _timer?.cancel();
    if (_currentPhase < 3) {
      // Move to next phase and update local progress
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('activePlanProgress', _currentPhase);

      setState(() {
        _currentPhase++;
      });
      _startTimer();
    } else {
      // Finish Session
      await _submitSessionCompletion();
    }
  }

  Future<void> _submitSessionCompletion() async {
    setState(() => _isSubmitting = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. Submit daily check-in API call to feed Step 4 dashboard
      await ApiService().post('/checkin/submit', data: {
        'mood': _getMoodFromPlan(widget.planType),
        'sleepHours': 8,
        'screenTime': 2,
        'stressLevel': widget.planType == 'anxiety' || widget.planType == 'stress' ? 2 : 1,
        'exercised': true,
        'meditated': true,
        'notes': _journalController.text.trim().isNotEmpty 
            ? _journalController.text.trim()
            : 'Completed Day ${widget.currentDay} of ${widget.planType} plan.',
      });

      // 2. Update local state — mark today's progress as fully complete
      await prefs.setInt('activePlanProgress', 3);

      // 3. XP — award 50 XP for completing all 3 activities in one day
      final currentPoints = prefs.getInt('xpPoints') ?? 0;
      final currentXP    = prefs.getInt('currentXP') ?? 0;
      const xpPerSession = 50;
      const xpPerLevel  = 500;

      await prefs.setInt('xpPoints', currentPoints + xpPerSession);
      await prefs.setInt('currentXP', (currentXP + xpPerSession) % xpPerLevel);

      // Increment XP level every time currentXP wraps around 500
      final newXP = (currentXP + xpPerSession);
      if (newXP >= xpPerLevel) {
        final currentLevel = prefs.getInt('xpLevel') ?? 1;
        await prefs.setInt('xpLevel', currentLevel + 1);
      }

      // 4. Streak — date-aware: consecutive-day check
      final todayStr     = DateTime.now().toIso8601String().substring(0, 10); // YYYY-MM-DD
      final lastDayStr   = prefs.getString('lastActivityDate') ?? '';
      final currentStreak = prefs.getInt('streakDays') ?? 0;

      int newStreak;
      if (lastDayStr == todayStr) {
        // Same day — already counted, don't increment
        newStreak = currentStreak;
      } else {
        final yesterday = DateTime.now().subtract(const Duration(days: 1))
            .toIso8601String().substring(0, 10);
        if (lastDayStr == yesterday) {
          // Consecutive day — extend streak
          newStreak = currentStreak + 1;
        } else {
          // Streak broken — reset
          newStreak = 1;
        }
      }

      await prefs.setInt('streakDays', newStreak);
      await prefs.setString('lastActivityDate', todayStr);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Session completed! +$xpPerSession XP • 🔥 $newStreak day streak!'),
            backgroundColor: const Color(0xFF2C8A4B),
          ),
        );
        Navigator.pop(context, true);
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit progress: $e')),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  String _getMoodFromPlan(String planType) {
    switch (planType) {
      case 'anxiety':
        return 'calm';
      case 'depression':
        return 'happy';
      case 'stress':
        return 'relaxed';
      default:
        return 'peaceful';
    }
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
      appBar: AppBar(
        title: Text('Day ${widget.currentDay} Session'),
        backgroundColor: brand,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar indicator
              Row(
                children: List.generate(3, (index) {
                  final phaseNum = index + 1;
                  final isDone = phaseNum < _currentPhase;
                  final isActive = phaseNum == _currentPhase;
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 6,
                      decoration: BoxDecoration(
                        color: isDone
                            ? const Color(0xFF2C8A4B)
                            : isActive
                                ? brand
                                : const Color(0xFFEDF2F2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 30),

              // Dynamic Phase Content
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: _isSubmitting
                        ? const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: brand),
                              SizedBox(height: 16),
                              Text('Saving daily routine completion...', style: TextStyle(color: textMid)),
                            ],
                          )
                        : _buildPhaseContent(textDark, textMid, border, brand),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Navigation Buttons
              if (!_isSubmitting)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        // Cancel warning dialog
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Quit Session?'),
                            content: const Text('Your today\'s session progress will not be fully logged.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Continue Session'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context); // Pop dialog
                                  Navigator.pop(context); // Pop player
                                },
                                child: const Text('Quit', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text('Quit', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    ),
                    ElevatedButton(
                      onPressed: _timerRunning && _currentPhase < 3 ? null : _nextPhase,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brand,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      ),
                      child: Text(
                        _currentPhase == 3 ? 'Finish Routine' : 'Proceed',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseContent(Color textDark, Color textMid, Color border, Color brand) {
    if (_currentPhase == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Deep Breathing',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: textDark),
          ),
          const SizedBox(height: 8),
          Text(
            'Inhale as the circle expands, hold, exhale as it shrinks.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textMid, height: 1.45),
          ),
          const SizedBox(height: 48),
          ScaleTransition(
            scale: _breathAnimation,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [brand.withOpacity(0.4), brand],
                ),
                boxShadow: [
                  BoxShadow(
                    color: brand.withOpacity(0.24),
                    blurRadius: 32,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${_timeLeft}s',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            _timeLeft > 5 ? '💨 Inhale Slowly...' : '💨 Exhale Gently...',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: brand),
          ),
        ],
      );
    } else if (_currentPhase == 2) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Lotus Mindfulness Meditation',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: textDark),
          ),
          const SizedBox(height: 8),
          Text(
            'Rest your gaze on the visual marker. Let thoughts pass by like clouds.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textMid, height: 1.45),
          ),
          const SizedBox(height: 48),
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: brand, width: 4),
              boxShadow: [
                BoxShadow(
                  color: brand.withOpacity(0.1),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Icon(Icons.self_improvement, size: 64, color: brand),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Time remaining: ${_timeLeft}s',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: brand),
          ),
        ],
      );
    } else {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Reflective Journaling',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: textDark),
          ),
          const SizedBox(height: 8),
          Text(
            'Reflect on your mood. Jot down any sensations or learnings from today\'s sequence.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textMid, height: 1.45),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _journalController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'I feel calmer, my focus is restored...',
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: border),
              ),
            ),
            style: TextStyle(fontSize: 13.5, color: textDark),
          ),
        ],
      );
    }
  }
}
