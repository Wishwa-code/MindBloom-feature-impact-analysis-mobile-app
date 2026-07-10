import 'package:flutter/material.dart';
import 'assessment_home.dart';
import '../symptom/symptom_input_screen.dart';
import '../therapy/therapy_screen.dart';

class AssessmentPortal extends StatelessWidget {
  const AssessmentPortal({super.key});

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
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  color: brand,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DIAGNOSTIC CENTER',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withOpacity(0.6),
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Assessment Portal',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Text(
                  'Select a Diagnostic Phase',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Explore our three-step analysis system to check clinical levels, map real-time behavioral sentiments, and get structured therapy recommendations.',
                  style: TextStyle(fontSize: 13, color: textMid, height: 1.4),
                ),
                const SizedBox(height: 20),

                // Step 1: Clinical Check-In
                _buildStepCard(
                  context: context,
                  stepNumber: 'STEP 01',
                  title: 'Clinical ML Check-In',
                  desc: 'Answer a comprehensive set of inquiries to estimate severity levels of depression & anxiety using our trained neural networks.',
                  icon: Icons.analytics_outlined,
                  color: const Color(0xFF174143),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AssessmentHome()),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Step 2: Sentiment Mapping
                _buildStepCard(
                  context: context,
                  stepNumber: 'STEP 02',
                  title: 'Behavioral Sentiment Analysis',
                  desc: 'Describe your current emotional status, daily journals, or frustrations. Our NLP keyword mapper detects stressors instantly.',
                  icon: Icons.psychology_outlined,
                  color: const Color(0xFFF2A65A),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SymptomInputScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Step 3: Suggested steps
                _buildStepCard(
                  context: context,
                  stepNumber: 'STEP 03',
                  title: 'Suggested Steps & Plan',
                  desc: 'Explore customized wellness recommendations, breathing tools, and mindfulness sessions tailored to your detected indicators.',
                  icon: Icons.assignment_outlined,
                  color: const Color(0xFF81C784),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const TherapyScreen()),
                    );
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard({
    required BuildContext context,
    required String stepNumber,
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    const brand = Color(0xFF174143);
    const border = Color(0xFFDCE8E8);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: brand.withOpacity(0.04),
              blurRadius: 12,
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    stepNumber,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Icon(icon, color: color, size: 24),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              style: const TextStyle(
                fontSize: 13,
                color: textMid,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'Launch Phase',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward, color: color, size: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
