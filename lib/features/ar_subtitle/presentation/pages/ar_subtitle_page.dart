import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:translator/translator.dart';
import 'package:uuid/uuid.dart';
import 'package:get_it/get_it.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/language.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/services/mlkit_ocr_service.dart';
import '../../../../core/services/offline_translation_service.dart';
import '../../../../core/di/injection.dart';
import '../../../text_translation/presentation/widgets/language_picker_modal.dart';
import '../../../text_translation/data/datasources/translation_remote_datasource.dart';
import '../widgets/ar_language_switcher_pill.dart';

/// AR Subtitle & Document Scanner Page
/// Design: ar_camera_translator_&_subtitle_1, ar_camera_translator_&_subtitle_2
/// Provides two distinct modes:
/// - Live AR: Real-time text detection and translation with translation bubbles
/// - Doc Scan: Document scanning with frame guidance and batch translation
///
/// NOTE: Current implementation provides UI structure only.
/// Full implementation requires:
/// - Camera integration (camera package)
/// - Text recognition (google_mlkit_text_recognition)
/// - Real translation API (translator package or custom backend)
/// - Document processing pipeline
/// - Permission handling (camera, storage)
class ARSubtitlePage extends StatefulWidget {
  final String mode; // AppConstants.arModeLiveAR or AppConstants.arModeDocScan
  final String? initialTab; // Optional initial tab selection

  const ARSubtitlePage({
    super.key,
    this.mode = AppConstants.arModeLiveAR,
    this.initialTab,
  });

  @override
  State<ARSubtitlePage> createState() => _ARSubtitlePageState();
}

class _ARSubtitlePageState extends State<ARSubtitlePage>
    with WidgetsBindingObserver {
  // UI State
  String _selectedTab = 'Live Subtitle';
  late Language _sourceLanguage;
  late Language _targetLanguage;

  // Camera State
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  int _selectedCameraIdx = 0;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  bool _isFlashOn = false;
  int _scannedDocumentCount = 0;

  // Translation State
  String? _detectedText;
  String? _translatedText;
  bool _isTranslating = false;

  // Services
  late TtsService _ttsService;
  late TranslationRemoteDataSource _translationService;
  late MLKitOcrService _ocrService;
  late OfflineTranslationService _offlineTranslationService;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selectedTab = widget.initialTab ?? 'Live Subtitle';

    // Initialize languages
    _sourceLanguage = LanguageData.getLanguageByCode('auto');
    _targetLanguage = LanguageData.getLanguageByCode('vi');

    // Initialize translation service
    _translationService = TranslationRemoteDataSourceImpl(
      GoogleTranslator(),
      const Uuid(),
    );

    // Initialize OCR service
    _ocrService = getIt<MLKitOcrService>();
    _ocrService.initialize();

    // Initialize offline translation service
    _offlineTranslationService = getIt<OfflineTranslationService>();

    // Initialize TTS service
    _ttsService = getIt<TtsService>();
    _ttsService.onError = (errorMsg) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $errorMsg')),
        );
      }
    };

    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _ocrService.dispose();
    // TtsService is a lazySingleton, managed by DI container
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isCameraInitialized) return;

    if (state == AppLifecycleState.resumed) {
      _cameraController?.resumePreview();
    } else if (state == AppLifecycleState.paused) {
      _cameraController?.pausePreview();
    }
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();

    if (!mounted) return;

    if (status.isDenied) {
      _showPermissionDeniedDialog();
      return;
    }

    try {
      _cameras = await availableCameras();

      if (_cameras == null || _cameras!.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No camera found on this device'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      await _setupCamera();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Camera initialization failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _setupCamera() async {
    if (_cameras == null || _cameras!.isEmpty) return;

    _cameraController = CameraController(
      _cameras![_selectedCameraIdx],
      ResolutionPreset.high, // Changed from medium to high for better quality
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.bgra8888,
    );

    try {
      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize camera: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    _selectedCameraIdx = (_selectedCameraIdx + 1) % _cameras!.length;

    await _cameraController?.dispose();
    _cameraController = null;

    await _setupCamera();
  }

  Future<void> _captureImage() async {
    if (!_isCameraInitialized) return;

    try {
      setState(() => _isProcessing = true);

      final image = await _cameraController!.takePicture();

      // Perform OCR on captured image
      final detectedText = await _performOCR(image);

      if (detectedText != null && detectedText.isNotEmpty) {
        // Translate detected text using selected languages
        await _translateDetectedText(detectedText);

        if (mounted) {
          setState(() => _isProcessing = false);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Detected: "$detectedText"\nTranslated: "$_translatedText"',
              ),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() => _isProcessing = false);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No text detected in image'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() => _isProcessing = true);

      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image processed. Ready to translate.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSourceLanguageSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguagePickerModal(
        currentLanguage: _sourceLanguage,
        showAutoDetect: true,
        onLanguageSelected: (language) {
          setState(() {
            _sourceLanguage = language;
          });
        },
      ),
    );
  }

  void _showTargetLanguageSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguagePickerModal(
        currentLanguage: _targetLanguage,
        showAutoDetect: false,
        onLanguageSelected: (language) {
          setState(() {
            _targetLanguage = language;
          });
        },
      ),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Required'),
        content: const Text(
          'This app needs camera access to translate text. '
          'Please enable camera permission in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFlash() async {
    try {
      setState(() => _isFlashOn = !_isFlashOn);
      await _cameraController?.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to toggle flash: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Perform OCR on captured image using ML Kit
  Future<String?> _performOCR(XFile imageFile) async {
    try {
      final recognizedText = await _ocrService.recognizeFromFile(imageFile);

      // Log confidence level
      if (recognizedText.confidence < AppConstants.ocrConfidenceThreshold) {
        debugPrint(
            'Low confidence OCR: ${recognizedText.confidence.toStringAsFixed(2)}');
      }

      debugPrint('OCR Success: ${recognizedText.text.length} characters');
      return recognizedText.text;
    } catch (e) {
      debugPrint('OCR Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Text recognition failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return null;
    }
  }

  /// Translate detected text using selected source and target languages
  /// Tries offline translation first if available, then falls back to online
  Future<void> _translateDetectedText(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _isTranslating = true;
      _detectedText = text;
    });

    try {
      // Try offline translation first if model is available
      final hasOfflineModel = await _offlineTranslationService.isModelAvailable(
        _sourceLanguage.code,
        _targetLanguage.code,
      );

      String translatedText;

      if (hasOfflineModel) {
        // Use offline translation
        debugPrint('Using offline translation');
        translatedText = await _offlineTranslationService.translateOffline(
          text: text,
          sourceLang: _sourceLanguage.code,
          targetLang: _targetLanguage.code,
        );
      } else {
        // Fallback to online translation
        debugPrint('Using online translation (offline model not available)');
        final result = await _translationService.translateText(
          text: text,
          sourceLanguage: _sourceLanguage.code,
          targetLanguage: _targetLanguage.code,
        );
        translatedText = result.translatedText;
      }

      if (mounted) {
        setState(() {
          _translatedText = translatedText;
          _isTranslating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTranslating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Translation failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Camera preview or loading indicator
          Positioned.fill(
            child: !_isCameraInitialized
                ? Container(
                    color: Colors.black,
                    child: const Center(child: CircularProgressIndicator()),
                  )
                : ClipRect(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        // Width and height are swapped to account for device orientation
                        // Camera preview rotates 90°, so we swap dimensions to maintain aspect ratio
                        width: _cameraController!.value.previewSize?.height ?? 0,
                        height: _cameraController!.value.previewSize?.width ?? 0,
                        child: CameraPreview(_cameraController!),
                      ),
                    ),
                  ),
          ),

          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.black.withValues(alpha: 0.4),
                    Colors.black.withValues(alpha: 0.4),
                    Colors.black.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),
          ),

          // Processing indicator
          if (_isProcessing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.5),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
          // Header with gradient background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16), // pt-14 pb-4 px-5
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Close Button
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),

                      // Status Indicator (Live AR or Doc Scan)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // px-3 py-1.5
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.green.shade500,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.shade500.withValues(alpha: 0.5),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _selectedTab == 'Document' ? 'Doc Scan' : 'Live AR',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Utility Controls
                      Row(
                        children: [
                          // Flash Toggle
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _toggleFlash,
                                child: Icon(
                                  _isFlashOn ? Icons.flash_on : Icons.flash_off,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // AR detection area (variant-based on selected tab)
          if (_selectedTab == 'Document') ...[
            // Document Scan Mode - Full frame guide
            Positioned.fill(
              top: 100,
              bottom: 240,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40), // 75% width
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Detection frame with corner brackets
                      SizedBox(
                        width: double.infinity,
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: Stack(
                            children: [
                              // Frame border
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                              // Corner brackets
                              _buildCornerBracket(alignment: Alignment.topLeft),
                              _buildCornerBracket(alignment: Alignment.topRight),
                              _buildCornerBracket(alignment: Alignment.bottomLeft),
                              _buildCornerBracket(alignment: Alignment.bottomRight),
                              // Grid lines
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Container(
                                      height: 0.5,
                                      color: Colors.white.withValues(alpha: 0.3),
                                    ),
                                    Container(
                                      height: 0.5,
                                      color: Colors.white.withValues(alpha: 0.3),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Position instruction
                      ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.1),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.crop_free,
                                color: AppColors.primary,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Position document in frame',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ] else if (_selectedTab == 'Live Subtitle') ...[
            // Live Subtitle Mode - Simple detection box with translation bubble
            Positioned(
              top: 120,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  // Detected text box
                  Container(
                    constraints: const BoxConstraints(maxWidth: 220),
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.primary.withValues(alpha: 0.1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Translation bubble
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 280),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_detectedText != null) ...[
                                  Text(
                                    'Detected: $_detectedText',
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                ] else
                                  Text(
                                    'Point camera at text',
                                    style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                if (_isTranslating)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.grey.shade300,
                                        ),
                                      ),
                                    ),
                                  )
                                else if (_translatedText != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    _translatedText!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      height: 1.2,
                                    ),
                                  ),
                                ] else
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      'Tap camera to translate',
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.translate,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_selectedTab == 'Text') ...[
            // Text Detection Mode - Text box detection
            Positioned(
              top: 120,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  _buildSimpleDetectionBox(
                    label: 'Detected Text',
                    content: 'Phở Bò',
                  ),
                ],
              ),
            ),
          ] else if (_selectedTab == 'Object') ...[
            // Object Detection Mode - Object detection
            Positioned(
              top: 120,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  _buildSimpleDetectionBox(
                    label: 'Detected Object',
                    content: 'Bowl of Pho',
                  ),
                ],
              ),
            ),
          ],
          // Language Selector + Tabs Container
          Positioned(
            bottom: 160,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Language Selector Pill
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Center(
                    child: ARLanguageSwitcherPill(
                      sourceLanguage: _sourceLanguage.nativeName,
                      targetLanguage: _targetLanguage.nativeName,
                      onSourceTap: _showSourceLanguageSelector,
                      onTargetTap: _showTargetLanguageSelector,
                    ),
                  ),
                ),
                // Mode Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        'Text',
                        'Object',
                        'Live Subtitle',
                        'Document',
                      ]
                          .map((tab) => _buildTab(tab))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom controls section
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.9),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 40, 16, 32), // pt-10 pb-8
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_selectedTab != 'Document') ...[
                        // Text / Object / Live Subtitle Mode - Gallery + Shutter + Flip Camera
                        SizedBox(
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Gallery Preview Button
                              _buildControlButton(
                                onTap: _pickFromGallery,
                                icon: Icons.image,
                                size: 48,
                              ),

                              // Main Shutter Button
                              GestureDetector(
                                onTap: _captureImage,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Outer ring
                                    Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.white.withValues(alpha: 0.3),
                                            blurRadius: 15,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Inner circle
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      child: Icon(
                                        Icons.center_focus_weak,
                                        color: Colors.black.withValues(alpha: 0.5),
                                        size: 32,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Flip Camera Button
                              _buildControlButton(
                                onTap: _switchCamera,
                                icon: Icons.flip_camera_android,
                                size: 48,
                              ),
                            ],
                          ),
                        ),
                      ] else if (_selectedTab == 'Document') ...[
                        // Document Scan Mode - Import + Shutter + Scan Counter
                        SizedBox(
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Import Button
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildControlButton(
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Import coming soon')),
                                      );
                                    },
                                    icon: Icons.folder_open,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Import',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              // Main Document Scanner Button
                              GestureDetector(
                                onTap: () async {
                                  await _captureImage();
                                  if (mounted && _selectedTab == 'Document') {
                                    setState(() => _scannedDocumentCount++);
                                  }
                                },
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Outer ring
                                    Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 4,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.white.withValues(alpha: 0.3),
                                            blurRadius: 15,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Inner circle
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      child: Icon(
                                        Icons.document_scanner,
                                        color: Colors.black.withValues(alpha: 0.5),
                                        size: 32,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Scan Counter Button
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Stack(
                                    alignment: Alignment.topRight,
                                    children: [
                                      _buildControlButton(
                                        onTap: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('View scans')),
                                          );
                                        },
                                        icon: Icons.layers,
                                        size: 48,
                                      ),
                                      Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.primary,
                                          border: Border.all(
                                            color: AppColors.arBorderLight,
                                            width: 2,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$_scannedDocumentCount',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Scan (0)',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Document Translate Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Translate document coming soon')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade800,
                              foregroundColor: Colors.grey.shade400,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Translate Document',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    final isSelected = _selectedTab == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = label),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppColors.primary : Colors.white70,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(height: 4),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSimpleDetectionBox({
    required String label,
    required String content,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback onTap,
    required IconData icon,
    required double size,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade800.withValues(alpha: 0.8),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Icon(
              icon,
              color: Colors.grey.shade300,
              size: size * 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCornerBracket({required Alignment alignment}) {
    final isTopLeft = alignment == Alignment.topLeft;
    final isTopRight = alignment == Alignment.topRight;
    final isBottomLeft = alignment == Alignment.bottomLeft;
    final isBottomRight = alignment == Alignment.bottomRight;

    return Positioned(
      top: isTopLeft || isTopRight ? -8 : null,
      bottom: isBottomLeft || isBottomRight ? -8 : null,
      left: isTopLeft || isBottomLeft ? -8 : null,
      right: isTopRight || isBottomRight ? -8 : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border(
            top: (isTopLeft || isTopRight)
                ? const BorderSide(color: AppColors.primary, width: 4)
                : BorderSide.none,
            bottom: (isBottomLeft || isBottomRight)
                ? const BorderSide(color: AppColors.primary, width: 4)
                : BorderSide.none,
            left: (isTopLeft || isBottomLeft)
                ? const BorderSide(color: AppColors.primary, width: 4)
                : BorderSide.none,
            right: (isTopRight || isBottomRight)
                ? const BorderSide(color: AppColors.primary, width: 4)
                : BorderSide.none,
          ),
          borderRadius: BorderRadius.only(
            topLeft: isTopLeft ? const Radius.circular(8) : Radius.zero,
            topRight: isTopRight ? const Radius.circular(8) : Radius.zero,
            bottomLeft: isBottomLeft ? const Radius.circular(8) : Radius.zero,
            bottomRight: isBottomRight ? const Radius.circular(8) : Radius.zero,
          ),
        ),
      ),
    );
  }
}
