import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/dynamic_survey_report_viewmodel.dart';
import 'chat_screen.dart';

class DynamicSurveyReportScreen extends StatefulWidget {
  final Map<String, dynamic> resultData;

  const DynamicSurveyReportScreen({super.key, required this.resultData});

  @override
  State<DynamicSurveyReportScreen> createState() =>
      _DynamicSurveyReportScreenState();
}

class _DynamicSurveyReportScreenState extends State<DynamicSurveyReportScreen> {
  int _rating = 5;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitFeedback(DynamicSurveyReportViewModel vm) async {
    final surveyId = widget.resultData['surveyId']?.toString() ?? 'survey_123';
    final success = await vm.sendFeedback(
      surveyId: surveyId,
      rating: _rating,
      comment: _commentController.text.trim(),
      onError: (msg) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      },
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cảm ơn phản hồi của bạn!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary =
        widget.resultData['summary']?.toString() ?? 'Chưa có tóm tắt.';
    final rawCareers = widget.resultData['recommendedCareers'] as List? ?? [];
    final careers = rawCareers.map((e) => e.toString()).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kết Quả Khảo Sát Động',
          style: TextStyle(
            fontSize: Responsive.font(context, 16),
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Consumer<DynamicSurveyReportViewModel>(
              builder: (context, vm, child) {
                return SingleChildScrollView(
                  padding: EdgeInsets.all(Responsive.s(context, 20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tóm tắt kết quả
                      Container(
                        padding: EdgeInsets.all(Responsive.s(context, 18)),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withValues(alpha: 0.16),
                              AppColors.surface,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: AppColors.success,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'Đánh Giá Từ AI',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: Responsive.s(context, 12)),
                            Text(
                              summary,
                              style: TextStyle(
                                fontSize: Responsive.font(context, 13.5),
                                color: AppColors.textBody,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: Responsive.s(context, 22)),

                      // Gợi ý ngành
                      if (careers.isNotEmpty) ...[
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 18,
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Ngành Nghề Phù Hợp',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: Responsive.font(context, 16),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: Responsive.s(context, 12)),
                        Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: careers.map((c) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.success.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.work_outline_rounded,
                                    color: AppColors.success,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    c,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: Responsive.s(context, 24)),
                      ],

                      // Nút hỏi thêm AI
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.s(context, 50),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  initialContext: {
                                    'recommendedCareers': careers,
                                  },
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.forum_rounded),
                          label: const Text(
                            'Trao Đổi Thêm Với Cố Vấn AI',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: Responsive.s(context, 24)),

                      // Đánh giá phản hồi
                      Container(
                        padding: EdgeInsets.all(Responsive.s(context, 18)),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Đánh Giá Độ Hài Lòng',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: Responsive.font(context, 14.5),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Responsive.s(context, 8)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(5, (idx) {
                                return IconButton(
                                  icon: Icon(
                                    idx < _rating
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: AppColors.warning,
                                    size: 32,
                                  ),
                                  onPressed: () =>
                                      setState(() => _rating = idx + 1),
                                );
                              }),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _commentController,
                              maxLines: 2,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Nhập ý kiến đóng góp của bạn...',
                                hintStyle: const TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 13,
                                ),
                                filled: true,
                                fillColor: AppColors.background,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: Responsive.s(context, 12)),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton(
                                onPressed: vm.isSubmittingFeedback
                                    ? null
                                    : () => _submitFeedback(vm),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: AppColors.success,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Gửi Phản Hồi',
                                  style: TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
