import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';

/// Keyboard Configuration Page
/// Design: cấu_hình_bàn_phím_easytranslate_ai
///
/// This feature provides instructions for setting up the keyboard extension.
/// Note: Actual keyboard extension implementation requires native iOS development
/// with a Keyboard Extension target in Xcode.
class KeyboardConfigPage extends StatefulWidget {
  const KeyboardConfigPage({super.key});

  @override
  State<KeyboardConfigPage> createState() => _KeyboardConfigPageState();
}

class _KeyboardConfigPageState extends State<KeyboardConfigPage> {
  bool _isKeyboardEnabled = false;
  final bool _isFullAccessGranted = false;

  Future<void> _openKeyboardSettings() async {
    try {
      if (Platform.isIOS) {
        // On iOS, open the Settings app to Keyboards section
        // Note: Direct deep linking to keyboard settings is not always reliable
        // We'll try the keyboard settings URL, fallback to general settings
        final keyboardSettingsUri = Uri.parse('App-prefs:root=General&path=Keyboard');
        final generalSettingsUri = Uri.parse('app-settings:');

        if (await canLaunchUrl(keyboardSettingsUri)) {
          await launchUrl(keyboardSettingsUri);
        } else if (await canLaunchUrl(generalSettingsUri)) {
          await launchUrl(generalSettingsUri);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Navigate to General > Keyboard > Keyboards'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please manually open Settings > General > Keyboard'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        }
      } else {
        // Android keyboard setup is different
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Keyboard extension is iOS-only. Android uses the main app.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error opening settings: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open Settings. Please open it manually.'),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _toggleKeyboard(bool value) {
    setState(() => _isKeyboardEnabled = value);
    if (value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keyboard enabled. Follow instructions to activate.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Cấu hình bàn phím',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Translator Keyboard',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  border: Border.all(
                    color: AppColors.borderSlate700,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Enable Translator Keyboard',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Nhanh chóng dịch trong bất kỳ ứng dụng nào',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: _isKeyboardEnabled,
                      onChanged: _toggleKeyboard,
                      activeThumbColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  border: Border.all(
                    color: AppColors.borderSlate700,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isKeyboardEnabled ? Icons.check_circle : Icons.circle_outlined,
                          color: _isKeyboardEnabled ? AppColors.primary : AppColors.textSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Keyboard Extension',
                            style: TextStyle(
                              fontSize: 13,
                              color: _isKeyboardEnabled ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          _isFullAccessGranted ? Icons.check_circle : Icons.circle_outlined,
                          color: _isFullAccessGranted ? AppColors.primary : AppColors.textSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Full Access Permission',
                            style: TextStyle(
                              fontSize: 13,
                              color: _isFullAccessGranted ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Setup Instructions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  border: Border.all(
                    color: AppColors.borderSlate700,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInstructionStep(
                      '1',
                      'Go to Settings',
                      'Navigate to Settings > General > Keyboard',
                    ),
                    const SizedBox(height: 16),
                    _buildInstructionStep(
                      '2',
                      'Add Keyboard',
                      'Tap "Keyboards" > "Add New Keyboard" > Select "EasyTranslate AI"',
                    ),
                    const SizedBox(height: 16),
                    _buildInstructionStep(
                      '3',
                      'Allow Full Access',
                      'Go back to EasyTranslate AI > Toggle "Allow Full Access"',
                    ),
                    const SizedBox(height: 16),
                    _buildInstructionStep(
                      '4',
                      'Start Using',
                      'Open any app and long-press the Space key to switch keyboards',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openKeyboardSettings,
                  icon: const Icon(Icons.settings),
                  label: const Text('Open iOS Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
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
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
