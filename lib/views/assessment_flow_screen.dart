import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/clickable_url_text.dart';
import '../utils/responsive.dart';
import '../utils/result_chat_sheet.dart';
import '../controllers/assessment_flow_controller.dart';
import '../widgets/result_conclusion_card.dart';
import 'login_screen.dart';

class AssessmentFlowScreen extends StatefulWidget {
  const AssessmentFlowScreen({super.key});

  @override
  State<AssessmentFlowScreen> createState() => _AssessmentFlowScreenState();
}

class _AssessmentFlowScreenState extends State<AssessmentFlowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _targetReasonController = TextEditingController();
  final _trustFeedbackController = TextEditingController();
  bool _guestReminderShown = false;
  String _flow = 'main';
  String _audience = 'student';
  String? _preferredRegion;
  String? _targetMajorId;
  int _certaintyLevel = 7;
  int _trustScore = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final controller = context.read<AssessmentFlowController>();
        controller.reset();
        controller.loadMajors();
      }
    });
  }

  @override
  void dispose() {
    _targetReasonController.dispose();
    _trustFeedbackController.dispose();
    super.dispose();
  }

  Future<bool> _confirmGuestStart() async {
    if (context.read<AuthProvider>().isAuthenticated || _guestReminderShown) {
      return true;
    }

    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Đăng nhập để lưu kết quả?'),
        content: const Text(
          'Nếu chưa đăng nhập, kết quả bài đánh giá sẽ không được lưu vào '
          'lịch sử và bạn không thể so sánh với các lần làm bài khác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'guest'),
            child: const Text(
              'Tiếp tục không lưu',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.pop(ctx, 'login'),
            child: const Text('Đăng nhập'),
          ),
        ],
      ),
    );

    if (!mounted || choice == null) return false;

    if (choice == 'login') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (!mounted) return false;
      return context.read<AuthProvider>().isAuthenticated;
    }

    _guestReminderShown = true;
    return true;
  }

  Future<void> _startAssessment(AssessmentFlowController vm) async {
    if (!_formKey.currentState!.validate()) return;
    if (_flow == 'flow_b' && _targetMajorId == null) {
      _showMessage('Vui lòng chọn ngành muốn đánh giá.');
      return;
    }

    final auth = context.read<AuthProvider>();
    if (!await _confirmGuestStart()) return;

    await vm.startAssessment(
      flow: _flow,
      audience: _audience,
      preferredRegion: _preferredRegion!,
      userId: auth.userId,
      targetMajorId: _flow == 'flow_b' ? _targetMajorId : null,
      certaintyLevel: _flow == 'flow_b' ? _certaintyLevel : null,
      targetReason: _flow == 'flow_b'
          ? _targetReasonController.text.trim()
          : null,
      onError: _showMessage,
    );
  }

  Future<void> _submitSection(AssessmentFlowController vm) async {
    await vm.submitCurrentSection(onError: _showMessage);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _sectionTitle(String section) {
    const titles = {
      'profile': 'Thông tin học tập',
      'personality': 'Tính cách',
      'holland': 'Sở thích nghề nghiệp',
      'language': 'Năng lực ngoại ngữ',
      'career_opportunity': 'Cơ hội nghề nghiệp',
    };
    return titles[section] ?? 'Đánh giá hướng nghiệp';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AssessmentFlowController>(
      builder: (context, vm, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: vm.step == 4
              ? FloatingActionButton.extended(
                  onPressed: () => showResultChatSheet(
                    context,
                    vm.result?['recommendedMajors'] is List
                        ? vm.result!['recommendedMajors'] as List
                        : <dynamic>[],
                  ),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                  icon: const Icon(Icons.chat_bubble_rounded),
                  label: const Text(
                    'Hỏi Cố vấn AI',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                )
              : null,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Text(
              vm.step == 4 ? 'Kết quả hướng nghiệp' : 'Đánh giá hướng nghiệp',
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
              onPressed: () {
                if (vm.step == 0 || vm.step == 4) {
                  Navigator.pop(context);
                } else {
                  _showMessage('Hãy hoàn thành phần đánh giá hiện tại trước.');
                }
              },
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.contentMaxWidth(context),
                ),
                child: _buildBody(vm),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(AssessmentFlowController vm) {
    switch (vm.step) {
      case 0:
        return _buildSetupForm(vm);
      case 1:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      case 2:
        return _buildQuestion(vm);
      case 3:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                'Đang lưu câu trả lời và tính điểm...',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      case 4:
        return _buildResult(vm);
      case 5:
        return _buildErrorState(vm);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildErrorState(AssessmentFlowController vm) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.warning.withValues(alpha: 0.14),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.warning,
                size: 42,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              vm.errorMessage ?? 'Không thể tải dữ liệu đánh giá.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 18),
            if (vm.canRetry)
              FilledButton.icon(
                onPressed: () => vm.retryPending(_showMessage),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Thử lại'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textPrimary,
                ),
              )
            else
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Quay về'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupForm(AssessmentFlowController vm) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.s(context, 20)),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _introCard(
              Icons.auto_awesome_rounded,
              'Đánh giá theo từng phần',
              'Câu hỏi được lấy từ ngân hàng đánh giá của hệ thống. Kết quả sẽ tổng hợp mức độ phù hợp và ngành học gợi ý.',
            ),
            SizedBox(height: Responsive.s(context, 20)),
            Container(
              padding: EdgeInsets.all(Responsive.s(context, 16)),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _fieldLabel('Đối tượng'),
                  DropdownButtonFormField<String>(
                    initialValue: _audience,
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _inputDecoration('Chọn đối tượng'),
                    items: const [
                      DropdownMenuItem(
                        value: 'student',
                        child: Text('Học sinh THPT'),
                      ),
                      DropdownMenuItem(
                        value: 'freshman',
                        child: Text('Sinh viên năm nhất'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _audience = value);
                    },
                  ),
                  SizedBox(height: Responsive.s(context, 16)),
                  _fieldLabel('Khu vực mong muốn học tập'),
                  DropdownButtonFormField<String>(
                    initialValue: _preferredRegion,
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: _inputDecoration('Chọn khu vực'),
                    validator: (value) => value == null
                        ? 'Vui lòng chọn khu vực mong muốn.'
                        : null,
                    items: const [
                      DropdownMenuItem(value: 'Bac', child: Text('Miền Bắc')),
                      DropdownMenuItem(
                        value: 'Trung',
                        child: Text('Miền Trung'),
                      ),
                      DropdownMenuItem(value: 'Nam', child: Text('Miền Nam')),
                    ],
                    onChanged: (value) {
                      setState(() => _preferredRegion = value);
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: Responsive.s(context, 20)),
            _fieldLabel('Mục tiêu đánh giá'),
            _buildFlowChoice(
              title: 'Khám phá ngành phù hợp',
              description: 'Hệ thống gợi ý các ngành dựa trên câu trả lời.',
              value: 'main',
              icon: Icons.explore_rounded,
            ),
            SizedBox(height: Responsive.s(context, 10)),
            _buildFlowChoice(
              title: 'Đánh giá một ngành cụ thể',
              description: 'So sánh hồ sơ của bạn với ngành đang quan tâm.',
              value: 'flow_b',
              icon: Icons.track_changes_rounded,
            ),
            if (_flow == 'flow_b') ...[
              SizedBox(height: Responsive.s(context, 16)),
              Container(
                padding: EdgeInsets.all(Responsive.s(context, 16)),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _fieldLabel('Ngành muốn đánh giá'),
                    if (vm.isLoadingMajors)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    else if (vm.majors.isEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vm.majorsError ?? 'Chưa có dữ liệu ngành.',
                            style: const TextStyle(color: AppColors.error),
                          ),
                          TextButton(
                            onPressed: vm.loadMajors,
                            child: const Text('Thử tải lại'),
                          ),
                        ],
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue:
                            vm.majors.any(
                              (major) =>
                                  major['id']?.toString() == _targetMajorId,
                            )
                            ? _targetMajorId
                            : null,
                        dropdownColor: AppColors.surface,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: _inputDecoration('Chọn ngành'),
                        items: vm.majors
                            .map<DropdownMenuItem<String>>(
                              (major) => DropdownMenuItem(
                                value: major['id']?.toString(),
                                child: Text(
                                  major['name']?.toString() ??
                                      'Ngành chưa có tên',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _targetMajorId = value);
                        },
                      ),
                    SizedBox(height: Responsive.s(context, 16)),
                    _fieldLabel('Mức độ chắc chắn (1–10)'),
                    DropdownButtonFormField<int>(
                      initialValue: _certaintyLevel,
                      dropdownColor: AppColors.surface,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: _inputDecoration('Mức độ chắc chắn'),
                      items: List.generate(
                        10,
                        (index) => DropdownMenuItem(
                          value: index + 1,
                          child: Text('${index + 1}'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _certaintyLevel = value);
                        }
                      },
                    ),
                    SizedBox(height: Responsive.s(context, 16)),
                    _fieldLabel('Lý do chọn ngành (không bắt buộc)'),
                    TextFormField(
                      controller: _targetReasonController,
                      maxLines: 3,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: _inputDecoration(
                        'Điều gì khiến bạn quan tâm ngành này?',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: Responsive.s(context, 24)),
            FilledButton.icon(
              onPressed: vm.isLoadingMajors && _flow == 'flow_b'
                  ? null
                  : () => _startAssessment(vm),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text(
                'Bắt đầu đánh giá',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowChoice({
    required String title,
    required String description,
    required String value,
    required IconData icon,
  }) {
    final selected = _flow == value;
    return InkWell(
      onTap: () => setState(() => _flow = value),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (selected ? AppColors.primaryDark : AppColors.success)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? AppColors.primaryDark : AppColors.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primaryDark : AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(AssessmentFlowController vm) {
    final question = vm.questions[vm.currentQuestionIndex];
    final questionId = question['id']?.toString() ?? '';
    final answer = vm.answers[questionId];
    final progress = (vm.currentQuestionIndex + 1) / vm.questions.length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.s(context, 20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
                  _sectionTitle(vm.section),
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Câu ${vm.currentQuestionIndex + 1} / ${vm.questions.length}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.chip,
              color: AppColors.primary,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  question['text']?.toString() ??
                      question['questionText']?.toString() ??
                      'Câu hỏi',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17.5,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                _buildAnswerInput(question, questionId, answer),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: vm.currentQuestionIndex == 0
                    ? null
                    : vm.goToPreviousQuestion,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Quay lại'),
              ),
              const Spacer(),
              if (vm.currentQuestionIndex < vm.questions.length - 1)
                FilledButton.icon(
                  onPressed: vm.hasAnsweredCurrentQuestion
                      ? vm.goToNextQuestion
                      : null,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text(
                    'Tiếp tục',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: vm.allQuestionsAnswered
                      ? () => _submitSection(vm)
                      : null,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text(
                    'Hoàn thành phần',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerInput(Map question, String questionId, dynamic answer) {
    final type = question['type']?.toString() ?? '';
    if (type == 'text') {
      return TextFormField(
        key: ValueKey(questionId),
        initialValue: answer?.toString(),
        maxLines: 4,
        onChanged: (value) {
          context.read<AssessmentFlowController>().selectAnswer(
            questionId,
            value,
          );
        },
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: _inputDecoration('Nhập câu trả lời'),
      );
    }

    final options = question['options'] is List
        ? question['options'] as List
        : <dynamic>[];
    if (type == 'likert5' && options.isEmpty) {
      return Row(
        children: List.generate(5, (index) {
          final value = index + 1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _answerTile(
                label: '$value',
                selected: answer == value || answer?.toString() == '$value',
                onTap: () => context
                    .read<AssessmentFlowController>()
                    .selectAnswer(questionId, value),
                compact: true,
              ),
            ),
          );
        }),
      );
    }

    final isMultiple = type == 'multi_choice' || type == 'ranking';
    if (options.isEmpty) {
      return const Text(
        'Câu hỏi này chưa có lựa chọn khả dụng.',
        style: TextStyle(color: AppColors.error),
      );
    }

    return Column(
      children: options.map<Widget>((option) {
        final selectionKey = option is Map
            ? option['id'] ?? option['value'] ?? option['text']
            : option;
        final label = option is Map
            ? option['text'] ?? option['label'] ?? selectionKey
            : option;
        final selected = answer is List
            ? answer.any(
                (selectedValue) =>
                    selectedValue?.toString() == selectionKey?.toString(),
              )
            : answer?.toString() == selectionKey?.toString();

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _answerTile(
            label: label?.toString() ?? '',
            selected: selected,
            onTap: () {
              final controller = context.read<AssessmentFlowController>();
              if (isMultiple) {
                final selectedValues = answer is List
                    ? List<dynamic>.from(answer)
                    : <dynamic>[];
                final alreadySelected = selectedValues.any(
                  (selectedValue) =>
                      selectedValue?.toString() == selectionKey?.toString(),
                );
                if (alreadySelected) {
                  selectedValues.removeWhere(
                    (selectedValue) =>
                        selectedValue?.toString() == selectionKey?.toString(),
                  );
                } else {
                  selectedValues.add(selectionKey);
                }
                controller.selectAnswer(questionId, selectedValues);
              } else {
                controller.selectAnswer(questionId, selectionKey);
              }
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _answerTile({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: compact ? null : double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 14,
          vertical: compact ? 14 : 15,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.16)
              : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: compact
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            if (!compact)
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.primaryDark : AppColors.textHint,
                size: 20,
              ),
            if (!compact) const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                textAlign: compact ? TextAlign.center : TextAlign.start,
                style: TextStyle(
                  color: selected ? AppColors.textPrimary : AppColors.textBody,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(AssessmentFlowController vm) {
    final result = vm.result ?? {};
    final majors = result['recommendedMajors'] is List
        ? result['recommendedMajors'] as List
        : <dynamic>[];
    final strengths = result['strengths'] is List
        ? (result['strengths'] as List)
              .map((value) => value.toString())
              .toList()
        : <String>[];
    final improvements = result['improvementAreas'] is List
        ? (result['improvementAreas'] as List)
              .map((value) => value.toString())
              .toList()
        : <String>[];
    final score = result['fitScore'];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Responsive.s(context, 20),
        Responsive.s(context, 20),
        Responsive.s(context, 20),
        Responsive.s(context, 88),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _introCard(
            Icons.verified_rounded,
            result['fitLevel']?.toString() ?? 'Đã hoàn thành đánh giá',
            'Kết quả được tổng hợp từ các câu trả lời và hồ sơ ngành trên hệ thống.',
          ),
          if (score != null) ...[
            const SizedBox(height: 16),
            Container(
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
                    '$score%',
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
            _fieldLabel('Ngành học được gợi ý'),
            ...majors.take(3).map((major) {
              if (major is! Map) return const SizedBox.shrink();
              final schools = major['suggestedSchools'] is List
                  ? major['suggestedSchools'] as List
                  : <dynamic>[];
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
                              '${major['fitScore']}%',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (schools.isNotEmpty) ...[
                      const Divider(height: 20),
                      const Text(
                        'Trường và điểm chuẩn tham khảo',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...schools
                          .take(3)
                          .whereType<Map>()
                          .map((s) => _suggestedSchool(s)),
                    ],
                    _buildMajorDetails(major),
                  ],
                ),
              );
            }),
          ],
          if (strengths.isNotEmpty) ...[
            const SizedBox(height: 14),
            _fieldLabel('Điểm mạnh'),
            ...strengths.map(_bulletItem),
          ],
          if (improvements.isNotEmpty) ...[
            const SizedBox(height: 14),
            _fieldLabel('Có thể phát triển'),
            ...improvements.map(_bulletItem),
          ],
          if (result['actionRecommendation'] != null) ...[
            const SizedBox(height: 16),
            _fieldLabel('Định hướng tiếp theo'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                result['actionRecommendation'].toString(),
                style: const TextStyle(color: AppColors.textBody, height: 1.5),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _fieldLabel('Bạn có tin tưởng kết quả này không?'),
                Row(
                  children: List.generate(
                    5,
                    (index) => IconButton(
                      onPressed: vm.trustSubmitted
                          ? null
                          : () => setState(() => _trustScore = index + 1),
                      icon: Icon(
                        index < _trustScore
                            ? Icons.star_rounded
                            : Icons.star_border,
                        color: AppColors.warning,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                TextFormField(
                  controller: _trustFeedbackController,
                  enabled: !vm.trustSubmitted && !vm.isSubmittingTrust,
                  maxLines: 2,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: _inputDecoration('Góp ý thêm (không bắt buộc)'),
                ),
                const SizedBox(height: 10),
                if (vm.trustSubmitted)
                  Text(
                    vm.trustAction ?? 'Cảm ơn bạn đã gửi phản hồi.',
                    style: const TextStyle(
                      color: AppColors.success,
                      height: 1.4,
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: vm.isSubmittingTrust
                        ? null
                        : () async {
                            final submitted = await vm.submitTrustFeedback(
                              trustScore: _trustScore,
                              feedbackText: _trustFeedbackController.text
                                  .trim(),
                              onError: _showMessage,
                            );
                            if (submitted) {
                              _showMessage('Đã ghi nhận phản hồi của bạn.');
                            }
                          },
                    icon: const Icon(Icons.rate_review_outlined),
                    label: Text(
                      vm.isSubmittingTrust
                          ? 'Đang gửi...'
                          : 'Gửi đánh giá kết quả',
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.home_rounded),
            label: const Text(
              'Về trang chủ',
              style: TextStyle(fontWeight: FontWeight.bold),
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
                'Điểm chuẩn: $cutoffScore${scoreScale == null ? '' : '/$scoreScale'}',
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

  Widget _buildMajorDetails(Map major) {
    final careerPaths = major['careerPaths'] is List
        ? (major['careerPaths'] as List).map((item) => item.toString()).toList()
        : <String>[];
    final relatedMajors = major['relatedMajors'] is List
        ? (major['relatedMajors'] as List)
              .map((item) => item.toString())
              .toList()
        : <String>[];

    if (major['category'] == null &&
        careerPaths.isEmpty &&
        relatedMajors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (major['category'] != null)
            Text(
              'Lĩnh vực: ${major['category']}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          if (careerPaths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Vị trí nghề nghiệp: ${careerPaths.join(', ')}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          if (relatedMajors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Ngành liên quan: ${relatedMajors.join(', ')}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 17,
          ),
          const SizedBox(width: 8),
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

  Widget _introCard(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(18),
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
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryDark, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryDark, width: 1.5),
      ),
    );
  }
}
