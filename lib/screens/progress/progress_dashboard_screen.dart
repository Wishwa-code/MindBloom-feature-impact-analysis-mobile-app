import 'package:flutter/material.dart';
import '../../services/impact_service.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/insight_card.dart';
import '../../widgets/trend_chart.dart';

class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key});

  @override
  State<ProgressDashboardScreen> createState() => _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  bool isLoading = true;
  String? error;

  Map<String, dynamic> dashboard = {};
  Map<String, dynamic> insights = {};
  Map<String, dynamic> monthlyReport = {};
  Map<String, dynamic> chartsData = {};

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final dashboardRes = await ImpactService.getDashboard();
      final insightsRes = await ImpactService.getInsights();
      final reportRes = await ImpactService.getMonthlyReport();
      final chartsRes = await ImpactService.getCharts();

      setState(() {
        dashboard = dashboardRes['data'] ?? {};
        insights = insightsRes['data'] ?? {};
        monthlyReport = reportRes['data'] ?? {};
        chartsData = chartsRes['data'] ?? {};
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        error = 'Failed to load progress data. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF174143);
    const bg = Color(0xFFF3F6F6);
    const card = Colors.white;
    const textDark = Color(0xFF0D2B2D);
    const textMid = Color(0xFF4A7274);

    return Scaffold(
      backgroundColor: bg,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: brand))
          : RefreshIndicator(
              onRefresh: loadData,
              color: brand,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // App Bar with custom styled header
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
                              'PROGRESS REPORT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withOpacity(0.6),
                                letterSpacing: 2.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Impact Analysis',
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

                  // Dashboard content
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (error != null) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  error!,
                                  style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w600),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: loadData,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: brand,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Grid of metrics averages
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
                              value: dashboard['avgMood']?.toString() ?? '0.0',
                            ),
                            SummaryCard(
                              title: 'Average Stress',
                              value: dashboard['avgStress']?.toString() ?? '0.0',
                            ),
                            SummaryCard(
                              title: 'Average Sleep',
                              value: dashboard['avgSleep']?.toString() ?? '0.0',
                            ),
                            SummaryCard(
                              title: 'Total Records',
                              value: dashboard['totalRecords']?.toString() ?? '0',
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Insight Card
                        InsightCard(
                          insight: insights['insight']?.toString() ?? 'No AI insights available at the moment. Keep logging to unlock personal insights!',
                        ),
                        const SizedBox(height: 20),

                        // Monthly Report Summary Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFFDCE8E8)),
                            boxShadow: [
                              BoxShadow(
                                color: brand.withOpacity(0.05),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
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
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: textDark,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                monthlyReport['summary']?.toString() ?? 'No summary available yet. Summaries are automatically generated at the end of each month.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: textMid,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Trends
                        TrendChart(
                          title: 'Mood Trend',
                          values: chartsData['mood'] ?? [],
                        ),
                        TrendChart(
                          title: 'Stress Trend',
                          values: chartsData['stress'] ?? [],
                        ),
                        TrendChart(
                          title: 'Sleep Trend',
                          values: chartsData['sleep'] ?? [],
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
