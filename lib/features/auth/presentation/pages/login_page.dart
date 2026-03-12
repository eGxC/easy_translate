import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Pixel-perfect implementation of Email/Password Login screen
/// Design: đăng_nhập_/_đăng_ký_easytranslate_ai_1
/// Matches 100% with HTML design from code.html
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            AuthSignInWithEmailRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  void _socialLogin(BuildContext context, String provider) {
    switch (provider) {
      case 'google':
        context.read<AuthBloc>().add(const AuthSignInWithGoogleRequested());
        break;
      case 'facebook':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng nhập Facebook sẽ sớm ra mắt!'),
            duration: Duration(seconds: 2),
          ),
        );
        break;
      case 'apple':
        context.read<AuthBloc>().add(const AuthSignInWithAppleRequested());
        break;
    }
  }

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
            // Header Image Section
            _buildHeader(),

            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0), // px-5
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480), // max-w-[480px]
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8), // pt-2

                      // Headline
                      _buildHeadline(),

                      const SizedBox(height: 32), // mb-8

                      // Email Field
                      _buildEmailField(),

                      const SizedBox(height: 20), // gap-5

                      // Password Field
                      _buildPasswordField(),

                      const SizedBox(height: 8), // mt-2

                      // Login Button
                      _buildLoginButton(context, isLoading),

                      const SizedBox(height: 32), // Social Login Divider

                      // Divider with "HOẶC ĐĂNG NHẬP BẰNG"
                      _buildSocialDivider(),

                      const SizedBox(height: 32),

                      // Social Buttons (3-column grid)
                      _buildSocialButtons(context, isLoading),

                      const SizedBox(height: 32), // mt-auto pt-8

                      // Sign Up Footer
                      _buildSignUpFooter(),

                      const SizedBox(height: 24), // Bottom Spacer (h-6)
                    ],
                  ),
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

  /// Header with background image and logo
  /// HTML: h-[240px] rounded-b-[2rem]
  Widget _buildHeader() {
    return Container(
      height: 240, // h-[240px]
      width: double.infinity,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32), // rounded-b-[2rem] = 32px
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          // Background Image
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              image: DecorationImage(
                image: const AssetImage('assets/images/login/background.jpg'),
                fit: BoxFit.cover,
                alignment: Alignment.center,
                onError: (exception, stackTrace) => null,
              ),
            ),
          ),

          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.background.withValues(alpha: 0.4),
                  AppColors.background,
                ],
              ),
            ),
          ),

          // Logo & Branding
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 32.0), // pt-8
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo with rotation
                  Transform.rotate(
                    angle: 0.05235, // rotate-3
                    child: Container(
                      height: 64, // h-16 (16 * 4)
                      width: 64, // w-16
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16), // rounded-2xl
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.translate,
                        size: 32, // text-[32px]
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12), // mb-3

                  // App Name
                  Text(
                    'EasyTranslate AI',
                    style: TextStyle(
                      fontSize: 24, // text-2xl
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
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

  /// Headline Section
  Widget _buildHeadline() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Chào mừng trở lại',
          style: TextStyle(
            fontSize: 28, // text-[28px]
            fontWeight: FontWeight.bold,
            height: 1.2,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8), // mt-2
        Text(
          'Đăng nhập để tiếp tục dịch thuật không giới hạn',
          style: TextStyle(
            fontSize: 14, // text-sm
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Email Field
  /// HTML: h-14 rounded-xl with shadow-sm
  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Email',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8), // gap-2
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'example@email.com',
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), // rounded-xl
              borderSide: const BorderSide(color: AppColors.surfaceLight, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceLight, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            constraints: const BoxConstraints(minHeight: 56), // h-14
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Vui lòng nhập email';
            }
            if (!value.contains('@')) {
              return 'Email không hợp lệ';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Password Field with visibility toggle
  /// HTML: flex items-stretch rounded-xl shadow-sm
  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mật khẩu',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                  border: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    borderSide: const BorderSide(color: AppColors.surfaceLight, width: 1),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    borderSide: const BorderSide(color: AppColors.surfaceLight, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                  constraints: const BoxConstraints(minHeight: 56),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập mật khẩu';
                  }
                  if (value.length < 6) {
                    return 'Mật khẩu phải có ít nhất 6 ký tự';
                  }
                  return null;
                },
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.surfaceLight, width: 1),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4), // mt-1
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.go(AppConstants.routeForgotPassword),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Quên mật khẩu?',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Login Button
  /// HTML: h-14 rounded-xl shadow-lg shadow-primary/25
  Widget _buildLoginButton(BuildContext context, bool isLoading) {
    return SizedBox(
      height: 56, // h-14
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : () => _login(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          elevation: 0,
          shadowColor: AppColors.primary.withValues(alpha: 0.25),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Đăng nhập',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 20, color: Colors.white),
                ],
              ),
      ),
    );
  }

  /// Social Login Divider
  Widget _buildSocialDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.surfaceLight)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'HOẶC ĐĂNG NHẬP BẰNG',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              letterSpacing: 0.05,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.surfaceLight)),
      ],
    );
  }

  /// Social Buttons (3-column grid)
  /// HTML: grid grid-cols-3 gap-4
  Widget _buildSocialButtons(BuildContext context, bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: _SocialIconButton(
            onPressed: isLoading ? null : () => _socialLogin(context, 'google'),
            icon: Icons.g_mobiledata,
          ),
        ),
        const SizedBox(width: 16), // gap-4
        Expanded(
          child: _SocialIconButton(
            onPressed: isLoading ? null : () => _socialLogin(context, 'facebook'),
            icon: Icons.facebook,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _SocialIconButton(
            onPressed: isLoading ? null : () => _socialLogin(context, 'apple'),
            icon: Icons.apple,
          ),
        ),
      ],
    );
  }

  /// Sign Up Footer
  Widget _buildSignUpFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Chưa có tài khoản? ',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: () => context.go(AppConstants.routeRegister),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Đăng ký ngay',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Social Icon Button
/// HTML: h-12 rounded-xl border shadow-sm
class _SocialIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;

  const _SocialIconButton({
    required this.onPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48, // h-12
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.surfaceLight, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // rounded-xl
          ),
          padding: EdgeInsets.zero,
        ),
        child: Icon(
          icon,
          size: 26,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
