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
          'Khám Phá Nhanh Ngành Nghề',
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
                      // Thanh tìm kiếm nâng cấp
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
                                      'Nhập tên ngành nghề (VD: Lập trình Flutter)...',
                                  hintStyle: TextStyle(
                                    color: AppColors.textHint,
                                    fontSize: 13,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) => _onSearch(vm),
                              ),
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
                      SizedBox(height: Responsive.s(context, 22)),

                      // Nội dung hiển thị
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

    if (vm.exploreData == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  size: 52,
                  color: AppColors.primaryDark,
                ),
              ),
              SizedBox(height: Responsive.s(context, 16)),
              Text(
                'Tra cứu nhanh ngành nghề',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: Responsive.font(context, 16),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: Responsive.s(context, 6)),
              Text(
                'Nhập từ khóa ngành nghề bất kỳ để AI tổng hợp mô tả công việc và bộ kỹ năng cần thiết.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: Responsive.font(context, 13),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final overview =
        vm.exploreData!['overview']?.toString() ?? 'Chưa có thông tin.';
    final skills = vm.exploreData!['skills'] as List? ?? [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              const SizedBox(width: 8),
              Text(
                'Tổng Quan Ngành Nghề',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: Responsive.font(context, 15),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: Responsive.s(context, 12)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(Responsive.s(context, 18)),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              overview,
              style: TextStyle(
                color: AppColors.textBody,
                height: 1.55,
                fontSize: Responsive.font(context, 13.5),
              ),
            ),
          ),
          SizedBox(height: Responsive.s(context, 22)),
          if (skills.isNotEmpty) ...[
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
                  'Kỹ Năng Cần Có',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: Responsive.font(context, 15),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Responsive.s(context, 12)),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: skills.map((s) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 16,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.toString(),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: Responsive.font(context, 12.5),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
