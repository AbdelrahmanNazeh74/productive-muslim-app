import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_marks.dart';
import '../../domain/quran_text.dart';
import '../cubit/marks_cubit.dart';
import '../widgets/quran_labels.dart';
import 'mushaf_page.dart';
import 'quran_search_page.dart';

enum _Index { surahs, juz, bookmarks }

/// The Quran tab: carry on reading, or go to a surah, a juz or a bookmark.
class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  _Index _index = _Index.surahs;
  Mushaf? _mushaf;
  QuranText? _text;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final mushaf = await AppDependencies.quran.mushaf;
      if (mounted) setState(() => _mushaf = mushaf);
      final text = await AppDependencies.quran.text;
      if (mounted) setState(() => _text = text);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => MarksCubit(AppDependencies.quranMarks),
        child: BlocBuilder<MarksCubit, QuranMarks>(builder: _page),
      );

  Widget _page(BuildContext context, QuranMarks marks) {
    final l = context.l10n;
    final c = context.colors;
    final mushaf = _mushaf;
    final page = marks.page;
    return TintedPage(
      tint: c.sunTint,
      eyebrow: l.quranTitle,
      headline: mushaf == null || page == null
          ? l.quranOpen
          : context.surahName(mushaf.surahOfPage(page)),
      trailing: IconButton(
        tooltip: l.quranSearch,
        onPressed: mushaf == null
            ? null
            : () {
                final marks = context.read<MarksCubit>();
                Navigator.of(context).push<void>(MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: marks,
                    child: QuranSearchPage(mushaf: mushaf),
                  ),
                ));
              },
        icon: Icon(Icons.search, color: c.ink),
      ),
      headerChild: mushaf == null
          ? null
          : FilledButton.icon(
              onPressed: () =>
                  MushafPage.open(context, mushaf, page: page ?? 1),
              icon: const Icon(Icons.menu_book_outlined, size: 20),
              label: Text(page == null
                  ? l.quranOpen
                  : '${l.quranContinue} · ${context.pageNumber(page)}'),
            ),
      children: [
        ChoicePills(
          values: _Index.values,
          selected: _index,
          label: (i) => switch (i) {
            _Index.surahs => l.quranSurahs,
            _Index.juz => l.quranJuz,
            _Index.bookmarks => l.quranBookmarks,
          },
          onChanged: (i) => setState(() => _index = i),
        ),
        const SizedBox(height: 8),
        if (_failed)
          Text(l.quranFailed, style: context.text.bodyLarge)
        else if (mushaf != null)
          ...switch (_index) {
            _Index.surahs => [
                for (final surah in mushaf.surahs)
                  _PlaceRow(
                    number: surah.number,
                    title: context.surahName(surah),
                    note: '${surah.isMadani ? l.quranMadani : l.quranMakki}'
                        ' · ${context.digits(l.quranAyahs(surah.ayahs))}',
                    page: mushaf.pageOf(surah.first),
                    onOpen: (page) =>
                        MushafPage.open(context, mushaf, page: page),
                  ),
              ],
            _Index.juz => [
                for (var juz = 1; juz <= 30; juz++)
                  _PlaceRow(
                    number: juz,
                    title: context.juzNumber(juz),
                    note: context.reference(
                        mushaf, AyahRange.single(mushaf.firstOfJuz(juz))),
                    page: mushaf.pageOf(mushaf.firstOfJuz(juz)),
                    onOpen: (page) =>
                        MushafPage.open(context, mushaf, page: page),
                  ),
              ],
            _Index.bookmarks => [
                if (marks.bookmarks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child:
                        Text(l.quranNoBookmarks, style: context.text.bodyLarge),
                  )
                else if (_text case final text?)
                  for (final ayah in marks.bookmarks)
                    AyahRow(
                      mushaf: mushaf,
                      ayah: ayah,
                      text: text,
                      onTap: () => MushafPage.open(context, mushaf, ayah: ayah),
                    ),
              ],
          },
      ],
    );
  }
}

/// A surah or a juz, with the page it starts on.
class _PlaceRow extends StatelessWidget {
  final int number;
  final String title;
  final String note;
  final int page;
  final ValueChanged<int> onOpen;

  const _PlaceRow({
    required this.number,
    required this.title,
    required this.note,
    required this.page,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => onOpen(page),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.line))),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(context.digits(number),
                      style: context.text.headlineMedium
                          .copyWith(color: c.accentText)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: context.text.bodyLarge
                              .weight(FontWeight.w600)
                              .copyWith(height: 1.35)),
                      Text(note,
                          style:
                              context.text.bodyMedium.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(context.pageNumber(page), style: context.text.labelSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
