import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/settings_cubit.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
    // Check auth status and load settings on page load
    context.read<AuthBloc>().add(const AuthCheckRequested());
    context.read<SettingsCubit>().loadSettings();
  }

  Future<void> _loadAppInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cài đặt'),
        backgroundColor: AppColors.background,
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          return BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settingsState) {
              return ListView(
                children: [
                  // User/Login Section at top
                  _buildUserSection(authState),
                  _buildSection(
                    title: 'TỔNG QUAN',
                    children: [
                      _buildSettingsTile(
                        icon: Icons.language,
                        title: 'Ngôn ngữ ứng dụng',
                        subtitle: _getLanguageName(settingsState.settings.appLanguage),
                        onTap: () => _showLanguageDialog(context, settingsState),
                      ),
                      _buildSettingsTile(
                        icon: Icons.palette,
                        title: 'Giao diện',
                        subtitle: _getThemeName(settingsState.settings.themeMode),
                        onTap: () => _showThemeDialog(context, settingsState),
                      ),
                    ],
                  ),
                  _buildSection(
                    title: 'DỊCH VỤ',
                    children: [
                      _buildSettingsTile(
                        icon: Icons.translate,
                        title: 'Dịch vụ dịch',
                        subtitle: _getServiceName(settingsState.settings.translationService),
                        onTap: () => _showTranslationServiceDialog(context, settingsState),
                      ),
                      _buildSettingsTile(
                        icon: Icons.download,
                        title: 'Ngôn ngữ ngoại tuyến',
                        subtitle: 'Tải mô hình dịch offline',
                        onTap: () => context.push(AppConstants.routeOfflineLanguages),
                      ),
                    ],
                  ),
                  _buildSection(
                    title: 'BẢO MẬT',
                    children: [
                      _buildSettingsTile(
                        icon: Icons.history,
                        title: 'Tự động xóa lịch sử',
                        subtitle: settingsState.settings.autoDeleteHistory
                            ? 'Sau ${settingsState.settings.autoDeleteAfterDays} ngày'
                            : 'Tắt',
                        onTap: () => _showAutoDeleteDialog(context, settingsState),
                      ),
                      _buildSettingsTile(
                        icon: Icons.cloud_off,
                        title: 'Chế độ ngoại tuyến',
                        subtitle: settingsState.settings.offlineMode ? 'Bật' : 'Tắt',
                        onTap: () => context
                            .read<SettingsCubit>()
                            .toggleOfflineMode(!settingsState.settings.offlineMode),
                      ),
                    ],
                  ),
                  _buildSection(
                    title: 'HỖ TRỢ',
                    children: [
                      _buildSettingsTile(
                        icon: Icons.feedback,
                        title: 'Gửi phản hồi',
                        onTap: () => _sendFeedbackEmail(),
                      ),
                      _buildSettingsTile(
                        icon: Icons.rate_review,
                        title: 'Đánh giá ứng dụng',
                        onTap: () => _openAppStore(),
                      ),
                      _buildSettingsTile(
                        icon: Icons.privacy_tip,
                        title: 'Chính sách bảo mật',
                        onTap: () => _openPrivacyPolicy(),
                      ),
                      _buildSettingsTile(
                        icon: Icons.description,
                        title: 'Điều khoản sử dụng',
                        onTap: () => _openTermsOfService(),
                      ),
                    ],
                  ),
                  _buildSection(
                    title: 'THÔNG TIN',
                    children: [
                      _buildSettingsTile(
                        icon: Icons.info,
                        title: 'Phiên bản',
                        subtitle: _appVersion.isNotEmpty ? _appVersion : 'Đang tải...',
                      ),
                      _buildSettingsTile(
                        icon: Icons.code,
                        title: 'Mã nguồn mở',
                        subtitle: 'VIBEStudio',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Made with ❤️ by VIBEStudio',
                      style: TextStyle(
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildUserSection(AuthState state) {
    // Check if user is authenticated
    if (state is AuthAuthenticated) {
      final user = state.user;
      // Show user info when logged in
      return Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.surfaceLight.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                // User Avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName ?? 'User',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email ?? 'No email',
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // Premium Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: user.hasActivePremium
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.accent2.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.hasActivePremium ? 'PREMIUM' : 'FREE',
                    style: TextStyle(
                      color: user.hasActivePremium ? AppColors.primary : AppColors.accent2,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Logout Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: InkWell(
              onTap: () {
                final authBloc = context.read<AuthBloc>();
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    backgroundColor: AppColors.surface,
                    title: const Text('Đăng xuất'),
                    content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          authBloc.add(const AuthSignOutRequested());
                        },
                        child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Đăng xuất',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      // Show login button when not logged in
      return Container(
        margin: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: () {
            // Navigate to login page
            context.push(AppConstants.routeLogin);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.login, size: 20),
              SizedBox(width: 8),
              Text(
                'Đăng nhập',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.surfaceLight,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }

  // ==================== Dialog Helpers ====================

  void _showLanguageDialog(BuildContext context, SettingsState state) {
    final settingsCubit = context.read<SettingsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Ngôn ngữ ứng dụng'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Tiếng Việt'),
              value: 'vi',
              groupValue: state.settings.appLanguage,
              onChanged: (value) {
                if (value != null) {
                  settingsCubit.updateAppLanguage(value);
                  Navigator.pop(dialogContext);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: state.settings.appLanguage,
              onChanged: (value) {
                if (value != null) {
                  settingsCubit.updateAppLanguage(value);
                  Navigator.pop(dialogContext);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context, SettingsState state) {
    final settingsCubit = context.read<SettingsCubit>();
    final themeCubit = context.read<ThemeCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Giao diện'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Tối'),
              value: 'dark',
              groupValue: state.settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  settingsCubit.updateThemeMode(value);
                  themeCubit.setThemeMode(value);
                  Navigator.pop(dialogContext);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Sáng'),
              value: 'light',
              groupValue: state.settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  settingsCubit.updateThemeMode(value);
                  themeCubit.setThemeMode(value);
                  Navigator.pop(dialogContext);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Theo hệ thống'),
              value: 'system',
              groupValue: state.settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  settingsCubit.updateThemeMode(value);
                  themeCubit.setThemeMode(value);
                  Navigator.pop(dialogContext);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTranslationServiceDialog(BuildContext context, SettingsState state) {
    final settingsCubit = context.read<SettingsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Dịch vụ dịch'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildServiceOption(
              dialogContext: dialogContext,
              settingsCubit: settingsCubit,
              value: 'google',
              title: 'Google Translate',
              subtitle: 'Miễn phí, hỗ trợ 100+ ngôn ngữ',
              icon: Icons.g_translate,
              groupValue: state.settings.translationService,
            ),
            const SizedBox(height: 8),
            _buildServiceOption(
              dialogContext: dialogContext,
              settingsCubit: settingsCubit,
              value: 'cloudflare',
              title: 'Cloudflare AI',
              subtitle: 'Dịch AI nhanh, bảo mật cao',
              icon: Icons.cloud,
              groupValue: state.settings.translationService,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceOption({
    required BuildContext dialogContext,
    required SettingsCubit settingsCubit,
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required String groupValue,
  }) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () {
        settingsCubit.updateTranslationService(value);
        Navigator.pop(dialogContext);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.surfaceLight.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.2)
                    : AppColors.surfaceLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _showAutoDeleteDialog(BuildContext context, SettingsState initialState) {
    final settingsCubit = context.read<SettingsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => BlocBuilder<SettingsCubit, SettingsState>(
        bloc: settingsCubit,
        builder: (context, state) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Tự động xóa lịch sử'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                title: const Text('Bật tự động xóa'),
                value: state.settings.autoDeleteHistory,
                onChanged: (value) {
                  if (value != null) {
                    settingsCubit.toggleAutoDeleteHistory(value);
                  }
                },
              ),
              if (state.settings.autoDeleteHistory) ...[
                const SizedBox(height: 16),
                const Text('Xóa sau:'),
                const SizedBox(height: 8),
                ...['7', '30', '90'].map((days) {
                  return RadioListTile<String>(
                    title: Text('$days ngày'),
                    value: days,
                    groupValue: state.settings.autoDeleteAfterDays.toString(),
                    onChanged: (value) {
                      if (value != null) {
                        settingsCubit.updateAutoDeleteAfterDays(int.parse(value));
                      }
                    },
                  );
                }),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== URL Launch Helpers ====================

  Future<void> _sendFeedbackEmail() async {
    try {
      await UrlLauncherHelper.sendEmail(
        email: 'support@vibestudio.com',
        subject: 'EasyTranslate Feedback',
        body: 'App Version: $_appVersion\n\nFeedback:\n',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể gửi email: $e')),
        );
      }
    }
  }

  Future<void> _openAppStore() async {
    try {
      await UrlLauncherHelper.openAppStore();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể mở App Store: $e')),
        );
      }
    }
  }

  Future<void> _openPrivacyPolicy() async {
    try {
      await UrlLauncherHelper.openUrl(
        'https://vibestudio.com/privacy',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể mở trang bảo mật: $e')),
        );
      }
    }
  }

  Future<void> _openTermsOfService() async {
    try {
      await UrlLauncherHelper.openUrl(
        'https://vibestudio.com/terms',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể mở điều khoản: $e')),
        );
      }
    }
  }

  // ==================== Helper Methods ====================

  String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'vi':
      default:
        return 'Tiếng Việt';
    }
  }

  String _getThemeName(String mode) {
    switch (mode) {
      case 'light':
        return 'Sáng';
      case 'system':
        return 'Theo hệ thống';
      case 'dark':
      default:
        return 'Tối';
    }
  }

  String _getServiceName(String service) {
    switch (service) {
      case 'cloudflare':
        return 'Cloudflare AI';
      case 'google':
      default:
        return 'Google Translate';
    }
  }
}
