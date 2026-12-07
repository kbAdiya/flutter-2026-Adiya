import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../profile/settings_model.dart';
import 'library_model.dart';
import 'reading_status.dart';
import 'saved_book_details_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  static const routeName = '/library';

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  bool _savingFilter = false;

  Future<void> _selectFilter(ReadingStatus? filter) async {
    if (_savingFilter) {
      return;
    }
    final settings = context.read<SettingsModel>();
    setState(() => _savingFilter = true);
    try {
      await settings.setDefaultFilter(filter);
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the filter.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _savingFilter = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<LibraryModel>();
    final activeFilter = context.watch<SettingsModel>().defaultFilter;
    return Scaffold(
      appBar: AppBar(title: const Text('My Library')),
      body: SafeArea(
        child: Column(
          children: [
            if (!model.loading && model.error == null && model.books.isNotEmpty)
              _buildFilter(activeFilter),
            Expanded(child: _buildContent(context, model, activeFilter)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter(ReadingStatus? activeFilter) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButton<ReadingStatus>(
        isExpanded: true,
        value: activeFilter,
        hint: const Text('All books'),
        items: [
          const DropdownMenuItem(child: Text('All books')),
          for (final status in ReadingStatus.values)
            DropdownMenuItem(value: status, child: Text(status.label)),
        ],
        onChanged: _savingFilter ? null : _selectFilter,
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    LibraryModel model,
    ReadingStatus? activeFilter,
  ) {
    if (model.loading) {
      return const LoadingView();
    }
    final error = model.error;
    if (error != null) {
      return ErrorView(message: apiErrorMessage(error), onRetry: model.load);
    }
    if (model.books.isEmpty) {
      return EmptyState(
        message: 'Your library is empty.',
        actionLabel: 'Browse catalogue',
        onAction: () => Navigator.of(context).pop(),
      );
    }

    final visibleBooks = [
      for (final book in model.books)
        if (activeFilter == null || activeFilter == book.status) book,
    ];
    if (visibleBooks.isEmpty) {
      return EmptyState(
        message: 'No books match this status.',
        actionLabel: 'Show all books',
        onAction: _savingFilter ? null : () => _selectFilter(null),
      );
    }

    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: visibleBooks.length,
        itemBuilder: (context, index) {
          final book = visibleBooks[index];
          return ListTile(
            title: Text(book.title),
            subtitle: Text(book.status.label),
            trailing: book.rating == null ? null : Text('${book.rating}/5'),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  settings: const RouteSettings(
                    name: SavedBookDetailsScreen.routeName,
                  ),
                  builder: (_) => SavedBookDetailsScreen(bookId: book.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
