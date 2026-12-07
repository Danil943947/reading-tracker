import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/api/api_error_message.dart';
import '../../collection/providers/reading_provider.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';
import '../widgets/book_cover.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key, required this.book});
  final Book book;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late Future<Book?> _detail;

  @override
  void initState() {
    super.initState();
    // read is legal here: no dependency on future Provider rebuilds is needed.
    _detail = _fetchDetail();
  }

  Future<Book?> _fetchDetail() =>
      context.read<BookProvider>().repository.getBookById(widget.book.id);

  void _retryDetail() => setState(() => _detail = _fetchDetail());

  Future<void> _openLink() async {
    final uri = Uri.https('openlibrary.org', widget.book.id);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) _message('Could not open the link.');
    } on Exception {
      if (mounted) _message('Could not open the link.');
    }
  }

  void _message(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));

  Future<void> _add() async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.entryForm,
      arguments: widget.book,
    );
    if (saved != null && mounted) _message('Book added to My Library.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book details')),
    body: FutureBuilder<Book?>(
      future: _detail,
      builder: (context, snapshot) {
        final detail = snapshot.data;
        final original = widget.book;
        final resolved = detail == null
            ? original
            : original.copyWith(
                description: detail.description ?? original.description,
                coverUrl: detail.coverUrl ?? original.coverUrl,
                subjects: detail.subjects.isEmpty
                    ? original.subjects
                    : detail.subjects,
              );
        return _BookDetailsContent(
          book: resolved,
          loading: snapshot.connectionState == ConnectionState.waiting,
          detailError: snapshot.hasError ? snapshot.error : null,
          onRetry: _retryDetail,
          onAdd: _add,
          onOpenLink: _openLink,
        );
      },
    ),
  );
}

class _BookDetailsContent extends StatelessWidget {
  const _BookDetailsContent({
    required this.book,
    required this.loading,
    required this.detailError,
    required this.onRetry,
    required this.onAdd,
    required this.onOpenLink,
  });
  final Book book;
  final bool loading;
  final Object? detailError;
  final VoidCallback onRetry;
  final VoidCallback onAdd;
  final VoidCallback onOpenLink;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Center(child: BookCover(book: book, width: 148, height: 180)),
      const SizedBox(height: 20),
      Text(
        book.title,
        style: Theme.of(context).textTheme.headlineMedium,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 6),
      Text(book.author, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        children: [
          Chip(
            label: Text(book.firstPublishYear?.toString() ?? 'Year unknown'),
          ),
          if (book.language case final String language)
            Chip(label: Text(language)),
        ],
      ),
      if (loading) const LinearProgressIndicator(),
      if (detailError != null)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Extra details unavailable: ${userFacingError(detailError)}'),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry details'),
            ),
          ],
        ),
      const SizedBox(height: 12),
      Text('About this book', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      Text(book.description ?? 'No description available.'),
      const SizedBox(height: 14),
      Wrap(
        spacing: 6,
        children: book.subjects
            .take(8)
            .map((s) => Chip(label: Text(s)))
            .toList(),
      ),
      const SizedBox(height: 20),
      _AddToLibraryButton(onAdd: onAdd, bookId: book.id),
      TextButton.icon(
        onPressed: onOpenLink,
        icon: const Icon(Icons.open_in_new),
        label: const Text('View on Open Library'),
      ),
    ],
  );
}

class _AddToLibraryButton extends StatelessWidget {
  const _AddToLibraryButton({required this.bookId, required this.onAdd});
  final String bookId;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    // select rebuilds only this button, not the entire details screen.
    final alreadySaved = context.select<ReadingProvider, bool>(
      (p) => p.containsBook(bookId),
    );
    return FilledButton.icon(
      onPressed: alreadySaved ? null : onAdd,
      icon: Icon(
        alreadySaved ? Icons.check_circle_outline : Icons.bookmark_add_outlined,
      ),
      label: Text(alreadySaved ? 'Already in My Library' : 'Add to My Library'),
    );
  }
}
