import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../library/library_screen.dart';
import '../profile/about_screen.dart';
import '../profile/profile_screen.dart';
import 'book.dart';
import 'book_details_screen.dart';
import 'catalogue_category.dart';
import 'catalogue_model.dart';
import 'widgets/book_cover.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<CatalogueModel>().loadInitial());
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
    setState(() {
      _debounce = Timer(const Duration(milliseconds: 500), () {
        if (mounted) {
          unawaited(context.read<CatalogueModel>().load(searchQuery: query));
        }
      });
    });
  }

  void _clearSearch({CatalogueCategory? category}) {
    _debounce?.cancel();
    _searchController.clear();
    unawaited(context.read<CatalogueModel>().clearSearch(category: category));
  }

  void _selectCategory(CatalogueCategory category) {
    _debounce?.cancel();
    unawaited(
      context.read<CatalogueModel>().load(
        searchQuery: _searchController.text,
        category: category,
      ),
    );
  }

  Future<void> _openScreen(String routeName, Widget screen) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: routeName),
        builder: (_) => screen,
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('BookHeaven'),
      actions: [
        IconButton(
          tooltip: 'My Library',
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: () =>
              _openScreen(LibraryScreen.routeName, const LibraryScreen()),
        ),
        IconButton(
          tooltip: 'Profile & Settings',
          icon: const Icon(Icons.person_outline),
          onPressed: () =>
              _openScreen(ProfileScreen.routeName, const ProfileScreen()),
        ),
        IconButton(
          tooltip: 'About',
          icon: const Icon(Icons.info_outline),
          onPressed: () =>
              _openScreen(AboutScreen.routeName, const AboutScreen()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();

    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                labelText: 'Search books',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ),
          _buildCategories(model.category),
          if (model.fromCache)
            MaterialBanner(
              content: const Text('Offline. Showing the last saved results.'),
              actions: [
                TextButton(onPressed: model.load, child: const Text('Retry')),
              ],
            ),
          Expanded(child: _buildContent(model)),
          if (!model.fromCache) _buildPagination(model),
        ],
      ),
    );
  }

  Widget _buildCategories(CatalogueCategory selectedCategory) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final category in CatalogueCategory.values)
            ChoiceChip(
              label: Text(category.label),
              selected: category == selectedCategory,
              onSelected: (selected) {
                if (selected) {
                  _selectCategory(category);
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPagination(CatalogueModel model) {
    final bool searchPending = _debounce?.isActive ?? false;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: !searchPending && model.canGoBack
                ? model.previousPage
                : null,
            child: const Text('Previous'),
          ),
          Text('Page ${model.page}'),
          OutlinedButton(
            onPressed: !searchPending && model.canGoNext
                ? model.nextPage
                : null,
            child: const Text('Next'),
          ),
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
            onPressed: () => _clearSearch(category: CatalogueCategory.all),
            child: const Text('No books found. Browse all fiction'),
          ),
        );
      case CatalogueStatus.error:
        return _buildError(model.error, model.load);
      case CatalogueStatus.data:
        return _buildBookList(
          model.books,
          model.load,
          showCovers: !model.fromCache,
        );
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
      ConfigurationException() => error.message,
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

  Widget _buildBookList(
    List<Book> books,
    Future<void> Function() onRefresh, {
    required bool showCovers,
  }) {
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
              itemBuilder: (context, index) =>
                  _buildBookTile(books[index], showCover: showCovers),
            );
          }
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: books.length,
            itemBuilder: (context, index) =>
                _buildBookTile(books[index], showCover: showCovers),
          );
        },
      ),
    );
  }

  Widget _buildBookTile(Book book, {required bool showCover}) {
    return ListTile(
      leading: BookCover(coverId: showCover ? book.coverId : null),
      title: Text(book.title),
      subtitle: Text(book.authorLabel),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openDetails(book),
    );
  }

  void _openDetails(Book book) {
    final model = context.read<CatalogueModel>();
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: BookDetailsScreen.routeName),
          builder: (context) =>
              BookDetailsScreen(book: book, loadDetails: model.loadDetails),
        ),
      ),
    );
  }
}
