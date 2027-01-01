import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_text.dart';
import '../widgets/mushaf_sheet.dart';
import '../widgets/quran_labels.dart';
import 'mushaf_page.dart';

/// Finds words, surahs, ayahs by number, and pages.
class QuranSearchPage extends StatefulWidget {
  final Mushaf mushaf;
  const QuranSearchPage({super.key, required this.mushaf});

  @override
  State<QuranSearchPage> createState() => _QuranSearchPageState();
}

class _QuranSearchPageState extends State<QuranSearchPage> {
  final _typed = TextEditingController();
  Timer? _pause;
  QuranText? _text;

  String _query = '';
  List<int> _found = const [];

  @override
  void initState() {
    super.initState();
    AppDependencies.quran.text.then((text) {
      if (!mounted) return;
      _text = text;
      _search();
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _pause?.cancel();
    _typed.dispose();
    super.dispose();
  }

  void _search() => setState(() {
        _query = _typed.text.trim();
        _found = _text?.find(_query) ?? const [];
      });

  void _onTyped(String _) {
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 250), _search);
  }

  void _open({int? page, int? ayah}) =>
      MushafPage.open(context, widget.mushaf, page: page, ayah: ayah);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mushaf = widget.mushaf;
    final side = pageSide(context);
    final exact = ayahFromReference(mushaf, _query);
    final page = pageFromText(_query);
    final surahs = _query.isEmpty
        ? const <Surah>[]
        : mushaf.surahs.where((s) => isNamed(s, _query)).toList();
    final top = <Widget>[
      if (page != null)
        LinkRow(
            title: context.pageNumber(page),
            note: context.surahName(mushaf.surahOfPage(page)),
            onTap: () => _open(page: page)),
      if (exact != null)
        LinkRow(
            title: context.reference(mushaf, AyahRange.single(exact)),
            onTap: () => _open(ayah: exact)),
      for (final surah in surahs)
        LinkRow(
            title: context.surahName(surah),
            note: context.pageNumber(mushaf.pageOf(surah.first)),
            onTap: () => _open(page: mushaf.pageOf(surah.first))),
      if (_found.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(context.digits(l.quranFound(_found.length)),
              style: context.text.labelLarge),
        ),
      if (_query.length > 1 &&
          _text != null &&
          page == null &&
          exact == null &&
          surahs.isEmpty &&
          _found.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Text(l.quranSearchNone, style: context.text.bodyLarge),
        ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.quranSearch)),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, 8, side, 8),
            child: TextField(
              controller: _typed,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onTyped,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: l.quranSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(side, 0, side, 32),
              itemCount: top.length + _found.length,
              itemBuilder: (context, i) => i < top.length
                  ? top[i]
                  : AyahRow(
                      mushaf: mushaf,
                      ayah: _found[i - top.length],
                      text: _text!,
                      onTap: () => _open(ayah: _found[i - top.length]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An ayah in a list, in the mushaf's writing, with where it is.
class AyahRow extends StatelessWidget {
  final Mushaf mushaf;
  final int ayah;
  final QuranText text;
  final VoidCallback onTap;

  const AyahRow({
    super.key,
    required this.mushaf,
    required this.ayah,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.colors.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    text.hafs[ayah],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                        fontFamily: hafsFont,
                        fontSize: 21,
                        height: 1.8,
                        color: context.colors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${context.reference(mushaf, AyahRange.single(ayah))}'
                    ' · ${context.pageNumber(mushaf.pageOf(ayah))}',
                    style: context.text.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
