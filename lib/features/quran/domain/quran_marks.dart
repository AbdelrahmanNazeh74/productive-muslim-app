import 'package:equatable/equatable.dart';

import 'mushaf.dart';
import 'quran_choices.dart';

/// Where the person is in the mushaf and how they like it. Part of the cloud
/// backup.
class QuranMarks extends Equatable {
  /// Null until the mushaf has been opened.
  final int? page;

  /// Ayahs, the newest first.
  final List<int> bookmarks;
  final bool tajweed;
  final TafsirBook book;
  final Reciter reciter;

  const QuranMarks({
    this.page,
    this.bookmarks = const [],
    this.tajweed = true,
    this.book = TafsirBook.muyassar,
    this.reciter = Reciter.husary,
  });

  QuranMarks copyWith({
    int? page,
    List<int>? bookmarks,
    bool? tajweed,
    TafsirBook? book,
    Reciter? reciter,
  }) =>
      QuranMarks(
        page: page ?? this.page,
        bookmarks: bookmarks ?? this.bookmarks,
        tajweed: tajweed ?? this.tajweed,
        book: book ?? this.book,
        reciter: reciter ?? this.reciter,
      );

  Map<String, dynamic> toJson() => {
        'page': page,
        'bookmarks': bookmarks,
        'tajweed': tajweed,
        'book': book.name,
        'reciter': reciter.name,
      };

  /// Leaves out whatever this version doesn't know.
  factory QuranMarks.fromJson(Map<String, dynamic> m) {
    const none = QuranMarks();
    final page = m['page'];
    return QuranMarks(
      page: page is int && page >= 1 && page <= pageCount ? page : null,
      bookmarks: [
        for (final ayah in (m['bookmarks'] as List?) ?? const [])
          if (ayah is int && ayah >= 0 && ayah < ayahCount) ayah,
      ],
      tajweed: m['tajweed'] as bool? ?? none.tajweed,
      book: TafsirBook.values.asNameMap()[m['book']] ?? none.book,
      reciter: Reciter.values.asNameMap()[m['reciter']] ?? none.reciter,
    );
  }

  @override
  List<Object?> get props => [page, bookmarks, tajweed, book, reciter];
}
