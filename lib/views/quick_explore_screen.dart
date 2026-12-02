import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/quick_explore_viewmodel.dart';

class QuickExploreScreen extends StatefulWidget {
  const QuickExploreScreen({super.key});

  @override
  State<QuickExploreScreen> createState() => _QuickExploreScreenState();
}

class _QuickExploreScreenState extends State<QuickExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuickExploreViewModel>().searchCareer();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(QuickExploreViewModel vm) {
    FocusScope.of(context).unfocus();
    vm.searchCareer(_searchController.text);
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
          'Từ Điển Ngành Nghề & Xu Hướng',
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
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Consumer<QuickExploreViewModel>(
              builder: (context, vm, child) {
                return Padding(
                  padding: EdgeInsets.all(Responsive.s(context, 20)),
                  child: Column(
                    children: [
                      // Thanh tìm kiếm
                      Container(
                        padding: EdgeInsets.only(
                          left: Responsive.s(context, 16),
                          right: Responsive.s(context, 6),
                          top: Responsive.s(context, 4),
                          bottom: Responsive.s(context, 4),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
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
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.primaryDark,
                            ),
                            SizedBox(width: Responsive.s(context, 10)),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                ),
                                decoration: const InputDecoration(
                                  hintText:
                                      'Tìm nghề nghiệp, ngành học, kỹ năng...',
                                  hintStyle: TextStyle(
                                    color: AppColors.textHint,
                                    fontSize: 13,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) => _onSearch(vm),
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  _onSearch(vm);
                                },
                              ),
                            Material(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _onSearch(vm),
                                child: Padding(
                                  padding: EdgeInsets.all(
                                    Responsive.s(context, 10),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppColors.textPrimary,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: Responsive.s(context, 18)),

                      // Danh sách kết quả
                      Expanded(child: _buildResultContent(vm)),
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

  Widget _buildResultContent(QuickExploreViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            vm.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      );
    }

    if (vm.careers.isEmpty) {
      return Center(
        child: Text(
          'Không tìm thấy nghề nghiệp phù hợp với từ khóa.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: Responsive.font(context, 14),
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: vm.careers.length,
      separatorBuilder: (_, __) => SizedBox(height: Responsive.s(context, 14)),
      itemBuilder: (context, index) {
        final item = vm.careers[index];
        final name = item['name']?.toString() ?? 'Nghề nghiệp';
        final majorName = item['majorName']?.toString() ?? '';
        final category = item['category']?.toString() ?? '';
        final description = item['description']?.toString() ?? '';
        final skills = (item['skillsRequired'] as List? ?? [])
            .map((e) => e.toString())
            .toList();
        final subjects = (item['subjectRequirements'] as List? ?? [])
            .map((e) => e.toString())
            .toList();
        final outlook = item['jobOutlook'] is Map
            ? Map<String, dynamic>.from(item['jobOutlook'] as Map)
            : <String, dynamic>{};

        return Container(
          padding: EdgeInsets.all(Responsive.s(context, 16)),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.work_outline_rounded,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: Responsive.font(context, 15.5),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ngành: $majorName${category.isNotEmpty ? ' • $category' : ''}',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: Responsive.font(context, 12),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.textBody,
                    fontSize: Responsive.font(context, 13),
                    height: 1.45,
                  ),
                ),
              ],
              if (outlook.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Xu hướng việc làm: ${outlook['trend'] ?? outlook['demand'] ?? outlook.values.join(' • ')}',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: Responsive.font(context, 12),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (subjects.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Tổ hợp môn xét tuyển: ${subjects.join(', ')}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: Responsive.font(context, 12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (skills.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: skills.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: Responsive.font(context, 11.5),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
