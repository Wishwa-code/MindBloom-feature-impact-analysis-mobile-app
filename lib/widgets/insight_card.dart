import 'package:flutter/material.dart';

class InsightCard extends StatelessWidget {
  final String insight;

  const InsightCard({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const brandSoft = Color(0xFFE4F0F0);
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: brandSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: brand.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.psychology_outlined, color: brand, size: 24),
              SizedBox(width: 8),
              Text(
                'AI Insight',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            insight,
            style: const TextStyle(
              fontSize: 14,
              color: textDark,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
