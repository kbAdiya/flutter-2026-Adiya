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

  List<Widget> _bookContent(LibraryBook book) {
    final SavedBook saved = book.saved;
    final BookDetails? details = book.catalogueDetails;
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: BookCover(coverId: details?.coverId, large: true),
      ),
      const SizedBox(height: 12),
      Text(saved.title, style: Theme.of(context).textTheme.headlineMedium),
      Text(book.description),
      const SizedBox(height: 16),
      Text('Status: ${saved.status.label}'),
      Text('Rating: ${saved.rating ?? "Not rated"}'),
      Text('Started: ${_dateLabel(saved.startedAt)}'),
      Text('Finished: ${_dateLabel(saved.finishedAt)}'),
      const SizedBox(height: 12),
      Text(saved.notes.isEmpty ? 'No notes yet.' : saved.notes),
      if (_error != null) Text(_error ?? ''),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          FilledButton(
            onPressed: _deleting ? null : () => _edit(book),
            child: const Text('Edit'),
          ),
          OutlinedButton(
            onPressed: _deleting ? null : () => _delete(saved),
            child: _deleting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Delete'),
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
      return ListView(
        padding: const EdgeInsets.all(20),
        children: _bookContent(book),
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
