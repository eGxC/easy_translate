import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Pixel-perfect implementation of Login screen
/// Design: đăng_nhập_/_đăng_ký_easytranslate_ai_2
/// Matches 100% with HTML design from code.html
///
/// FIXED: Integrated with AuthBloc for proper state management
class SocialLoginPage extends StatelessWidget {
  const SocialLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(AppConstants.routeHome);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'Đóng',
                textColor: Colors.white,
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Header Section with Background Image (320px height)
                _buildHeader(),

                // Main Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0), // px-6
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480), // max-w-[480px]
                    child: Column(
                      children: [
                        const SizedBox(height: 24), // pt-6

                        // Welcome Text
                        _buildWelcomeSection(),

                        const SizedBox(height: 40), // mb-10

                        // Social Login Buttons
                        _buildSocialLoginButtons(context, isLoading),

                        const SizedBox(height: 32), // mt-8

                        // Terms and Privacy
                        _buildTermsSection(context),

                        const SizedBox(height: 24), // pb-10
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Header with background image and app logo
  /// HTML: h-[320px] rounded-b-[2.5rem]
  static Widget _buildHeader() {
    return Container(
      height: 320, // h-[320px]
      width: double.infinity,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40), // rounded-b-[2.5rem] = 40px
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Stack(
        children: [
          // Background Image
          // HTML: bg-center bg-no-repeat bg-cover
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              image: DecorationImage(
                image: const AssetImage('assets/images/login/background.jpg'),
                fit: BoxFit.cover,
                alignment: Alignment.center,
                onError: (exception, stackTrace) {
                  debugPrint('Failed to load background image: $exception');
                },
              ),
            ),
          ),

          // Gradient Overlay
          // HTML: bg-gradient-to-t from-background-light via-background-light/40 to-transparent
          // dark:from-background-dark dark:via-background-dark/60 dark:to-transparent
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent, // to-transparent
                  AppColors.background.withValues(alpha: 0.6), // via-background-dark/60
                  AppColors.background, // from-background-dark
                ],
              ),
            ),
          ),

          // App Logo and Name
          // HTML: flex flex-col items-center justify-center pt-8
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 32.0), // pt-8
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Icon
                  // HTML: h-20 w-20 bg-primary rounded-2xl transform rotate-3
                  // shadow-lg shadow-primary/40
                  Transform.rotate(
                    angle: 0.05235, // rotate-3 = ~3 degrees = 0.05235 radians
                    child: Container(
                      height: 80, // h-20 (20 * 4 = 80px)
                      width: 80, // w-20
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16), // rounded-2xl
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4), // shadow-primary/40
                            blurRadius: 20, // shadow-lg
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.translate,
                        size: 40, // text-[40px]
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16), // mb-4

                  // App Name
                  // HTML: text-3xl font-bold tracking-tight drop-shadow-md
                  Text(
                    'EasyTranslate AI',
                    style: TextStyle(
                      fontSize: 30, // text-3xl (1.875rem = 30px)
                      fontWeight: FontWeight.bold, // font-bold
                      letterSpacing: -0.5, // tracking-tight
                      color: AppColors.textPrimary,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Welcome Section
  /// HTML: text-center mb-10
  static Widget _buildWelcomeSection() {
    return const Column(
      children: [
        // Title: text-[32px] font-bold leading-tight mb-3
        Text(
          'Chào mừng trở lại',
          style: TextStyle(
            fontSize: 32, // text-[32px]
            fontWeight: FontWeight.bold, // font-bold
            height: 1.2, // leading-tight
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 12), // mb-3

        // Subtitle: text-base
        Text(
          'Đăng nhập để tiếp tục dịch thuật không giới hạn',
          style: TextStyle(
            fontSize: 16, // text-base
            color: AppColors.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Social Login Buttons
  /// HTML: flex flex-col gap-4
  static Widget _buildSocialLoginButtons(BuildContext context, bool isLoading) {
    return Column(
      children: [
        // Google Sign-In Button
        _SocialLoginButton(
          onPressed: isLoading
              ? null
              : () => context.read<AuthBloc>().add(
                    const AuthSignInWithGoogleRequested(),
                  ),
          iconPath: 'assets/images/login/google_logo.png',
          label: 'Tiếp tục với Google',
          isLoading: isLoading,
        ),

        const SizedBox(height: 16), // gap-4

        // Facebook Sign-In Button (Coming Soon)
        _SocialLoginButton(
          onPressed: isLoading
              ? null
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đăng nhập Facebook sẽ sớm ra mắt!'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
          iconPath: 'assets/images/login/facebook_logo.png',
          label: 'Tiếp tục với Facebook',
          isLoading: isLoading,
        ),

        const SizedBox(height: 16), // gap-4

        // Apple Sign-In Button (FIXED: Using Icons.apple instead of phone_iphone)
        _SocialLoginButton(
          onPressed: isLoading
              ? null
              : () => context.read<AuthBloc>().add(
                    const AuthSignInWithAppleRequested(),
                  ),
          icon: const Icon(
            Icons.apple, // FIXED: Correct Apple icon
            size: 26, // text-[26px]
            color: AppColors.textPrimary,
          ),
          label: 'Tiếp tục với Apple',
          isLoading: isLoading,
        ),
      ],
    );
  }

  /// Terms and Privacy Section
  /// HTML: mt-8 text-center px-4
  /// FIXED: Implemented actual link handlers
  static Widget _buildTermsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0), // px-4
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 12, // text-xs
            color: AppColors.textTertiary, // dark:text-[#5e768d]
            height: 1.5, // leading-relaxed
          ),
          children: [
            const TextSpan(
              text: 'Bằng việc tiếp tục, bạn đồng ý với ',
            ),
            WidgetSpan(
              child: GestureDetector(
                onTap: () => _openTermsOfService(context),
                child: const Text(
                  'Điều khoản dịch vụ',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    decoration: TextDecoration.underline, // underline
                  ),
                ),
              ),
            ),
            const TextSpan(text: ' và '),
            WidgetSpan(
              child: GestureDetector(
                onTap: () => _openPrivacyPolicy(context),
                child: const Text(
                  'Chính sách bảo mật',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    decoration: TextDecoration.underline, // underline
                  ),
                ),
              ),
            ),
            const TextSpan(text: ' của chúng tôi.'),
          ],
        ),
      ),
    );
  }

  /// Open Terms of Service
  /// FIXED: Implemented with url_launcher
  static Future<void> _openTermsOfService(BuildContext context) async {
    final uri = Uri.parse(AppConfig.termsOfServiceUrl);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: Show dialog
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Điều khoản dịch vụ'),
              content: const SingleChildScrollView(
                child: Text(
                  'Điều khoản dịch vụ sẽ được cập nhật tại đây.\n\n'
                  'Vui lòng liên hệ support@easytranslate.ai để biết thêm chi tiết.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đóng'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error opening terms: $e');
    }
  }

  /// Open Privacy Policy
  /// FIXED: Implemented with url_launcher
  static Future<void> _openPrivacyPolicy(BuildContext context) async {
    final uri = Uri.parse(AppConfig.privacyPolicyUrl);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: Show dialog
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Chính sách bảo mật'),
              content: const SingleChildScrollView(
                child: Text(
                  'Chính sách bảo mật sẽ được cập nhật tại đây.\n\n'
                  'Vui lòng liên hệ support@easytranslate.ai để biết thêm chi tiết.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đóng'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error opening privacy policy: $e');
    }
  }
}

/// Social Login Button Widget
/// HTML: h-14 rounded-xl border shadow-sm
/// FIXED: Added error builder for images and loading state
class _SocialLoginButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? iconPath;
  final Widget? icon;
  final String label;
  final bool isLoading;

  const _SocialLoginButton({
    required this.onPressed,
    this.iconPath,
    this.icon,
    required this.label,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56, // h-14 (14 * 4 = 56px)
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          // HTML: bg-white dark:bg-[#192633]
          backgroundColor: AppColors.surface,
          // HTML: border-slate-200 dark:border-[#324d67]
          side: const BorderSide(
            color: AppColors.surfaceLight,
            width: 1,
          ),
          // HTML: rounded-xl
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // rounded-xl = 0.75rem = 12px
          ),
          // HTML: px-4
          padding: const EdgeInsets.symmetric(horizontal: 16),
          elevation: 0,
          shadowColor: Colors.black.withValues(alpha: 0.1),
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : Stack(
                children: [
                  // Icon on the left
                  // HTML: absolute left-4 top-1/2 -translate-y-1/2
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: iconPath != null
                          ? Image.asset(
                              iconPath!,
                              width: 24, // h-6 w-6
                              height: 24,
                              // FIXED: Added error builder for graceful degradation
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback to appropriate icon based on the provider
                                if (iconPath!.contains('google')) {
                                  return const Icon(
                                    Icons.g_mobiledata,
                                    size: 24,
                                    color: AppColors.textPrimary,
                                  );
                                } else if (iconPath!.contains('facebook')) {
                                  return const Icon(
                                    Icons.facebook,
                                    size: 24,
                                    color: AppColors.textPrimary,
                                  );
                                }
                                return const Icon(
                                  Icons.login,
                                  size: 24,
                                  color: AppColors.textPrimary,
                                );
                              },
                            )
                          : icon ?? const SizedBox.shrink(),
                    ),
                  ),

                  // Label in the center
                  // HTML: w-full text-center font-semibold
                  Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600, // font-semibold
                        color: AppColors.textPrimary, // dark:text-white
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
