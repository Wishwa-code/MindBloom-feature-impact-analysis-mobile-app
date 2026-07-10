import 'package:flutter/material.dart';
import 'result_screen.dart';
import 'package:dio/dio.dart';
import '../../services/api_service.dart';

class PHQ9Screen extends StatefulWidget {
  const PHQ9Screen({super.key});

  @override
  State<PHQ9Screen> createState() =>
    _PHQ9ScreenState();
}

class _PHQ9ScreenState extends
  State<PHQ9Screen> {

  final List<String> questions = [
    'Little interest or pleasure in doing things?',
    'Feeling down, depressed, or hopeless?',
    'Trouble falling or staying asleep, or sleeping too much?',
    'Feeling tired or having little energy?',
    'Poor appetite or overeating?',
    'Feeling bad about yourself or that you are a failure?',
    'Trouble concentrating on things?',
    'Moving or speaking so slowly that other people could have noticed?',
    'Thoughts that you would be better off dead?'
  ];

  final List<String> options = [
    'Not at all',
    'Several days',
    'More than half the days',
    'Nearly every day'
  ];

  List<int> answers = List.filled(9, -1);
  bool isLoading = false;
  int currentQuestion = 0;

  Future<void> submitAssessment() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiService().post(
        '/assessment/phq9',
        data: {'answers': answers},
      );

      final data = response.data;

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              type: 'PHQ-9',
              score: data['score'],
              maxScore: data['maxScore'],
              riskLevel: data['riskLevel'],
              message: data['message'],
              color: data['color'],
              disclaimer: data['disclaimer'],
              assessmentId: data['assessmentId'] ?? '',
            )
          )
        );
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'))
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F4),
      appBar: AppBar(
        title: const Text(
          'PHQ-9 Depression Screening',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16
          )
        ),
        backgroundColor: const Color(0xFF174143),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Progress bar
              Column(
                crossAxisAlignment:
                  CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${currentQuestion + 1} of ${questions.length}',
                        style: const TextStyle(
                          color: Color(0xFF174143),
                          fontWeight: FontWeight.bold
                        )
                      ),
                      Text(
                        '${((currentQuestion + 1) / questions.length * 100).toInt()}%',
                        style: const TextStyle(
                          color: Color(0xFF174143),
                          fontWeight: FontWeight.bold
                        )
                      )
                    ]
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (currentQuestion + 1) /
                      questions.length,
                    backgroundColor: Colors.grey
                      .shade200,
                    valueColor:
                      const AlwaysStoppedAnimation(
                        Color(0xFF174143)
                      ),
                    minHeight: 8,
                    borderRadius:
                      BorderRadius.circular(4)
                  )
                ]
              ),

              const SizedBox(height: 32),

              // Question card
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                      BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey
                          // ignore: deprecated_member_use
                          .withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5)
                      )
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment:
                      CrossAxisAlignment.start,
                    children: [
                      // Question header
                      Container(
                        padding:
                          const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6
                          ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF174143)
                            // ignore: deprecated_member_use
                            .withOpacity(0.1),
                          borderRadius:
                            BorderRadius.circular(20)
                        ),
                        child: const Text(
                          'Over the last 2 weeks...',
                          style: TextStyle(
                            color: Color(0xFF174143),
                            fontSize: 12,
                            fontWeight: FontWeight.bold
                          )
                        )
                      ),

                      const SizedBox(height: 20),

                      // Question text
                      Text(
                        questions[currentQuestion],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF174143),
                          height: 1.4
                        )
                      ),

                      const SizedBox(height: 32),

                      // Answer options
                      ...List.generate(
                        options.length,
                        (index) => GestureDetector(
                          onTap: () {
                            setState(() {
                              answers[currentQuestion]
                                = index;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets
                              .only(bottom: 12),
                            padding:
                              const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: answers[
                                currentQuestion] ==
                                index
                                ? const Color(0xFF174143)
                                : const Color(
                                  0xFFF0F7F4),
                              borderRadius:
                                BorderRadius.circular(
                                  14),
                              border: Border.all(
                                color: answers[
                                  currentQuestion] ==
                                  index
                                  ? const Color(
                                    0xFF174143)
                                  : Colors.grey
                                    .shade200
                              )
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration:
                                    BoxDecoration(
                                      shape:
                                        BoxShape.circle,
                                      color: answers[
                                        currentQuestion]
                                        == index
                                        ? Colors.white
                                        : Colors.white,
                                      border: Border.all(
                                        color: answers[
                                          currentQuestion]
                                          == index
                                          ? Colors.white
                                          : Colors.grey
                                            .shade400
                                      )
                                    ),
                                  child: answers[
                                    currentQuestion]
                                    == index
                                    ? const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Color(
                                          0xFF174143)
                                      )
                                    : null
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '($index) ${options[index]}',
                                    style: TextStyle(
                                      color: answers[
                                        currentQuestion]
                                        == index
                                        ? Colors.white
                                        : const Color(
                                          0xFF174143),
                                      fontWeight:
                                        FontWeight.w500,
                                      fontSize: 15
                                    )
                                  )
                                )
                              ]
                            )
                          )
                        )
                      )
                    ]
                  )
                )
              ),

              const SizedBox(height: 20),

              // Navigation buttons
              Row(
                children: [
                  if (currentQuestion > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            currentQuestion--;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                            const Color(0xFF174143),
                          side: const BorderSide(
                            color: Color(0xFF174143)
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                              BorderRadius.circular(14)
                          ),
                          padding:
                            const EdgeInsets.symmetric(
                              vertical: 16)
                        ),
                        child: const Text('Previous')
                      )
                    ),

                  if (currentQuestion > 0)
                    const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: answers[
                        currentQuestion] == -1
                        ? null
                        : () {
                            if (currentQuestion <
                              questions.length - 1) {
                              setState(() {
                                currentQuestion++;
                              });
                            } else {
                              submitAssessment();
                            }
                          },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                          const Color(0xFF174143),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                            BorderRadius.circular(14)
                        ),
                        padding:
                          const EdgeInsets.symmetric(
                            vertical: 16)
                      ),
                      child: isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white
                          )
                        : Text(
                            currentQuestion ==
                              questions.length - 1
                              ? 'Submit'
                              : 'Next'
                          )
                    )
                  )
                ]
              )
            ]
          )
        )
      )
    );
  }
}