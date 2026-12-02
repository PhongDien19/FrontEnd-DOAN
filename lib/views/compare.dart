import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/test_comparison.dart';
import '../models/test_result.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/compare_viewmodel.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  // Từ điển chuyển đổi ký hiệu Holland sang tên tiếng Việt đầy đủ
  static const Map<String, String> _hollandNames = {
    'R': 'Kỹ thuật – Thực hành',
    'I': 'Nghiên cứu – Phân tích',
    'A': 'Nghệ thuật – Sáng tạo',
    'S': 'Xã hội – Cộng đồng',
    'E': 'Quản lý – Kinh doanh',
    'C': 'Nghiệp vụ – Tổ chức',
  };

  // Từ điển chuyển đổi 16 nhóm tính cách MBTI sang tên tiếng Việt (khớp với dichVuChamDiem.js)
  static const Map<String, String> _personalityNames = {
    'ISTJ': 'Người thực tế đáng tin cậy',
    'ISFJ': 'Người bảo vệ tận tâm',
    'INFJ': 'Người thấu hiểu và định hướng',
    'INTJ': 'Người tư duy chiến lược',
    'ISTP': 'Người thực hành linh hoạt',
    'ISFP': 'Người nghệ sĩ tận tâm',
    'INFP': 'Người lý tưởng hóa và đồng cảm',
    'INTP': 'Người phân tích tò mò',
    'ESTP': 'Người năng động thực tế',
    'ESFP': 'Người biểu đạt vui vẻ',
    'ENFP': 'Người truyền cảm hứng',
    'ENTP': 'Người khởi xướng đổi mới',
    'ESTJ': 'Người lãnh đạo tổ chức',
    'ESFJ': 'Người hỗ trợ kết nối',
    'ENFJ': 'Người dẫn dắt truyền cảm hứng',
    'ENTJ': 'Người lãnh đạo chiến lược',
  };

  // Tên các chiều tính cách
  static const Map<String, String> _dimensionLabels = {
    'E/I': 'Xu hướng giao tiếp',
    'S/N': 'Cách tiếp nhận thông tin',
    'T/F': 'Cách ra quyết định',
    'J/P': 'Phong cách làm việc',
  };

  // Tên từng cực tính cách
  static const Map<String, String> _traitLabels = {
    'E': 'Hướng ngoại',
    'I': 'Hướng nội',
    'S': 'Thực tế',
    'N': 'Trực giác',
    'T': 'Lý trí',
    'F': 'Cảm xúc',
    'J': 'Nguyên tắc',
    'P': 'Linh hoạt',
    'X': 'Chưa rõ (cân bằng)',
  };

  String _formatHollandGroup(String code) {
    final key = code.trim().toUpperCase();
    return _hollandNames[key] ?? code;
  }

  String _formatHollandCode(String? code) {
    if (code == null || code.trim().isEmpty || code == '–') return 'Chưa có';
    final letters = code.trim().toUpperCase().split('');
    final names = letters.map((c) => _hollandNames[c] ?? c).toList();
    return names.join(' • ');
  }

  String _formatPersonalityType(String? type) {
    if (type == null || type.trim().isEmpty || type == '–') return 'Chưa có';
    final key = type.trim().toUpperCase();
    if (_personalityNames.containsKey(key)) {
      return _personalityNames[key]!;
    }
    if (key.contains('X')) {
      return 'Tính cách đang cần thêm dữ liệu';
    }
    return type;
  }

  String _formatDimensionName(String dim) {
    final key = dim.trim().toUpperCase();
    return _dimensionLabels[key] ?? dim;
  }

  String _formatTraitChoice(String? choice) {
    if (choice == null || choice.trim().isEmpty || choice == '–')
      return 'Chưa rõ';
    final key = choice.trim().toUpperCase();
    return _traitLabels[key] ?? choice;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CompareViewModel>().prepare();
    });
  }

  @override
  Widget build(BuildContext context) {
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
          'So Sánh Bài Test',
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
            child: Consumer<CompareViewModel>(
              builder: (context, vm, _) {
                if (vm.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(Responsive.s(context, 24)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            vm.errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.error),
                          ),
                          SizedBox(height: Responsive.s(context, 12)),
                          ElevatedButton(
                            onPressed: vm.prepare,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.textPrimary,
                            ),
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final c = vm.comparison;
                if (vm.isPreparing || c == null) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryDark,
                    ),
                  );
                }
                return _buildBody(c);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(TestComparison c) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.s(context, 16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(c),
          _section('Điểm số', c.scores.map(_metricRow).toList()),
          if (c.holland.isNotEmpty)
            _section('Sở thích nghề nghiệp (Holland)', [
              if (c.hollandCodeChanged)
                _stackedTextRow(
                  'Nhóm sở thích nổi bật nhất',
                  'Bài cũ: ${_formatHollandCode(c.before.hollandCode)}',
                  'Bài mới: ${_formatHollandCode(c.after.hollandCode)}',
                )
              else if (c.after.hollandCode != null)
                _stackedTextRow(
                  'Nhóm sở thích nổi bật nhất',
                  'Giữ nguyên: ${_formatHollandCode(c.after.hollandCode)}',
                  null,
                ),
              ...c.holland.map(
                (m) => _metricRow(m, customLabel: _formatHollandGroup(m.label)),
              ),
            ]),
          if (c.before.mbtiType != null || c.after.mbtiType != null)
            _section('Xu hướng tính cách', [
              _stackedTextRow(
                'Nhóm tính cách',
                c.mbtiChanged
                    ? 'Bài cũ: ${_formatPersonalityType(c.before.mbtiType)}'
                    : 'Giữ nguyên: ${_formatPersonalityType(c.after.mbtiType)}',
                c.mbtiChanged
                    ? 'Bài mới: ${_formatPersonalityType(c.after.mbtiType)}'
                    : null,
              ),
              ...c.changedMbtiDimensions.map(
                (d) => _textRow(
                  _formatDimensionName(d),
                  '${_formatTraitChoice(c.before.mbtiChoices[d])} → ${_formatTraitChoice(c.after.mbtiChoices[d])}',
                ),
              ),
            ]),
          if (c.majors.isNotEmpty)
            _section('Ngành gợi ý', c.majors.map(_majorRow).toList()),
        ],
      ),
    );
  }

  // ---------- Thành phần giao diện ----------

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.03),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  Widget _header(TestComparison c) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.s(context, 16)),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Text(
            c.after.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: Responsive.font(context, 15),
            ),
          ),
          SizedBox(height: Responsive.s(context, 14)),
          Row(
            children: [
              Expanded(child: _headerCol('Bài cũ', c.before, isAfter: false)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.18),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.primaryDark,
                    size: 18,
                  ),
                ),
              ),
              Expanded(child: _headerCol('Bài mới', c.after, isAfter: true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerCol(String label, TestResult t, {required bool isAfter}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: isAfter
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isAfter
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isAfter
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : AppColors.chip,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isAfter
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: Responsive.font(context, 10.5),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.createdAtLabel.isEmpty ? '–' : t.createdAtLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: Responsive.font(context, 12.5),
            ),
          ),
          if (t.fitLevel != null) ...[
            const SizedBox(height: 3),
            Text(
              t.fitLevel!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: Responsive.font(context, 11),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Padding(
      padding: EdgeInsets.only(top: Responsive.s(context, 16)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(Responsive.s(context, 16)),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: Responsive.font(context, 14.5),
                  ),
                ),
              ],
            ),
            SizedBox(height: Responsive.s(context, 10)),
            ...List.generate(rows.length, (i) {
              return Column(
                children: [
                  rows[i],
                  if (i < rows.length - 1)
                    Divider(
                      height: 8,
                      thickness: 0.6,
                      color: AppColors.border.withValues(alpha: 0.6),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, List<Widget> trailing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textBody,
                fontSize: Responsive.font(context, 13),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ...trailing,
        ],
      ),
    );
  }

  Widget _textRow(String label, String value) => _row(label, [
    Flexible(
      child: Text(
        value,
        textAlign: TextAlign.end,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: Responsive.font(context, 12.5),
        ),
      ),
    ),
  ]);

  Widget _stackedTextRow(String title, String line1, String? line2) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: Responsive.font(context, 12),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            line1,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: Responsive.font(context, 12.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          if (line2 != null) ...[
            const SizedBox(height: 2),
            Text(
              line2,
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: Responsive.font(context, 12.5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricRow(MetricDelta m, {String? customLabel}) =>
      _row(customLabel ?? m.label, [
        Text(
          '${_n(m.before)} → ${_n(m.after)}',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: Responsive.font(context, 13),
          ),
        ),
        const SizedBox(width: 8),
        _deltaChip(m.delta),
      ]);

  Widget _majorRow(MajorChange m) {
    if (m.isNew) return _row(m.name, [_pill('Mới', AppColors.success)]);
    if (m.isDropped) {
      return _row(m.name, [_pill('Không còn', AppColors.textSecondary)]);
    }
    return _row(m.name, [
      Text(
        '${_n(m.before)} → ${_n(m.after)}',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
          fontSize: Responsive.font(context, 13),
        ),
      ),
      const SizedBox(width: 8),
      _deltaChip(m.delta),
    ]);
  }

  Widget _deltaChip(double? d) {
    if (d == null) return _pill('–', AppColors.textHint);
    if (d.abs() < 0.05) return _pill('=', AppColors.textSecondary);
    return d > 0
        ? _pill('+${_n(d)}', AppColors.success)
        : _pill('−${_n(d.abs())}', AppColors.error);
  }

  Widget _pill(String text, Color color) {
    return Container(
      constraints: const BoxConstraints(minWidth: 52),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: Responsive.font(context, 12),
        ),
      ),
    );
  }

  String _n(double? v) =>
      v == null ? '–' : v.toStringAsFixed(v % 1 == 0 ? 0 : 1);
}
