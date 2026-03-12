import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/models/language.dart';
import '../../../text_translation/presentation/widgets/language_picker_modal.dart';
import '../../domain/entities/document_entity.dart';
import '../../domain/usecases/export_document.dart';
import '../bloc/document_translation_bloc.dart';
import '../bloc/document_translation_event.dart';
import '../bloc/document_translation_state.dart';

/// Document Translation Page
/// Design: dịch_tài_liệu_kết_quả_easytranslate_ai
class DocumentTranslationPage extends StatelessWidget {
  const DocumentTranslationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DocumentTranslationBloc>(),
      child: const _DocumentTranslationView(),
    );
  }
}

class _DocumentTranslationView extends StatefulWidget {
  const _DocumentTranslationView();

  @override
  State<_DocumentTranslationView> createState() => _DocumentTranslationViewState();
}

class _DocumentTranslationViewState extends State<_DocumentTranslationView> {
  Language _sourceLanguage = LanguageData.getLanguageByCode('auto');
  Language _targetLanguage = LanguageData.getLanguageByCode('vi');

  Future<void> _pickDocument() async {
    context.read<DocumentTranslationBloc>().add(
          PickDocumentEvent(
            sourceLanguage: _sourceLanguage.code,
            targetLanguage: _targetLanguage.code,
          ),
        );
  }

  Future<void> _shareDocument(DocumentEntity document, String viewMode) async {
    try {
      final content = _buildShareContent(document, viewMode);
      await Share.share(
        content,
        subject: 'Translated Document - ${document.fileName}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share: $e')),
        );
      }
    }
  }

  String _buildShareContent(DocumentEntity document, String viewMode) {
    final buffer = StringBuffer();

    for (final page in document.pages) {
      if (viewMode == 'original') {
        buffer.writeln(page.originalText);
      } else if (viewMode == 'translated') {
        buffer.writeln(page.translatedText ?? '[Not translated]');
      } else {
        // Split view
        buffer.writeln('Original: ${page.originalText}');
        buffer.writeln('Translation: ${page.translatedText ?? "[Not translated]"}');
      }
      buffer.writeln();
    }

    return buffer.toString();
  }

  Future<void> _downloadDocument(DocumentEntity document) async {
    context.read<DocumentTranslationBloc>().add(
          ExportDocumentEvent(
            document: document,
            format: ExportFormat.text,
          ),
        );
  }

  void _showLanguagePicker({required bool isSource}) async {
    final languages = LanguageData.languages
        .where((lang) => lang.code != 'auto' || isSource)
        .toList();

    final selectedLanguage = await showModalBottomSheet<Language>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguagePickerModal(
        languages: languages,
        selectedLanguage: isSource ? _sourceLanguage : _targetLanguage,
      ),
    );

    if (selectedLanguage != null) {
      setState(() {
        if (isSource) {
          _sourceLanguage = selectedLanguage;
        } else {
          _targetLanguage = selectedLanguage;
        }
      });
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
          'Document Translation',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: BlocConsumer<DocumentTranslationBloc, DocumentTranslationState>(
        listener: (context, state) {
          if (state is DocumentTranslationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
              ),
            );
          } else if (state is DocumentExportSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Document saved: ${state.exportPath}'),
                backgroundColor: const Color(0xFF22C55E),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is DocumentTranslationInitial) {
            return _buildInitialView();
          } else if (state is DocumentPickingInProgress) {
            return _buildLoadingView('Picking document...');
          } else if (state is DocumentTranslationInProgress) {
            return _buildProgressView(state);
          } else if (state is DocumentTranslationSuccess) {
            return _buildResultView(state.document, state.viewMode);
          } else if (state is DocumentExportSuccess) {
            return _buildResultView(state.document, state.viewMode);
          } else if (state is DocumentExportInProgress) {
            return _buildLoadingView('Exporting document...');
          }

          return _buildInitialView();
        },
      ),
    );
  }

  Widget _buildInitialView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 80,
              color: AppColors.primary,
            ),
            const SizedBox(height: 24),
            const Text(
              'Translate Documents',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Select a document (PDF or image) to translate',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            // Language Selection
            _buildLanguageSelector(),
            const SizedBox(height: 32),
            // Pick Document Button
            ElevatedButton.icon(
              onPressed: _pickDocument,
              icon: const Icon(Icons.file_upload),
              label: const Text('Select Document'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Supported formats: PDF, JPG, PNG',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderSlate700,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildLanguageButton(
            label: 'From',
            language: _sourceLanguage,
            onTap: () => _showLanguagePicker(isSource: true),
          ),
          const SizedBox(height: 12),
          const Icon(Icons.arrow_downward, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          _buildLanguageButton(
            label: 'To',
            language: _targetLanguage,
            onTap: () => _showLanguagePicker(isSource: false),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageButton({
    required String label,
    required Language language,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.borderSlate700,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                language.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressView(DocumentTranslationInProgress state) {
    final progress = state.document.progress;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(
              'Translating document...',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Page ${state.currentPage + 1} of ${state.totalPages}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: progress / 100,
              backgroundColor: AppColors.borderSlate700,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
              '$progress%',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView(DocumentEntity document, String viewMode) {
    return Column(
      children: [
        // Document Info Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            border: Border(
              bottom: BorderSide(
                color: AppColors.borderSlate700,
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.description, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      document.fileName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: AppColors.textSecondary),
                    onPressed: () => _shareDocument(document, viewMode),
                  ),
                  IconButton(
                    icon: const Icon(Icons.download, color: AppColors.textSecondary),
                    onPressed: () => _downloadDocument(document),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${document.pages.length} page(s) • ${document.totalCharacters} characters',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // View Mode Selector
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            border: Border(
              bottom: BorderSide(
                color: AppColors.borderSlate700,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              _buildViewModeButton('Original', 'original', viewMode),
              const SizedBox(width: 12),
              _buildViewModeButton('Translated', 'translated', viewMode),
              const SizedBox(width: 12),
              _buildViewModeButton('Split', 'split', viewMode),
            ],
          ),
        ),
        // Document Content
        Expanded(
          child: _buildDocumentContent(document, viewMode),
        ),
      ],
    );
  }

  Widget _buildViewModeButton(String label, String mode, String currentMode) {
    final isSelected = currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          context.read<DocumentTranslationBloc>().add(
                ChangeViewModeEvent(mode),
              );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.borderSlate700,
              width: 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentContent(DocumentEntity document, String viewMode) {
    if (document.pages.isEmpty) {
      return const Center(
        child: Text(
          'No content available',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: document.pages.length,
      itemBuilder: (context, index) {
        final page = document.pages[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            border: Border.all(
              color: AppColors.borderSlate700,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Page ${page.pageNumber}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              if (viewMode == 'original')
                _buildTextContent(page.originalText, 'Original')
              else if (viewMode == 'translated')
                _buildTextContent(
                  page.translatedText ?? '[Not translated]',
                  'Translation',
                )
              else ...[
                _buildTextContent(page.originalText, 'Original'),
                const SizedBox(height: 16),
                const Divider(color: AppColors.borderSlate700),
                const SizedBox(height: 16),
                _buildTextContent(
                  page.translatedText ?? '[Not translated]',
                  'Translation',
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTextContent(String text, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
