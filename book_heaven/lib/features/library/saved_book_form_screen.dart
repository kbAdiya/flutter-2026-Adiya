import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'duplicate_saved_book_exception.dart';
import 'library_model.dart';
import 'reading_status.dart';
import 'saved_book.dart';

class SavedBookFormScreen extends StatefulWidget {
  const SavedBookFormScreen({super.key, required this.book});

  static const routeName = '/library/edit';

  final SavedBook book;

  static Future<SavedBook?> open(BuildContext context, SavedBook book) {
    return Navigator.of(context).push<SavedBook>(
      MaterialPageRoute<SavedBook>(
        settings: const RouteSettings(name: routeName),
        builder: (_) => SavedBookFormScreen(book: book),
      ),
    );
  }

  @override
  State<SavedBookFormScreen> createState() => _SavedBookFormScreenState();
}

class _SavedBookFormScreenState extends State<SavedBookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _rating;
  late final TextEditingController _notes;
  late ReadingStatus _status;
  DateTime? _startedAt;
  DateTime? _finishedAt;
  bool _saving = false;
  bool _confirmingDiscard = false;
  bool _canRetry = false;
  String? _error;

  bool get _dirty {
    final book = widget.book;
    return _status != book.status ||
        _rating.text != (book.rating?.toString() ?? '') ||
        _notes.text != book.notes ||
        _startedAt != book.startedAt ||
        _finishedAt != book.finishedAt;
  }

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    _status = book.status;
    _rating = TextEditingController(text: book.rating?.toString() ?? '');
    _notes = TextEditingController(text: book.notes);
    _startedAt = book.startedAt;
    _finishedAt = book.finishedAt;
  }

  @override
  void dispose() {
    _rating.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving ||
        _confirmingDiscard ||
        _formKey.currentState?.validate() != true) {
      return;
    }
    FocusScope.of(context).unfocus();
    final model = context.read<LibraryModel>();
    setState(() {
      _saving = true;
      _error = null;
      _canRetry = false;
    });
    try {
      final original = widget.book;
      final saved = await model.save(
        SavedBook(
          id: original.id,
          bookId: original.bookId,
          title: original.title,
          createdAt: original.createdAt,
          status: _status,
          rating: int.tryParse(_rating.text.trim()),
          notes: _notes.text.trim(),
          startedAt: _startedAt,
          finishedAt: _finishedAt,
        ),
      );
      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    } on DuplicateSavedBookException {
      _showSaveError(DuplicateSavedBookException.message);
    } on ApiException catch (error) {
      _showSaveError(apiErrorMessage(error), retry: canRetryApiError(error));
    }
  }

  void _showSaveError(String message, {bool retry = false}) {
    if (mounted) {
      setState(() {
        _error = message;
        _saving = false;
        _canRetry = retry;
      });
    }
  }

  Future<void> _discardChanges(bool didPop) async {
    if (didPop || _saving || _confirmingDiscard || !_dirty) {
      return;
    }
    _confirmingDiscard = true;
    FocusScope.of(context).unfocus();
    try {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard unsaved changes?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard == true && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      _confirmingDiscard = false;
    }
  }

  Future<void> _pickDate({required bool start}) async {
    FocusScope.of(context).unfocus();
    final current = start ? _startedAt : _finishedAt;
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = DateTime(1900);
    final selected = await showDatePicker(
      context: context,
      firstDate: firstDate,
      lastDate: today,
      initialDate:
          current != null &&
              !current.isBefore(firstDate) &&
              !current.isAfter(today)
          ? current
          : today,
    );
    if (selected == null || !mounted) {
      return;
    }
    setState(() {
      if (start) {
        _startedAt = selected;
      } else {
        _finishedAt = selected;
      }
    });
  }

  String? _validateRating(String? value) {
    final ratingText = value?.trim() ?? '';
    if (ratingText.isEmpty) {
      return null;
    }
    final rating = int.tryParse(ratingText);
    if (rating == null || rating < 1 || rating > 5) {
      return 'Enter a rating from 1 to 5.';
    }
    return null;
  }

  String? _validateFinishDate(String? _) {
    final started = _startedAt;
    final finished = _finishedAt;
    if (started != null && finished != null && finished.isBefore(started)) {
      return 'Finish date must be on or after the start date.';
    }
    return null;
  }

  Widget _dateField({required bool start}) {
    final date = start ? _startedAt : _finishedAt;
    final label = start ? 'Start date' : 'Finish date';
    return TextFormField(
      key: ValueKey((label, date)),
      initialValue: date == null
          ? ''
          : MaterialLocalizations.of(context).formatCompactDate(date),
      readOnly: true,
      enabled: !_saving,
      validator: start ? null : _validateFinishDate,
      onTap: () => _pickDate(start: start),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.calendar_today),
        suffixIcon: date == null
            ? null
            : IconButton(
                tooltip: 'Clear $label',
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        if (start) {
                          _startedAt = null;
                        } else {
                          _finishedAt = null;
                        }
                      }),
                icon: const Icon(Icons.clear),
              ),
      ),
    );
  }

  List<Widget> _fields() {
    return [
      Text(widget.book.title, style: Theme.of(context).textTheme.titleLarge),
      DropdownButtonFormField<ReadingStatus>(
        initialValue: _status,
        decoration: const InputDecoration(labelText: 'Reading status'),
        items: [
          for (final status in ReadingStatus.values)
            DropdownMenuItem(value: status, child: Text(status.label)),
        ],
        onChanged: _saving
            ? null
            : (value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
      ),
      TextFormField(
        controller: _rating,
        enabled: !_saving,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        validator: _validateRating,
        decoration: const InputDecoration(labelText: 'Rating (1–5)'),
      ),
      TextFormField(
        controller: _notes,
        enabled: !_saving,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Notes'),
      ),
      _dateField(start: true),
      _dateField(start: false),
      const SizedBox(height: 16),
      if (_error != null) Text(_error ?? ''),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: _saving
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(_canRetry ? 'Retry' : 'Save'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<SavedBook>(
      canPop: !_saving && !_dirty,
      onPopInvokedWithResult: (didPop, _) => _discardChanges(didPop),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.book.id.isEmpty ? 'Add to My Library' : 'Edit book',
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: () => setState(() {}),
            child: ListView(
              padding: const EdgeInsets.all(20),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: _fields(),
            ),
          ),
        ),
      ),
    );
  }
}
