import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'catalogue_model.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  static const String _detailsRoute = '/catalogue/details';

  final _searchController = TextEditingController(
    text: CatalogueModel.initialQuery,
  );
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<CatalogueModel>().load());
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) {
        unawaited(context.read<CatalogueModel>().load(searchQuery: query));
      }
    });
  }

  void _resetSearch() {
    _debounce?.cancel();
    _searchController.text = CatalogueModel.initialQuery;
    unawaited(
      context.read<CatalogueModel>().load(
        searchQuery: CatalogueModel.initialQuery,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('BookHeaven')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                labelText: 'Search books',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildContent(model)),
        ],
      ),
    );
  }

  Widget _buildContent(CatalogueModel model) {
    switch (model.status) {
      case CatalogueStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case CatalogueStatus.empty:
        return Center(
          child: TextButton(
            onPressed: _resetSearch,
            child: const Text('No books found. Show Harry Potter books'),
          ),
        );
      case CatalogueStatus.error:
        return _buildError(model.error, model.load);
      case CatalogueStatus.data:
        return _buildBookList(model.books, model.load);
    }
  }

  Widget _buildError(ApiException? error, Future<void> Function() onRetry) {
    final String message = switch (error) {
      null => 'Something went wrong',
      NoConnectionException() => 'Offline. Check your connection.',
      UnauthorizedException() => 'Please sign in again.',
      NotFoundException() => 'This resource is gone. Go back.',
      ClientApiException() => error.message,
      ServerApiException() => error.message,
      BadResponseException() => 'Invalid server response.',
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildBookList(List<Book> books, Future<void> Function() onRefresh) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: books.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
              ),
              itemBuilder: (context, index) => _buildBookTile(books[index]),
            );
          }
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: books.length,
            itemBuilder: (context, index) => _buildBookTile(books[index]),
          );
        },
      ),
    );
  }

  Widget _buildBookTile(Book book) {
    return ListTile(
      title: Text(book.title),
      subtitle: Text(book.authorLabel),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openDetails(book),
    );
  }

  void _openDetails(Book book) {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: _detailsRoute),
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Book details')),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  book.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text('Authors: ${book.authorLabel}'),
                Text('First published: ${book.firstPublishYear ?? 'Unknown'}'),
                Text('Editions: ${book.editionCount ?? 'Unknown'}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
