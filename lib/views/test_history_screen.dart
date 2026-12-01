import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/test_result.dart';
import '../services/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/compare_viewmodel.dart';
import '../viewmodels/test_history_viewmodel.dart';
import '../views/assessment_result_screen.dart';
import '../views/compare.dart';

class TestHistoryScreen extends StatefulWidget {
  const TestHistoryScreen({super.key});

  @override
  State<TestHistoryScreen> createState() => _TestHistoryScreenState();
}

class _TestHistoryScreenState extends State<TestHistoryScreen> {
  bool _selecting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      context.read<CompareViewModel>().clear();
      context.read<TestHistoryViewModel>().fetchHistory(auth);
    });
  }

  void _toggleSelecting() {
    setState(() => _selecting = !_selecting);
    if (!_selecting) context.read<CompareViewModel>().clear();
  }

  void _onTapItem(TestResult test) {
    final reason = context.read<CompareViewModel>().toggle(test);
    if (reason != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(reason), behavior: SnackBarBehavior.floating),
        );
    }
  }

  void _openResult(TestResult test, String? assessmentId) {
    String? problem;
    if (!test.isCompleted) {
      problem = 'Bài đánh giá này chưa hoàn thành nên chưa có kết quả để xem.';
    } else if (assessmentId == null || assessmentId.isEmpty) {
      problem = 'Không tìm thấy mã bài đánh giá để mở kết quả.';
    }
    if (problem != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(problem), behavior: SnackBarBehavior.floating),
        );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AssessmentResultScreen(
          assessmentId: assessmentId!,
          title: test.title,
          dateLabel: test.createdAtLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _selecting ? 'Chọn 2 bài để so sánh' : 'Lịch Sử Đánh Giá',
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _toggleSelecting,
              style: TextButton.styleFrom(
                backgroundColor: _selecting
                    ? AppColors.error.withValues(alpha: 0.12)
                    : AppColors.primary.withValues(alpha: 0.16),
                foregroundColor: _selecting
                    ? AppColors.error
                    : AppColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: Icon(
                _selecting ? Icons.close_rounded : Icons.compare_arrows_rounded,
                size: 18,
              ),
              label: Text(
                _selecting ? 'Hủy' : 'So sánh',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _selecting ? _buildCompareBar() : null,
      body: Consumer<TestHistoryViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryDark),
            );
          }

          if (vm.errorMessage != null) {
            return Center(
              child: Text(
                vm.errorMessage!,
                style: const TextStyle(color: AppColors.error),
              ),
            );
          }

          if (vm.historyList.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      size: 48,
                      color: AppColors.textHint,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Bạn chưa thực hiện bài kiểm tra nào.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: ListView.separated(
                padding: EdgeInsets.all(Responsive.s(context, 16)),
                itemCount: vm.historyList.length,
                separatorBuilder: (context, index) =>
                    SizedBox(height: Responsive.s(context, 12)),
                itemBuilder: (context, index) {
                  final raw = vm.historyList[index];
                  if (raw is! Map) return const SizedBox.shrink();
                  final map = Map<String, dynamic>.from(raw);
                  final assessmentId =
                      (map['assessmentId'] ?? map['id'] ?? map['_id'])
                          ?.toString();
                  return _buildItem(TestResult.fromJson(map), assessmentId);
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCompareBar() {
    return Consumer<CompareViewModel>(
      builder: (context, cmp, _) {
        final count = cmp.selected.length;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(Responsive.s(context, 12)),
              child: SizedBox(
                height: Responsive.s(context, 48),
                child: ElevatedButton.icon(
                  onPressed: cmp.canCompare
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CompareScreen(),
                          ),
                        )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.compare_arrows_rounded),
                  label: Text(
                    cmp.canCompare
                        ? 'So sánh 2 bài đã chọn'
                        : 'Chọn 2 bài để so sánh ($count/2)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildItem(TestResult test, String? assessmentId) {
    final audience = test.audience == 'freshman'
        ? 'Sinh viên năm nhất'
        : 'Học sinh THPT';
    final status = test.isCompleted ? 'Đã hoàn thành' : 'Đang thực hiện';
    final statusColor = test.isCompleted
        ? AppColors.success
        : AppColors.warning;

    return Consumer<CompareViewModel>(
      builder: (context, cmp, _) {
        final selected = _selecting && cmp.isSelected(test);
        return Opacity(
          opacity: _selecting && !test.isCompleted ? 0.45 : 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _selecting
                ? () => _onTapItem(test)
                : () => _openResult(test, assessmentId),
            child: Container(
              padding: EdgeInsets.all(Responsive.s(context, 16)),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? AppColors.primaryDark : AppColors.border,
                  width: selected ? 1.8 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_selecting)
                    Padding(
                      padding: EdgeInsets.only(
                        right: Responsive.s(context, 12),
                      ),
                      child: Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textHint,
                      ),
                    ),
                  Container(
                    padding: EdgeInsets.all(Responsive.s(context, 10)),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      test.isCompleted
                          ? Icons.assignment_turned_in_rounded
                          : Icons.pending_actions_rounded,
                      color: statusColor,
                      size: 22,
                    ),
                  ),
                  SizedBox(width: Responsive.s(context, 12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          test.title,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: Responsive.font(context, 14),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            audience,
                            status,
                            if (test.createdAtLabel.isNotEmpty)
                              test.createdAtLabel,
                          ].join(' · '),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: Responsive.font(context, 11.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (test.fitScore != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${test.fitScore!.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                          fontSize: Responsive.font(context, 12),
                        ),
                      ),
                    ),
                  ],
                  if (!_selecting) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textHint,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
