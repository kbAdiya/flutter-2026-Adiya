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
  int _writeNumber = 0;

  Future<File> _file() async {
    final folder = await directory();
    return File('${folder.path}/catalogue.json');
  }

  Future<void> save(List<Book> books) async {
    try {
      final file = await _file();
      final pending = File('${file.path}.${_writeNumber++}.tmp');
      final json = [for (final book in books) book.toJson()];
      await pending.writeAsString(jsonEncode(json));
      await pending.rename(file.path);
    } on FileSystemException {
      _logUnavailable();
    } on MissingPlatformDirectoryException {
      _logUnavailable();
    }
  }

  Future<List<Book>?> load() async {
    try {
      final raw = jsonDecode(await (await _file()).readAsString()) as List;
      return [
        for (final item in raw) Book.fromJson(item as Map<String, dynamic>),
      ];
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
