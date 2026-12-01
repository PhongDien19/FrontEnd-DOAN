import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class ResultConclusionCard extends StatelessWidget {
  final Map<String, dynamic> result;

  const ResultConclusionCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final recommendedMajors = result['recommendedMajors'] is List
        ? result['recommendedMajors'] as List
        : <dynamic>[];
    Map? topMajor;
    for (final major in recommendedMajors) {
      if (major is Map) {
        topMajor = major;
        break;
      }
    }
    final majorName = (topMajor?['majorName'] ?? topMajor?['name'])?.toString();
    final score = topMajor?['fitScore'] ?? result['fitScore'];
    final fitLevel = (topMajor?['fitLevel'] ?? result['fitLevel'])?.toString();
    final strengths = _stringList(result['strengths']).take(2).toList();
    final improvementAreas = _stringList(
      result['improvementAreas'],
    ).take(2).toList();

    final conclusion = majorName == null || majorName.isEmpty
        ? 'Chưa đủ dữ liệu để xác định ngành phù hợp nhất. Hãy hoàn thành các phần đánh giá để nhận kết luận.'
        : 'Ngành phù hợp nhất với bạn hiện tại là $majorName'
              '${score == null ? '' : ' (${_formatScore(score)}% phù hợp)'}'
              '${fitLevel == null || fitLevel.isEmpty ? '.' : ', mức $fitLevel.'}';

    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.primaryDark,
              ),
              SizedBox(width: 8),
              Text(
                'Kết luận dành cho bạn',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            conclusion,
            style: const TextStyle(color: AppColors.textPrimary, height: 1.45),
          ),
          if (strengths.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Lợi thế nổi bật: ${strengths.join(', ')}.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          if (improvementAreas.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Nên tiếp tục cải thiện: ${improvementAreas.join(', ')}.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<String> _stringList(dynamic value) =>
      value is List ? value.map((item) => item.toString()).toList() : [];

  String _formatScore(dynamic score) {
    if (score is num) {
      return score % 1 == 0
          ? score.toInt().toString()
          : score.toStringAsFixed(1);
    }
    return score.toString();
  }
}
