import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/home_viewmodel.dart';
import 'assessment_flow_screen.dart';
import 'assessment_result_screen.dart';
import 'chat_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'quick_explore_screen.dart';
import 'test_history_screen.dart';

typedef HomeCardItem = Map<String, dynamic>;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _loadedForUserId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = Provider.of<AuthProvider>(context);
    if (auth.isAuthenticated && auth.userId != _loadedForUserId) {
      _loadedForUserId = auth.userId;
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshDashboard());
    } else if (!auth.isAuthenticated && _loadedForUserId != null) {
      _loadedForUserId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<HomeViewModel>().clear();
      });
    }
  }

  void _refreshDashboard() {
    if (!mounted) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    context.read<HomeViewModel>().fetchDashboardData(auth);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(Responsive.s(context, 8)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.psychology_rounded,
                color: AppColors.primaryDark,
                size: Responsive.s(context, 22),
              ),
            ),
            SizedBox(width: Responsive.s(context, 10)),
            Text(
              'Hướng Nghiệp AI',
              style: TextStyle(
                fontSize: Responsive.font(context, 17),
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: Responsive.s(context, 12)),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => auth.isAuthenticated
                        ? const ProfileScreen()
                        : const LoginScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.s(context, 12),
                  vertical: Responsive.s(context, 6),
                ),
                decoration: BoxDecoration(
                  color: auth.isAuthenticated
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: auth.isAuthenticated
                        ? AppColors.success.withValues(alpha: 0.4)
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_rounded,
                      size: Responsive.s(context, 18),
                      color: auth.isAuthenticated
                          ? AppColors.success
                          : AppColors.textPrimary,
                    ),
                    SizedBox(width: Responsive.s(context, 4)),
                    Text(
                      auth.isAuthenticated ? 'Hồ sơ' : 'Đăng nhập',
                      style: TextStyle(
                        fontSize: Responsive.font(context, 12),
                        fontWeight: FontWeight.w600,
                        color: auth.isAuthenticated
                            ? AppColors.success
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Responsive.s(context, 16)),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeBanner(context, auth),
                  SizedBox(height: Responsive.s(context, 18)),

                  _buildAssessmentCard(context),
                  SizedBox(height: Responsive.s(context, 14)),

                  _buildQuickToolsRow(context),
                  SizedBox(height: Responsive.s(context, 26)),

                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      SizedBox(width: Responsive.s(context, 8)),
                      Text(
                        'Các phần trong bài đánh giá',
                        style: TextStyle(
                          fontSize: Responsive.font(context, 16),
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Responsive.s(context, 14)),
                  _buildPillarSection(context),
                  SizedBox(height: Responsive.s(context, 26)),

                  if (auth.isAuthenticated) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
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
                            SizedBox(width: Responsive.s(context, 8)),
                            Text(
                              'Kết Quả Gần Đây',
                              style: TextStyle(
                                fontSize: Responsive.font(context, 16),
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TestHistoryScreen(),
                              ),
                            ).then((_) => _refreshDashboard());
                          },
                          icon: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: AppColors.primaryDark,
                          ),
                          iconAlignment: IconAlignment.end,
                          label: const Text(
                            'Xem tất cả',
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Responsive.s(context, 8)),
                    _buildRecentHistoryList(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context, AuthProvider auth) {
    final name = auth.isAuthenticated && auth.fullName.isNotEmpty
        ? auth.fullName
        : 'Bạn';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -15,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: Responsive.s(context, 100),
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(Responsive.s(context, 20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào, $name! 👋',
                  style: TextStyle(
                    fontSize: Responsive.font(context, 21),
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: Responsive.s(context, 6)),
                Text(
                  'Khám phá tiềm năng cá nhân và định hình lộ trình sự nghiệp tối ưu cùng AI.',
                  style: TextStyle(
                    fontSize: Responsive.font(context, 13),
                    color: AppColors.textPrimary.withValues(alpha: 0.85),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Responsive.s(context, 16)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Responsive.s(context, 12)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.success.withValues(alpha: 0.14),
            ),
            child: Icon(
              Icons.analytics_rounded,
              color: AppColors.success,
              size: Responsive.s(context, 28),
            ),
          ),
          SizedBox(width: Responsive.s(context, 12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đánh Giá Hướng Nghiệp Toàn Diện',
                  style: TextStyle(
                    fontSize: Responsive.font(context, 14),
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: Responsive.s(context, 4)),
                Text(
                  'Trả lời từng phần để nhận gợi ý ngành phù hợp từ hệ thống',
                  style: TextStyle(
                    fontSize: Responsive.font(context, 11.5),
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: Responsive.s(context, 8)),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AssessmentFlowScreen(),
                ),
              ).then((_) => _refreshDashboard());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.s(context, 14),
                vertical: Responsive.s(context, 10),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Bắt đầu',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(width: Responsive.s(context, 4)),
                const Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickToolsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QuickExploreScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: EdgeInsets.all(Responsive.s(context, 14)),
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
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(Responsive.s(context, 9)),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.travel_explore_rounded,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: Responsive.s(context, 10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Từ điển nghề',
                          style: TextStyle(
                            fontSize: Responsive.font(context, 13),
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tra cứu ngành & xu hướng',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.font(context, 10.5),
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: Responsive.s(context, 12)),
        Expanded(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatScreen()),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: EdgeInsets.all(Responsive.s(context, 14)),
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
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(Responsive.s(context, 9)),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: AppColors.success,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: Responsive.s(context, 10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hỏi đáp AI',
                          style: TextStyle(
                            fontSize: Responsive.font(context, 13),
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tư vấn lộ trình 24/7',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.font(context, 10.5),
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPillarSection(BuildContext context) {
    final List<HomeCardItem> pillars = [
      {
        'title': 'Hồ sơ học tập',
        'subtitle': 'Điểm số & môn thế mạnh',
        'icon': Icons.school_rounded,
        'color': const Color(0xFF4ECDC4),
      },
      {
        'title': 'Tính cách',
        'subtitle': 'Xu hướng hành vi & tư duy',
        'icon': Icons.psychology_alt_rounded,
        'color': AppColors.primaryDark,
      },
      {
        'title': 'Sở thích nghề nghiệp',
        'subtitle': 'Nhóm ngành theo Holland',
        'icon': Icons.palette_rounded,
        'color': AppColors.error,
      },
      {
        'title': 'Năng lực ngoại ngữ',
        'subtitle': 'Trình độ & chứng chỉ hiện có',
        'icon': Icons.translate_rounded,
        'color': AppColors.warning,
      },
    ];

    final HomeCardItem fifthPillar = {
      'title': 'Cơ hội nghề nghiệp',
      'subtitle': 'Nhu cầu thị trường & định hướng khu vực',
      'icon': Icons.work_outline_rounded,
      'color': AppColors.success,
    };

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.35,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: pillars.length,
          itemBuilder: (context, index) {
            final p = pillars[index];
            final color = p['color'] as Color;
            return Container(
              padding: EdgeInsets.all(Responsive.s(context, 14)),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(Responsive.s(context, 8)),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      p['icon'] as IconData,
                      color: color,
                      size: Responsive.s(context, 22),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['title'] as String,
                        style: TextStyle(
                          fontSize: Responsive.font(context, 13.5),
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p['subtitle'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.font(context, 11),
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(Responsive.s(context, 14)),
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
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(Responsive.s(context, 10)),
                decoration: BoxDecoration(
                  color: (fifthPillar['color'] as Color).withValues(
                    alpha: 0.14,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  fifthPillar['icon'] as IconData,
                  color: fifthPillar['color'] as Color,
                  size: Responsive.s(context, 22),
                ),
              ),
              SizedBox(width: Responsive.s(context, 12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fifthPillar['title'] as String,
                      style: TextStyle(
                        fontSize: Responsive.font(context, 13.5),
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fifthPillar['subtitle'] as String,
                      style: TextStyle(
                        fontSize: Responsive.font(context, 11.5),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(dynamic raw) {
    final parsed = DateTime.tryParse(raw?.toString() ?? '');
    if (parsed == null) return raw?.toString() ?? '';
    return DateFormat('dd/MM/yyyy HH:mm').format(parsed.toLocal());
  }

  void _openResult(
    BuildContext context, {
    required String title,
    required String dateLabel,
    required bool completed,
    required String? assessmentId,
  }) {
    String? problem;
    if (!completed) {
      problem = 'Bài đánh giá này chưa hoàn thành nên chưa có kết quả để xem.';
    } else if (assessmentId == null || assessmentId.isEmpty) {
      problem = 'Không tìm thấy mã bài đánh giá để mở kết quả.';
    }
    if (problem != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AssessmentResultScreen(
          assessmentId: assessmentId!,
          title: title,
          dateLabel: dateLabel,
        ),
      ),
    );
  }

  Widget _buildRecentHistoryList(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, vm, child) {
        if (vm.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (vm.recentHistory.isEmpty) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(Responsive.s(context, 20)),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.history_edu_rounded,
                  size: 32,
                  color: AppColors.textHint.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 8),
                Text(
                  'Chưa có bài kiểm tra nào được thực hiện.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Responsive.font(context, 12.5),
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: vm.recentHistory.map((item) {
            final flow = item['flow'] == 'flow_b'
                ? 'Đánh giá ngành mục tiêu'
                : 'Khám phá ngành phù hợp';
            final audience = item['audience'] == 'freshman'
                ? 'Sinh viên năm nhất'
                : 'Học sinh THPT';
            final date = _formatDate(item['createdAt']);
            final assessmentId =
                (item['assessmentId'] ?? item['id'] ?? item['_id'])?.toString();
            final isCompleted = item['status'] == 'completed';

            return Padding(
              padding: EdgeInsets.only(bottom: Responsive.s(context, 10)),
              child: InkWell(
                onTap: () => _openResult(
                  context,
                  title: flow,
                  dateLabel: date,
                  completed: isCompleted,
                  assessmentId: assessmentId,
                ),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: EdgeInsets.all(Responsive.s(context, 14)),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(Responsive.s(context, 8)),
                        decoration: BoxDecoration(
                          color:
                              (isCompleted
                                      ? AppColors.success
                                      : AppColors.warning)
                                  .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.pending_outlined,
                          color: isCompleted
                              ? AppColors.success
                              : AppColors.warning,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: Responsive.s(context, 12)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              flow,
                              style: TextStyle(
                                fontSize: Responsive.font(context, 13.5),
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$audience · ${isCompleted ? 'Đã hoàn thành' : 'Đang thực hiện'}',
                              style: TextStyle(
                                fontSize: Responsive.font(context, 11),
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (date.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                date,
                                style: TextStyle(
                                  fontSize: Responsive.font(context, 10.5),
                                  color: AppColors.textHint,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textHint,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
