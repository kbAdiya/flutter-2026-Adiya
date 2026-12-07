import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/book_details.dart';
import '../catalogue/catalogue_model.dart';
import '../catalogue/widgets/book_cover.dart';
import 'library_book.dart';
import 'library_model.dart';
import 'saved_book.dart';
import 'saved_book_form_screen.dart';

class SavedBookDetailsScreen extends StatefulWidget {
  const SavedBookDetailsScreen({super.key, required this.bookId});

  static const routeName = '/library/details';

  final String bookId;

  @override
  State<SavedBookDetailsScreen> createState() => _SavedBookDetailsScreenState();
}

class _SavedBookDetailsScreenState extends State<SavedBookDetailsScreen> {
  late Future<LibraryBook> _details;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails();
  }

  Future<LibraryBook> _loadDetails() {
    final catalogue = context.read<CatalogueModel>();
    return context.read<LibraryModel>().loadDetails(
      widget.bookId,
      catalogue.loadDetails,
    );
  }

  void _retry() {
    final details = _loadDetails();
    setState(() {
      _details = details;
    });
  }

  Future<void> _edit(LibraryBook book) async {
    final saved = await SavedBookFormScreen.open(context, book.saved);
    if (saved != null && mounted) {
      final updated = LibraryBook(
        saved: saved,
        catalogueDetails: book.catalogueDetails,
      );
      setState(() {
        _error = null;
        _details = Future.value(updated);
      });
    }
  }

  Future<void> _delete(SavedBook book) async {
    if (_deleting) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove book?'),
        content: Text('Remove ${book.title} from My Library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _deleting) {
      return;
    }
    final model = context.read<LibraryModel>();
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await model.delete(book.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _deleting = false;
          _error = error.message;
        });
      }
    }
  }

  String _dateLabel(DateTime? date) {
    if (date == null) {
      return 'Not set';
    }
    return MaterialLocalizations.of(context).formatCompactDate(date);
  }

  Widget _bookHeader(SavedBook book, BookDetails? details) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 16,
          children: [
            BookCover(coverId: details?.coverId, large: true),
            Expanded(
              child: Text(
                book.title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readingRow(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: colors.onSecondaryContainer),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _readingDetails(SavedBook book) {
    final colors = Theme.of(context).colorScheme;
    const line = Divider(height: 1, indent: 14, endIndent: 14);
    final rating = book.rating;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _readingRow(Icons.bookmark_outline, 'Status', book.status.label),
          line,
          _readingRow(
            Icons.star_outline,
            'Rating',
            rating == null ? 'Not rated' : '$rating / 5',
          ),
          line,
          _readingRow(
            Icons.calendar_today_outlined,
            'Started',
            _dateLabel(book.startedAt),
          ),
          line,
          _readingRow(
            Icons.event_available_outlined,
            'Finished',
            _dateLabel(book.finishedAt),
          ),
        ],
      ),
    );
  }

  Widget _textSection(String title, String body) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(title, style: textTheme.titleLarge),
        Text(body, style: textTheme.bodyLarge),
      ],
    );
  }

  List<Widget> _bookContent(LibraryBook book) {
    final saved = book.saved;
    final colors = Theme.of(context).colorScheme;
    return [
      _bookHeader(saved, book.catalogueDetails),
      const SizedBox(height: 20),
      _readingDetails(saved),
      const SizedBox(height: 20),
      _textSection(
        'Notes',
        saved.notes.isEmpty ? 'No notes yet.' : saved.notes,
      ),
      const Divider(height: 32),
      _textSection('Description', book.description),
      const SizedBox(height: 16),
      if (_error != null)
        Text(_error ?? '', style: TextStyle(color: colors.error)),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: _deleting ? null : () => _edit(book),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit'),
          ),
          OutlinedButton.icon(
            onPressed: _deleting ? null : () => _delete(saved),
            style: OutlinedButton.styleFrom(foregroundColor: colors.error),
            icon: _deleting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline),
            label: const Text('Delete'),
          ),
        ],
      ),
    ];
  }

  Widget _content(AsyncSnapshot<LibraryBook> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    final book = snapshot.data;
    if (book != null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: _bookContent(book),
          ),
        ),
      );
    }
    final error = snapshot.error;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(error is ApiException ? error.message : 'Could not load book.'),
          if (error is! NotFoundException)
            TextButton(onPressed: _retry, child: const Text('Retry')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_deleting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Saved book')),
        body: SafeArea(
          child: FutureBuilder<LibraryBook>(
            future: _details,
            builder: (_, snapshot) => _content(snapshot),
          ),
        ),
      ),
    );
  }
}
