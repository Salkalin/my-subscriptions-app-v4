import 'package:flutter/material.dart';

import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/app_models.dart';
import '../../providers/app_state_scope.dart';

class CategoryManagerScreen extends StatelessWidget {
  const CategoryManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Категории подписок',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: app.categories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final category = app.categories[index];
          final categoryColor = Color(category.colorValue);
          final count = app.subscriptions
              .where((item) => item.category == category.name)
              .length;

          return AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: categoryColor.withValues(alpha: 0.14),
                child: Icon(
                  Icons.folder_rounded,
                  color: categoryColor,
                ),
              ),
              title: Text(
                category.name,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '$count подписок',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.62),
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: colorScheme.onSurface.withValues(alpha: 0.45),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CategoryEditorScreen(
                    categoryId: category.id,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const CategoryEditorScreen(),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Категория'),
      ),
    );
  }
}

class CategoryEditorScreen extends StatefulWidget {
  const CategoryEditorScreen({super.key, this.categoryId});

  final String? categoryId;

  @override
  State<CategoryEditorScreen> createState() => _CategoryEditorScreenState();
}

class _CategoryEditorScreenState extends State<CategoryEditorScreen> {
  final TextEditingController nameController = TextEditingController();
  final Set<String> selectedIds = <String>{};
  bool initialized = false;

  bool get isNew => widget.categoryId == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (initialized) return;

    final app = AppStateScope.of(context, listen: false);
    final category = widget.categoryId == null
        ? null
        : app.categoryById(widget.categoryId!);

    nameController.text = category?.name ?? '';

    if (category != null) {
      selectedIds.addAll(
        app.subscriptions
            .where((subscription) => subscription.category == category.name)
            .map((subscription) => subscription.id),
      );
    }

    initialized = true;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final category = widget.categoryId == null
        ? null
        : app.categoryById(widget.categoryId!);

    if (!isNew && category == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('Категория')),
        body: const Center(
          child: Text('Категория не найдена'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          isNew ? 'Новая категория' : 'Редактировать категорию',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (!isNew && category?.name != 'Другое')
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteCategory(category!),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: TextField(
              controller: nameController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Название категории',
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Подписки в этой категории',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (app.subscriptions.isEmpty)
            const EmptyState(
              title: 'Подписок пока нет',
              subtitle: 'Сначала добавь подписку, потом назначь категорию',
            )
          else
            ...app.subscriptions.map((subscription) {
              final selected = selectedIds.contains(subscription.id);

              return AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: EdgeInsets.zero,
                child: CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  value: selected,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    subscription.title,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    subscription.category,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.58),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedIds.add(subscription.id);
                      } else {
                        selectedIds.remove(subscription.id);
                      }
                    });
                  },
                ),
              );
            }),
          const SizedBox(height: 96),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: AppButton(
            text: 'Сохранить',
            onPressed: _saveCategory,
          ),
        ),
      ),
    );
  }

  void _saveCategory() {
    final app = AppStateScope.of(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final name = nameController.text.trim();

    if (name.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Введите название категории')),
      );
      return;
    }

    final duplicate = app.categories.any((category) {
      if (category.id == widget.categoryId) return false;
      return category.name.toLowerCase() == name.toLowerCase();
    });

    if (duplicate) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Такая категория уже есть')),
      );
      return;
    }

    final saved = app.saveCategory(
      categoryId: widget.categoryId,
      name: name,
      subscriptionIds: Set<String>.from(selectedIds),
    );

    if (!saved) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить категорию')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    Navigator.of(context).pop();
  }

  void _deleteCategory(SubscriptionCategory category) {
    final app = AppStateScope.of(context, listen: false);

    FocusScope.of(context).unfocus();
    app.deleteCategory(category.id);
    Navigator.of(context).pop();
  }
}