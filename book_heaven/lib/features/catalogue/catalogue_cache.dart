import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';

class CatalogueCache {
  CatalogueCache({this.directory = getApplicationDocumentsDirectory});

  final Future<Directory> Function() directory;

  Future<File> _file() async {
    final folder = await directory();

    return File('${folder.path}/catalogue.json');
  }

  Future<void> save(List<Book> books) async {
    try {
      final file = await _file();

      final List<Map<String, dynamic>> json = [];

      for (final book in books) {
        json.add(book.toJson());
      }

      await file.writeAsString(jsonEncode(json));
    } on FileSystemException {
      _logUnavailable();
    } on MissingPlatformDirectoryException {
      _logUnavailable();
    }
  }

  Future<List<Book>?> load() async {
    try {
      final file = await _file();

      if (!await file.exists()) {
        return null;
      }

      final text = await file.readAsString();
      final raw = jsonDecode(text) as List;

      final List<Book> books = [];

      for (final item in raw) {
        final map = item as Map<String, dynamic>;
        books.add(Book.fromJson(map));
      }

      return books;
    } on FileSystemException {
      return null;
    } on MissingPlatformDirectoryException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on BadResponseException {
      return null;
    }
  }

  void _logUnavailable() {
    if (kDebugMode) {
      log('Could not save the catalogue cache.', name: 'catalogue');
    }
  }
}
