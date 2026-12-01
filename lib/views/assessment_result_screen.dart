import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/assessment_pdf_service.dart';
import '../utils/clickable_url_text.dart';
import '../utils/responsive.dart';
import '../utils/result_chat_sheet.dart';
import '../widgets/result_conclusion_card.dart';

class AssessmentResultScreen extends StatefulWidget {
  final String assessmentId;
  final String title;
  final String dateLabel;

  const AssessmentResultScreen({
    super.key,
    required this.assessmentId,
    this.title = 'Kết quả đánh giá',
    this.dateLabel = '',
  });

  @override
  State<AssessmentResultScreen> createState() => _AssessmentResultScreenState();
}

class _AssessmentResultScreenState extends State<AssessmentResultScreen> {
  bool _loading = true;
  bool _exporting = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await ApiService.getAssessmentResult(widget.assessmentId);
    if (!mounted) return;

    if (res['success'] == false) {
      setState(() {
        _loading = false;
        _error =
            (res['errorMessage'] ?? res['message'] ?? 'Không thể tải kết quả.')
                .toString();
      });
      return;
    }

    setState(() {
      _loading = false;
      _result = _unwrapResult(res);
    });
  }

  Map<String, dynamic> _unwrapResult(Map<String, dynamic> res) {
    var current = res;
    for (var i = 0; i < 2; i++) {
      if (current.containsKey('fitScore') ||
          current.containsKey('recommendedMajors')) {
        break;
      }
      final inner = current['result'] ?? current['data'];
      if (inner is Map) {
        current = Map<String, dynamic>.from(inner);
      } else {
        break;
      }
    }
    return current;
  }

  Future<void> _exportPdf() async {
    final result = _result;
    if (result == null || _exporting) return;

    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    setState(() => _exporting = true);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Đang tạo file PDF...'),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );

    try {
      await AssessmentPdfService.exportAssessmentResult(
        userName: auth.fullName.isNotEmpty ? auth.fullName : 'Người dùng',
        title: widget.title,
        dateLabel: widget.dateLabel,
        result: result,
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Không thể xuất file PDF: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: _result == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showResultChatSheet(
                context,
                _result!['recommendedMajors'] is List
                    ? _result!['recommendedMajors'] as List
                    : <dynamic>[],
              ),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              icon: const Icon(Icons.chat_bubble_rounded),
              label: const Text(
                'Hỏi Cố vấn AI',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.title,
          style: TextStyle(
            fontSize: Responsive.font(context, 16),
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_result != null)
            _exporting
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(
                      Icons.picture_as_pdf_rounded,
                      color: AppColors.success,
                    ),
                    tooltip: 'Xuất PDF',
                    onPressed: _exportPdf,
                  ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryDark),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.warning,
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, child: const Text('Thử lại')),
            ],
          ),
        ),
      );
    }
    return _buildResult(_result ?? <String, dynamic>{});
  }

  Widget _buildResult(Map<String, dynamic> result) {
    final majors = result['recommendedMajors'] is List
        ? result['recommendedMajors'] as List
        : <dynamic>[];
    final strengths = _strList(result['strengths']);
    final improvements = _strList(result['improvementAreas']);
    final score = result['fitScore'];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Responsive.s(context, 20),
        Responsive.s(context, 16),
        Responsive.s(context, 20),
        Responsive.s(context, 92),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.dateLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Thời gian làm bài: ${widget.dateLabel}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          _card(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result['fitLevel']?.toString() ?? 'Đã hoàn thành đánh giá',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (score != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success.withValues(alpha: 0.14),
                    AppColors.surface,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    '${_fmt(score)}%',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Mức độ phù hợp tổng thể',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          ResultConclusionCard(result: result),
          if (majors.isNotEmpty) ...[
            const SizedBox(height: 22),
            _label('Ngành học được gợi ý'),
            ...majors
                .take(3)
                .map((m) => m is Map ? _majorCard(m) : const SizedBox()),
          ],
          if (strengths.isNotEmpty) ...[
            const SizedBox(height: 14),
            _label('Điểm mạnh'),
            ...strengths.map(_bullet),
          ],
          if (improvements.isNotEmpty) ...[
            const SizedBox(height: 14),
            _label('Có thể phát triển'),
            ...improvements.map(_bullet),
          ],
          if (result['actionRecommendation'] != null) ...[
            const SizedBox(height: 16),
            _label('Định hướng tiếp theo'),
            _card(
              child: Text(
                result['actionRecommendation'].toString(),
                style: const TextStyle(color: AppColors.textBody, height: 1.5),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _exporting ? null : _exportPdf,
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: Text(
              _exporting ? 'Đang tạo PDF...' : 'Xuất file PDF',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _majorCard(Map major) {
    final schools = major['suggestedSchools'] is List
        ? (major['suggestedSchools'] as List).whereType().take(3).toList()
        : [];
    final careerPaths = _strList(major['careerPaths']);
    final related = _strList(major['relatedMajors']);
    const detailStyle = TextStyle(color: AppColors.textSecondary, fontSize: 12);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  major['majorName']?.toString() ??
                      major['name']?.toString() ??
                      'Ngành học',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              if (major['fitScore'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_fmt(major['fitScore'])}%',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                    ),
                  ),
                ),
            ],
          ),
          if (major['category'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Lĩnh vực: ${major['category']}', style: detailStyle),
            ),
          if (schools.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 20),
                const Text(
                  'Trường và điểm chuẩn tham khảo',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ...schools.map(
                  (s) => _suggestedSchool(Map<String, dynamic>.from(s as Map)),
                ),
              ],
            ),
          if (careerPaths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Vị trí nghề nghiệp: ${careerPaths.join(', ')}',
                style: detailStyle,
              ),
            ),
          if (related.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Ngành liên quan: ${related.join(', ')}',
                style: detailStyle,
              ),
            ),
        ],
      ),
    );
  }

  Widget _suggestedSchool(Map school) {
    final name = school['universityName']?.toString() ?? 'Trường đại học';
    final cutoffScore = school['cutoffScore'];
    final scoreScale = school['scoreScale']?.toString();
    final website =
        school['universityWebsite']?.toString() ??
        school['sourceUrl']?.toString();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (cutoffScore != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                'Điểm chuẩn: ${_fmt(cutoffScore)}${scoreScale == null ? '' : '/$scoreScale'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          if (website != null && website.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: ClickableUrlText(
                text: website,
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.textBody, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _strList(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : <String>[];

  String _fmt(dynamic v) {
    if (v is num) {
      return v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
    }
    return v.toString();
  }
}
