import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.coverId, this.large = false});

  final int? coverId;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final id = coverId;
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.menu_book, color: colors.onSurfaceVariant),
      ),
    );
    final size = large ? 'M' : 'S';
    return SizedBox(
      width: large ? 104 : 36,
      height: large ? 150 : 48,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: id == null || id <= 0
            ? placeholder
            : Image.network(
                'https://covers.openlibrary.org/b/id/$id-$size.jpg?default=false',
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, sync) {
                  return frame == null && !sync ? placeholder : child;
                },
                errorBuilder: (context, error, stackTrace) => placeholder,
              ),
      ),
    );
  }
}
