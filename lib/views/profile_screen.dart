import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../viewmodels/profile_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _fullNameController = TextEditingController();
  final _hobbyController = TextEditingController();
  final _ageController = TextEditingController();
  final _locationController = TextEditingController();
  String _educationLevel = 'Đại học';

  final List<String> _educationOptions = [
    'Học sinh THCS',
    'Học sinh THPT',
    'Cao đẳng',
    'Đại học',
    'Sinh viên năm nhất',
    'Đã đi làm',
  ];

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _fullNameController.text = auth.fullName;
    _hobbyController.text = auth.hobby;
    _locationController.text = auth.userProfile?['location']?.toString() ?? '';
    if (auth.educationLevel.isNotEmpty) {
      _educationLevel = auth.educationLevel;
      if (!_educationOptions.contains(_educationLevel)) {
        _educationOptions.add(_educationLevel);
      }
    }
    if (auth.userProfile?['age'] != null) {
      _ageController.text = auth.userProfile!['age'].toString();
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _hobbyController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _save(ProfileViewModel vm, AuthProvider auth) async {
    final success = await vm.updateProfile(
      auth,
      fullName: _fullNameController.text.trim(),
      educationLevel: _educationLevel,
      hobby: _hobbyController.text.trim(),
      age: int.tryParse(_ageController.text.trim()),
      location: _locationController.text.trim(),
      onError: (msg) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật hồ sơ thành công!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
        title: Text(
          'Hồ Sơ Cá Nhân',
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
              onPressed: () async {
                await auth.logout();
                if (context.mounted) Navigator.pop(context);
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                foregroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: const Text(
                'Đăng xuất',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Consumer<ProfileViewModel>(
              builder: (context, vm, child) {
                return SingleChildScrollView(
                  padding: EdgeInsets.all(Responsive.s(context, 20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Thẻ tóm tắt đầu trang
                      _buildProfileBanner(context, auth),
                      SizedBox(height: Responsive.s(context, 20)),

                      // Nhóm 1: Thông tin cơ bản
                      _buildSectionCard(
                        context,
                        title: 'Thông tin cơ bản',
                        accentColor: AppColors.primary,
                        children: [
                          TextFormField(
                            controller: _fullNameController,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDecoration(
                              label: 'Họ và tên',
                              icon: Icons.person_outline_rounded,
                            ),
                          ),
                          SizedBox(height: Responsive.s(context, 16)),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _ageController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: _inputDecoration(
                                    label: 'Tuổi',
                                    icon: Icons.cake_outlined,
                                  ),
                                ),
                              ),
                              SizedBox(width: Responsive.s(context, 12)),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _locationController,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: _inputDecoration(
                                    label: 'Khu vực sinh sống',
                                    icon: Icons.location_on_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.s(context, 16)),

                      // Nhóm 2: Học vấn & Sở thích
                      _buildSectionCard(
                        context,
                        title: 'Học vấn & Sở thích',
                        accentColor: AppColors.success,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _educationLevel,
                            dropdownColor: AppColors.surface,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDecoration(
                              label: 'Trình độ',
                              icon: Icons.school_outlined,
                            ),
                            items: _educationOptions
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _educationLevel = val);
                              }
                            },
                          ),
                          SizedBox(height: Responsive.s(context, 16)),
                          TextFormField(
                            controller: _hobbyController,
                            textAlignVertical: TextAlignVertical.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDecoration(
                              label: 'Sở thích cá nhân',
                              icon: Icons.favorite_border_rounded,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.s(context, 26)),

                      // Nút lưu
                      SizedBox(
                        height: Responsive.s(context, 50),
                        child: ElevatedButton.icon(
                          onPressed: vm.isSaving ? null : () => _save(vm, auth),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: vm.isSaving
                              ? const SizedBox.shrink()
                              : const Icon(Icons.check_rounded, size: 20),
                          label: vm.isSaving
                              ? SizedBox(
                                  width: Responsive.s(context, 22),
                                  height: Responsive.s(context, 22),
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.textPrimary,
                                  ),
                                )
                              : const Text(
                                  'LƯU THÔNG TIN',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                        ),
                      ),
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

  Widget _buildProfileBanner(BuildContext context, AuthProvider auth) {
    final displayName = auth.fullName.isNotEmpty
        ? auth.fullName
        : 'Học Viên Hướng Nghiệp';

    return Container(
      padding: EdgeInsets.all(Responsive.s(context, 18)),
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
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryDark.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: CircleAvatar(
              radius: Responsive.s(context, 26),
              backgroundColor: AppColors.primary.withValues(alpha: 0.22),
              child: Icon(
                Icons.person_rounded,
                size: Responsive.s(context, 30),
                color: AppColors.primaryDark,
              ),
            ),
          ),
          SizedBox(width: Responsive.s(context, 14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: Responsive.font(context, 16),
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _educationLevel,
                    style: TextStyle(
                      fontSize: Responsive.font(context, 11.5),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required Color accentColor,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(Responsive.s(context, 16)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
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
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: Responsive.font(context, 14),
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: Responsive.s(context, 14)),
          ...children,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.primaryDark, size: 20),
      filled: true,
      fillColor: AppColors.background,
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
