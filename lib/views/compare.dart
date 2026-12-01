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
            _section('Sở thích Holland', [
              if (c.hollandCodeChanged)
                _textRow(
                  'Mã Holland',
                  '${c.before.hollandCode ?? '–'} → ${c.after.hollandCode ?? '–'}',
                ),
              ...c.holland.map(_metricRow),
            ]),
          if (c.before.mbtiType != null || c.after.mbtiType != null)
            _section('Tính cách', [
              _textRow(
                'Loại tính cách',
                c.mbtiChanged
                    ? '${c.before.mbtiType ?? '–'} → ${c.after.mbtiType ?? '–'}'
                    : '${c.after.mbtiType ?? '–'} (không đổi)',
              ),
              ...c.changedMbtiDimensions.map(
                (d) => _textRow(
                  d,
                  '${c.before.mbtiChoices[d] ?? '–'} →${c.after.mbtiChoices[d] ?? '–'}',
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
          ...trailing,
        ],
      ),
    );
  }

  Widget _textRow(String label, String value) => _row(label, [
    Text(
      value,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: Responsive.font(context, 13),
      ),
    ),
  ]);

  Widget _metricRow(MetricDelta m) => _row(m.label, [
    Text(
      '${_n(m.before)} →${_n(m.after)}',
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
        '${_n(m.before)} →${_n(m.after)}',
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
