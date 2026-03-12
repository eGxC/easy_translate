import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/tts_service.dart';
import '../../domain/entities/phrase.dart';
import '../bloc/phrasebook_bloc.dart';
import '../bloc/phrasebook_event.dart';
import '../bloc/phrasebook_state.dart';

class PhrasebookPage extends StatefulWidget {
  const PhrasebookPage({super.key});

  @override
  State<PhrasebookPage> createState() => _PhrasebookPageState();
}

class _PhrasebookPageState extends State<PhrasebookPage> {
  late PhrasebookBloc _bloc;
  late TtsService _ttsService;
  final TextEditingController _searchController = TextEditingController();
  final _uuid = const Uuid();

  final List<CategoryInfo> _categories = [
    CategoryInfo(
      id: 'all',
      name: 'Tất cả',
      icon: Icons.view_cozy,
      color: AppColors.primary,
    ),
    CategoryInfo(
      id: 'favorite',
      name: 'Yêu thích',
      icon: Icons.favorite,
      color: const Color(0xFFEF4444),
    ),
    CategoryInfo(
      id: 'travel',
      name: 'Du lịch',
      icon: Icons.flight,
      color: const Color(0xFFF59E0B),
    ),
    CategoryInfo(
      id: 'work',
      name: 'Công việc',
      icon: Icons.work,
      color: const Color(0xFF10B981),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bloc = getIt<PhrasebookBloc>();
    _ttsService = getIt<TtsService>();
    _searchController.addListener(_onSearchChanged);
    _bloc.add(const LoadPhrasesRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _onSearchChanged() {
    _bloc.add(SearchQueryChanged(_searchController.text));
  }

  void _onCategoryChanged(String categoryId) {
    _bloc.add(CategoryFilterChanged(categoryId));
  }

  Future<void> _speak(String text, String languageCode) async {
    await _ttsService.speak(text, languageCode);
  }

  void _showAddPhraseDialog() {
    final sourceController = TextEditingController();
    final translatedController = TextEditingController();
    String selectedCategory = 'travel';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Thêm cụm từ mới',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.surface,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: sourceController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Tiếng Anh',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: translatedController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Tiếng Việt',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                dropdownColor: AppColors.surface,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Danh mục',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .where((c) => c.id != 'all' && c.id != 'favorite')
                    .map((category) {
                  return DropdownMenuItem(
                    value: category.id,
                    child: Row(
                      children: [
                        Icon(category.icon, color: category.color, size: 20),
                        const SizedBox(width: 8),
                        Text(category.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    selectedCategory = value;
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (sourceController.text.isNotEmpty &&
                  translatedController.text.isNotEmpty) {
                final phrase = Phrase(
                  id: _uuid.v4(),
                  sourceText: sourceController.text,
                  translatedText: translatedController.text,
                  sourceLanguage: 'en',
                  targetLanguage: 'vi',
                  categoryId: selectedCategory,
                  timestamp: DateTime.now(),
                  isFavorite: false,
                );
                _bloc.add(AddPhraseRequested(phrase));
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm cụm từ')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<PhrasebookBloc, PhrasebookState>(
            builder: (context, state) {
              return Stack(
                children: [
                  Column(
                    children: [
                      _buildHeader(),
                      _buildSearchBar(),
                      _buildFilterChips(state),
                      Expanded(child: _buildContent(state)),
                    ],
                  ),
                  _buildFAB(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'Sổ từ',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.surfaceLight.withValues(alpha: 0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 16),
              child: Icon(
                Icons.search,
                color: AppColors.textSecondary,
                size: 24,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm cụm từ đã lưu...',
                  hintStyle: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                    fontSize: 16,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(PhrasebookState state) {
    final selectedCategory =
        state is PhrasebookLoaded ? state.selectedCategory : 'all';

    return SizedBox(
      height: 52,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = selectedCategory == category.id;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => _onCategoryChanged(category.id),
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceLight.withValues(alpha: 0.5),
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      category.icon,
                      size: 18,
                      color: isSelected ? Colors.white : category.color,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category.name,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(PhrasebookState state) {
    if (state is PhrasebookLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    } else if (state is PhrasebookError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              state.message,
              style: const TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _bloc.add(const LoadPhrasesRequested()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    } else if (state is PhrasebookLoaded) {
      if (state.phrases.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.book_outlined,
                size: 80,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Chưa có cụm từ nào',
                style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nhấn nút + để thêm cụm từ mới',
                style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      }
      return _buildPhraseList(state.phrases);
    }
    return const SizedBox.shrink();
  }

  Widget _buildPhraseList(List<Phrase> phrases) {
    final groupedPhrases = _groupPhrasesByDate(phrases);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: groupedPhrases.length,
      itemBuilder: (context, index) {
        final entry = groupedPhrases.entries.elementAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateSeparator(entry.key),
            ...entry.value.map((phrase) => _buildPhraseItem(phrase)),
          ],
        );
      },
    );
  }

  Map<String, List<Phrase>> _groupPhrasesByDate(List<Phrase> phrases) {
    final groups = <String, List<Phrase>>{};

    for (var phrase in phrases) {
      final section = _formatDateSection(phrase.timestamp);
      groups.putIfAbsent(section, () => []).add(phrase);
    }

    return groups;
  }

  String _formatDateSection(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'HÔM NAY';
    } else if (difference.inDays == 1) {
      return 'HÔM QUA';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} NGÀY TRƯỚC';
    } else if (difference.inDays < 30) {
      return 'THÁNG NÀY';
    } else {
      return 'CŨ HƠN';
    }
  }

  Widget _buildDateSeparator(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.textSecondary.withValues(alpha: 0.6),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildPhraseItem(Phrase phrase) {
    final categoryInfo = _getCategoryInfo(phrase.categoryId);

    return Dismissible(
      key: Key(phrase.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xóa cụm từ?'),
            content: const Text('Bạn có chắc chắn muốn xóa cụm từ này?'),
            backgroundColor: AppColors.surface,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Xóa',
                    style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        _bloc.add(DeletePhraseRequested(phrase.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa cụm từ')),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.surfaceLight.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: categoryInfo.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                categoryInfo.icon,
                size: 20,
                color: categoryInfo.color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    phrase.sourceText,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    phrase.translatedText,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Favorite toggle button
            GestureDetector(
              onTap: () => _bloc.add(ToggleFavoriteRequested(phrase.id)),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  phrase.isFavorite ? Icons.favorite : Icons.favorite_border,
                  size: 24,
                  color: phrase.isFavorite
                      ? const Color(0xFFEF4444)
                      : AppColors.textSecondary.withValues(alpha: 0.6),
                ),
              ),
            ),
            // Audio button
            GestureDetector(
              onTap: () => _speak(phrase.translatedText, phrase.targetLanguage),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.volume_up,
                  size: 24,
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  CategoryInfo _getCategoryInfo(String categoryId) {
    return _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => _categories.first,
    );
  }

  Widget _buildFAB() {
    return Positioned(
      bottom: 100,
      right: 20,
      child: GestureDetector(
        onTap: _showAddPhraseDialog,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.add,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}

class CategoryInfo {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  CategoryInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}
