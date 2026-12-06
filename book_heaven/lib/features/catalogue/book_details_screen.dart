import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import '../library/library_model.dart';
import '../library/saved_book.dart';
import '../library/saved_book_form_screen.dart';
import 'book.dart';
import 'book_details.dart';
import 'widgets/book_cover.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.loadDetails,
  });

  static const routeName = '/catalogue/details';

  final Book book;
  final Future<BookDetails> Function(Book) loadDetails;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late Future<BookDetails> _details;

  @override
  void initState() {
    super.initState();
    _details = widget.loadDetails(widget.book);
  }

  void _retry() {
    final details = widget.loadDetails(widget.book);
    setState(() {
      _details = details;
    });
  }

  Future<void> _saveBook() async {
    final book = widget.book;
    final saved = await SavedBookFormScreen.open(
      context,
      SavedBook(bookId: book.workPath ?? book.key, title: book.title),
    );
    if (saved != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Saved to My Library')));
    }
  }

  Future<void> _openOpenLibrary(String path) async {
    bool opened;
    try {
      opened = await launchUrl(
        Uri.https(Env.catalogueHost, path),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Open Library.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final path = book.workPath;
    // Rebuild when this book is saved or removed from the library.
    final alreadySaved = context.select<LibraryModel, bool>(
      (library) => library.containsBook(book.key),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: SafeArea(
        top: false,
        child: FutureBuilder<BookDetails>(
          future: _details,
          builder: (context, snapshot) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: BookCover(
                  coverId: snapshot.data?.coverId ?? book.coverId,
                  large: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                book.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text('Authors: ${book.authorLabel}'),
              Text('First published: ${book.firstPublishYear ?? 'Unknown'}'),
              Text('Editions: ${book.editionCount ?? 'Unknown'}'),
              const SizedBox(height: 20),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _buildDescription(snapshot),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: alreadySaved ? null : _saveBook,
                  child: Text(
                    alreadySaved
                        ? 'Already in My Library'
                        : 'Add to My Library',
                  ),
                ),
              ),
              if (path != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openOpenLibrary(path),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Open in Open Library'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDescription(AsyncSnapshot<BookDetails> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(),
      );
    }
    if (!snapshot.hasError) {
      return Text(snapshot.data?.description ?? 'No description available.');
    }

    final error = snapshot.error;
    final message = error is ApiException
        ? switch (error) {
            NotFoundException() => 'This book is no longer available. Go back.',
            NoConnectionException() => 'Offline. Check your connection.',
            ServerApiException(:final message) => message,
            ClientApiException(:final message) => message,
            UnauthorizedException() => 'Please sign in again.',
            BadResponseException() => 'Could not load the book description.',
            ConfigurationException(:final message) => message,
          }
        : 'Could not load the book description.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        if (error is! NotFoundException)
          TextButton(onPressed: _retry, child: const Text('Retry')),
      ],
    );
  }
}
