import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/assessment_pdf_service.dart';
import '../utils/responsive.dart';

/// Xem lại kết quả một bài đánh giá đã làm (mở từ màn hình Lịch sử) và xuất PDF.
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

  /// Server có thể trả { success, data: {...} } hoặc { success, result: {...} }.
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
      appBar: AppBar(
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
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

  // ---------- Nội dung kết quả (chỉ đọc) ----------

  Widget _buildResult(Map<String, dynamic> result) {
    final majors = result['recommendedMajors'] is List
        ? result['recommendedMajors'] as List
        : <dynamic>[];
    final strengths = _strList(result['strengths']);
    final improvements = _strList(result['improvementAreas']);
    final score = result['fitScore'];

    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.s(context, 20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.dateLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Thời gian làm bài: ${widget.dateLabel}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          _card(
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AppColors.success),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    result['fitLevel']?.toString() ?? 'Đã hoàn thành đánh giá',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (score != null) ...[
            const SizedBox(height: 14),
            _card(
              child: Column(
                children: [
                  Text(
                    '${_fmt(score)}%',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Mức độ phù hợp tổng thể',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
          _buildBreakdown(result),
          if (majors.isNotEmpty) ...[
            const SizedBox(height: 22),
            _label('Ngành học được gợi ý'),
            ...majors.map((m) => m is Map ? _majorCard(m) : const SizedBox()),
          ],
          if (strengths.isNotEmpty) ...[
            const SizedBox(height: 12),
            _label('Điểm mạnh'),
            ...strengths.map(_bullet),
          ],
          if (improvements.isNotEmpty) ...[
            const SizedBox(height: 12),
            _label('Có thể phát triển'),
            ...improvements.map(_bullet),
          ],
          if (result['actionRecommendation'] != null) ...[
            const SizedBox(height: 16),
            _label('Định hướng tiếp theo'),
            Text(
              result['actionRecommendation'].toString(),
              style: const TextStyle(color: AppColors.textBody, height: 1.5),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _exporting ? null : _exportPdf,
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: Text(_exporting ? 'Đang tạo PDF...' : 'Xuất file PDF'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildBreakdown(Map<String, dynamic> result) {
    final personality = result['personalityScores'] is Map
        ? Map<String, dynamic>.from(result['personalityScores'] as Map)
        : <String, dynamic>{};
    final holland = result['hollandScores'] is Map
        ? Map<String, dynamic>.from(result['hollandScores'] as Map)
        : <String, dynamic>{};
    final dimensions = personality['dimensions'] is Map
        ? Map<String, dynamic>.from(personality['dimensions'] as Map)
        : <String, dynamic>{};
    final normalizedHolland = holland['normalizedScores'] is Map
        ? Map<String, dynamic>.from(holland['normalizedScores'] as Map)
        : <String, dynamic>{};

    final scores = <List<dynamic>>[
      ['Ngoại ngữ', result['languageScore']],
      ['Học tập', result['profileScore']],
      ['Cơ hội nghề nghiệp', result['careerScore']],
    ].where((item) => item[1] != null).toList();
    final personalityType = personality['mbtiType']?.toString();
    final hollandCode = holland['topCode']?.toString();

    if (scores.isEmpty &&
        personalityType == null &&
        hollandCode == null &&
        normalizedHolland.isEmpty &&
        dimensions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Kết quả theo từng trụ cột'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (personalityType != null) _tag('Tính cách', personalityType),
                if (hollandCode != null) _tag('Holland', hollandCode),
                ...scores.map((s) => _tag(s[0] as String, '${_fmt(s[1])}/100')),
                ...dimensions.entries.map((entry) {
                  final detail = entry.value;
                  if (detail is! Map || detail['selected'] == null) {
                    return const SizedBox.shrink();
                  }
                  return _tag(entry.key, detail['selected'].toString());
                }),
              ],
            ),
            if (normalizedHolland.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Điểm sở thích Holland',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              ...normalizedHolland.entries.map((entry) {
                final value = double.tryParse(entry.value.toString());
                if (value == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          entry.key,
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (value / 100).clamp(0.0, 1.0),
                          color: AppColors.primary,
                          backgroundColor: AppColors.chip,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      SizedBox(
                        width: 42,
                        child: Text(
                          '${value.round()}%',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _majorCard(Map major) {
    final schools = major['suggestedSchools'] is List
        ? (major['suggestedSchools'] as List)
              .map((s) => s is Map ? s['universityName']?.toString() : null)
              .whereType<String>()
              .take(3)
              .toList()
        : <String>[];
    final careerPaths = _strList(major['careerPaths']);
    final related = _strList(major['relatedMajors']);
    final components = major['componentScores'] is Map
        ? Map<String, dynamic>.from(major['componentScores'] as Map)
        : <String, dynamic>{};

    const detailStyle = TextStyle(color: AppColors.textSecondary, fontSize: 12);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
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
                  ),
                ),
              ),
              if (major['fitScore'] != null)
                Text(
                  '${_fmt(major['fitScore'])}%',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          if (major['category'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Lĩnh vực: ${major['category']}', style: detailStyle),
            ),
          if (components.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: components.entries
                    .where((e) => e.value != null)
                    .map((e) => _tag(e.key, '${_fmt(e.value)}/100'))
                    .toList(),
              ),
            ),
          if (schools.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Trường gợi ý: ${schools.join(', ')}',
                style: detailStyle,
              ),
            ),
          if (careerPaths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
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

  // ---------- thành phần nhỏ ----------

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
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _tag(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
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
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: AppColors.primaryDark),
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
    if (v is num)
      return v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
    return v.toString();
  }
}
