import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/quran_marks_store.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_choices.dart';
import '../../domain/quran_marks.dart';

/// The open page, the bookmarks and how the mushaf looks. Saves each change.
class MarksCubit extends Cubit<QuranMarks> {
  final QuranMarksStore _store;
  MarksCubit(this._store) : super(_store.load());

  void turnTo(int page) => _set(state.copyWith(page: page));
  void showTajweed(bool on) => _set(state.copyWith(tajweed: on));
  void chooseBook(TafsirBook book) => _set(state.copyWith(book: book));
  void chooseReciter(Reciter reciter) => _set(state.copyWith(reciter: reciter));

  bool isMarked(AyahRange range) => [
        for (var i = range.first; i <= range.last; i++) i,
      ].every(state.bookmarks.contains);

  /// Marks every ayah of [range], or takes the marks off when all have one.
  void toggleBookmarks(AyahRange range) {
    final rest = state.bookmarks.where((i) => !range.contains(i)).toList();
    _set(state.copyWith(bookmarks: [
      if (!isMarked(range))
        for (var i = range.first; i <= range.last; i++) i,
      ...rest,
    ]));
  }

  void _set(QuranMarks marks) {
    if (marks == state) return;
    emit(marks);
    _store.save(marks);
  }
}
