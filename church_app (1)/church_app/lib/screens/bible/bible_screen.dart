// lib/screens/bible/bible_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/constants.dart';
import '../../core/enums.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});
  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  BibleTranslation _translation = BibleTranslation.almeida;
  BibleBook _selectedBook = AppConstants.bibleBooks.first;
  int _selectedChapter = 1;
  List<_BibleVerse> _verses = [];
  bool _isLoading = false;
  String? _error;
  String? _chapterTitle;

  @override
  void initState() {
    super.initState();
    _loadChapter();
  }

  Future<void> _loadChapter() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // API gratuita: bible-api.com (KJV / outros)
      // Para Almeida e NVI em PT-BR, usamos a API da ABB ou similar.
      // Aqui usamos bible-api.com com fallback em inglês quando PT não disponível.
      final slug = _selectedBook.apiSlug;
      final url =
          '${AppConstants.bibleApiBaseUrl}/$slug+$_selectedChapter?translation=${_translation.apiValue}';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final versesRaw = data['verses'] as List<dynamic>? ?? [];
        setState(() {
          _verses = versesRaw
              .map((v) => _BibleVerse(
                    number: v['verse'] as int? ?? 0,
                    text: (v['text'] as String? ?? '').trim(),
                  ))
              .toList();
          _chapterTitle = data['reference'] as String?;
          _isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _error =
              'Capítulo não encontrado.\nEsta tradução pode não estar disponível para este livro.';
          _isLoading = false;
          _verses = [];
        });
      } else {
        setState(() {
          _error =
              'Erro ao carregar o capítulo (${response.statusCode}).';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Sem conexão com a internet ou erro na API.';
        _isLoading = false;
      });
    }
  }

  void _previousChapter() {
    if (_selectedChapter > 1) {
      setState(() => _selectedChapter--);
      _loadChapter();
    } else {
      final idx = AppConstants.bibleBooks.indexOf(_selectedBook);
      if (idx > 0) {
        final prev = AppConstants.bibleBooks[idx - 1];
        setState(() {
          _selectedBook = prev;
          _selectedChapter = prev.chapters;
        });
        _loadChapter();
      }
    }
  }

  void _nextChapter() {
    if (_selectedChapter < _selectedBook.chapters) {
      setState(() => _selectedChapter++);
      _loadChapter();
    } else {
      final idx = AppConstants.bibleBooks.indexOf(_selectedBook);
      if (idx < AppConstants.bibleBooks.length - 1) {
        setState(() {
          _selectedBook = AppConstants.bibleBooks[idx + 1];
          _selectedChapter = 1;
        });
        _loadChapter();
      }
    }
  }

  void _showBookSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _BookSelector(
        selectedBook: _selectedBook,
        onSelected: (book) {
          setState(() {
            _selectedBook = book;
            _selectedChapter = 1;
          });
          _loadChapter();
        },
      ),
    );
  }

  void _showChapterSelector() {
    showDialog(
      context: context,
      builder: (_) => _ChapterSelector(
        totalChapters: _selectedBook.chapters,
        currentChapter: _selectedChapter,
        onSelected: (ch) {
          setState(() => _selectedChapter = ch);
          _loadChapter();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _showBookSelector,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_selectedBook.name),
              const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
        actions: [
          // ── Seletor de capítulo ──────────────────────────────────────
          TextButton(
            onPressed: _showChapterSelector,
            child: Text(
              'Cap. $_selectedChapter',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          // ── Seletor de tradução ──────────────────────────────────────
          PopupMenuButton<BibleTranslation>(
            tooltip: 'Tradução',
            icon: const Icon(Icons.translate),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            initialValue: _translation,
            onSelected: (t) {
              setState(() => _translation = t);
              _loadChapter();
            },
            itemBuilder: (_) => BibleTranslation.values
                .map((t) => PopupMenuItem(
                      value: t,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t.apiValue.toUpperCase(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                          Text(t.label,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600)),
                        ],
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ── Conteúdo ──────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline,
                                  size: 56, color: Colors.red.shade300),
                              const SizedBox(height: 12),
                              Text(_error!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.grey.shade600)),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _loadChapter,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        itemCount: _verses.length + 1,
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 16, top: 8),
                              child: Text(
                                _chapterTitle ?? _selectedBook.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.bold),
                              ),
                            );
                          }
                          final verse = _verses[i - 1];
                          return _VerseRow(verse: verse);
                        },
                      ),
          ),
          // ── Navegação de capítulos ────────────────────────────────────
          _ChapterNavBar(
            book: _selectedBook,
            chapter: _selectedChapter,
            onPrevious: _previousChapter,
            onNext: _nextChapter,
          ),
        ],
      ),
    );
  }
}

// ── Linha de versículo ────────────────────────────────────────────────────────

class _VerseRow extends StatelessWidget {
  final _BibleVerse verse;

  const _VerseRow({required this.verse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyLarge,
          children: [
            TextSpan(
              text: '${verse.number} ',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                height: 1.8,
              ),
            ),
            TextSpan(text: verse.text),
          ],
        ),
      ),
    );
  }
}

// ── Barra de navegação de capítulos ──────────────────────────────────────────

class _ChapterNavBar extends StatelessWidget {
  final BibleBook book;
  final int chapter;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _ChapterNavBar({
    required this.book,
    required this.chapter,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, -2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: chapter > 1 ? onPrevious : null,
          ),
          Text(
            '${book.name} $chapter/${book.chapters}',
            style: TextStyle(
                fontWeight: FontWeight.w600, color: scheme.primary),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: chapter < book.chapters ? onNext : null,
          ),
        ],
      ),
    );
  }
}

// ── Seletor de livro ──────────────────────────────────────────────────────────

class _BookSelector extends StatefulWidget {
  final BibleBook selectedBook;
  final void Function(BibleBook) onSelected;

  const _BookSelector({
    required this.selectedBook,
    required this.onSelected,
  });

  @override
  State<_BookSelector> createState() => _BookSelectorState();
}

class _BookSelectorState extends State<_BookSelector>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    final isNT = widget.selectedBook.testament == 'NT';
    if (isNT) _tabs.index = 1;
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final atBooks = AppConstants.bibleBooks
        .where((b) =>
            b.testament == 'AT' &&
            (_query.isEmpty ||
                b.name.toLowerCase().contains(_query.toLowerCase())))
        .toList();
    final ntBooks = AppConstants.bibleBooks
        .where((b) =>
            b.testament == 'NT' &&
            (_query.isEmpty ||
                b.name.toLowerCase().contains(_query.toLowerCase())))
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                  hintText: 'Buscar livro...',
                  prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          TabBar(
            controller: _tabs,
            tabs: const [
              Tab(text: 'Antigo Testamento'),
              Tab(text: 'Novo Testamento'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _BookList(
                  books: atBooks,
                  selectedBook: widget.selectedBook,
                  onSelected: (book) {
                    Navigator.pop(context);
                    widget.onSelected(book);
                  },
                ),
                _BookList(
                  books: ntBooks,
                  selectedBook: widget.selectedBook,
                  onSelected: (book) {
                    Navigator.pop(context);
                    widget.onSelected(book);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookList extends StatelessWidget {
  final List<BibleBook> books;
  final BibleBook selectedBook;
  final void Function(BibleBook) onSelected;

  const _BookList({
    required this.books,
    required this.selectedBook,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (_, i) {
        final book = books[i];
        final isSelected = book.apiSlug == selectedBook.apiSlug;
        return ListTile(
          title: Text(book.name,
              style: TextStyle(
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? scheme.primary : null)),
          subtitle: Text('${book.chapters} capítulos',
              style: const TextStyle(fontSize: 12)),
          trailing: isSelected
              ? Icon(Icons.check, color: scheme.primary)
              : null,
          selected: isSelected,
          onTap: () => onSelected(book),
        );
      },
    );
  }
}

// ── Seletor de capítulo ───────────────────────────────────────────────────────

class _ChapterSelector extends StatelessWidget {
  final int totalChapters;
  final int currentChapter;
  final void Function(int) onSelected;

  const _ChapterSelector({
    required this.totalChapters,
    required this.currentChapter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Selecionar capítulo'),
      content: SizedBox(
        width: 300,
        height: 300,
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: totalChapters,
          itemBuilder: (_, i) {
            final ch = i + 1;
            final isSelected = ch == currentChapter;
            return InkWell(
              onTap: () {
                Navigator.pop(context);
                onSelected(ch);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? scheme.primary
                      : scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$ch',
                  style: TextStyle(
                    color: isSelected ? Colors.white : scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Modelo de versículo ───────────────────────────────────────────────────────

class _BibleVerse {
  final int number;
  final String text;
  const _BibleVerse({required this.number, required this.text});
}
