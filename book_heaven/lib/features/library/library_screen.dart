import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'library_model.dart';
import 'saved_book_details_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const routeName = '/library';

  @override
  Widget build(BuildContext context) {
    final model = context.watch<LibraryModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Library')),
      body: SafeArea(child: _buildContent(context, model)),
    );
  }

  Widget _buildContent(BuildContext context, LibraryModel model) {
    if (model.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = model.error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error.message, textAlign: TextAlign.center),
            TextButton(onPressed: model.load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (model.books.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Your library is empty.'),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Browse catalogue'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: model.books.length,
        itemBuilder: (context, index) {
          final book = model.books[index];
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
