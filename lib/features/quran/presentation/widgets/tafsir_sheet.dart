import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_choices.dart';
import '../../domain/quran_marks.dart';
import '../../domain/quran_text.dart';
import '../cubit/marks_cubit.dart';
import 'mushaf_sheet.dart';
import 'quran_labels.dart';

/// What the books say about one ayah, with the ayahs around it a tap away.
class TafsirSheet extends StatefulWidget {
  final Mushaf mushaf;
  final int ayah;

  /// Lets the mushaf behind follow along.
  final ValueChanged<int> onAyah;

  const TafsirSheet({
    super.key,
    required this.mushaf,
    required this.ayah,
    required this.onAyah,
  });

  static Future<void> show(BuildContext context,
      {required Mushaf mushaf,
      required int ayah,
      required ValueChanged<int> onAyah}) {
    final marks = context.read<MarksCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: marks,
        child: TafsirSheet(mushaf: mushaf, ayah: ayah, onAyah: onAyah),
      ),
    );
  }

  @override
  State<TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<TafsirSheet> {
  late int _ayah = widget.ayah;
  late TafsirBook _book = context.read<MarksCubit>().state.book;
  late Future<String?> _said = _read();
  String? _shown;
  bool _copied = false;

  Future<String?> _read() async {
    _shown = null;
    return _shown = await AppDependencies.tafsir.read(_book, _ayah);
  }

  void _go(int ayah) {
    setState(() {
      _ayah = ayah;
      _copied = false;
      _said = _read();
    });
    widget.onAyah(ayah);
  }

  void _choose(TafsirBook book) {
    context.read<MarksCubit>().chooseBook(book);
    setState(() {
      _book = book;
      _copied = false;
      _said = _read();
    });
  }

  Future<void> _copy() async {
    final said = _shown;
    if (said == null) return;
    final text = await AppDependencies.quran.text;
    final ayah = copyOf(widget.mushaf, text, AyahRange.single(_ayah));
    final name = _book.isEnglish ? _book.nameEn : _book.nameAr;
    await Clipboard.setData(ClipboardData(text: '$ayah\n\n$name:\n$said'));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return FractionallySizedBox(
      heightFactor: 0.88,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                IconButton(
                  tooltip: l.quranPreviousAyah,
                  onPressed: _ayah > 0 ? () => _go(_ayah - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      context.reference(widget.mushaf, AyahRange.single(_ayah)),
                      textAlign: TextAlign.center,
                      style: context.text.headlineMedium,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.quranNextAyah,
                  onPressed:
                      _ayah < ayahCount - 1 ? () => _go(_ayah + 1) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              // A new ayah or book starts from the top.
              key: ValueKey((_ayah, _book)),
              future: _said,
              builder: (context, said) => ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  _AyahText(ayah: _ayah),
                  const SizedBox(height: 20),
                  _BookButton(book: _book, onChanged: _choose),
                  const SizedBox(height: 16),
                  if (said.hasError) ...[
                    Text(l.quranTafsirFailed, style: context.text.bodyLarge),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => setState(() => _said = _read()),
                        child: Text(l.buttonRetry),
                      ),
                    ),
                  ] else if (said.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (said.data == null)
                    Text(l.quranNoTafsir,
                        style: context.text.bodyLarge.copyWith(color: c.muted))
                  else
                    // Some books write 80,000 letters on one ayah, so each
                    // paragraph is laid out when it is reached.
                    for (final part in said.data!.split(RegExp(r'\n\s*\n')))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Directionality(
                          textDirection: _book.isEnglish
                              ? TextDirection.ltr
                              : TextDirection.rtl,
                          child: Text(
                            part.trim(),
                            style: context.text.bodyLarge
                                .copyWith(fontSize: 17, height: 1.85),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration:
                BoxDecoration(border: Border(top: BorderSide(color: c.line))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _copy,
                    icon: Icon(_copied ? Icons.check : Icons.copy_outlined,
                        size: 20),
                    label: Text(_copied ? l.quranCopied : l.quranCopy),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One ayah on its own, in the mushaf's writing.
class _AyahText extends StatelessWidget {
  final int ayah;
  const _AyahText({required this.ayah});

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: AppDependencies.quran.text,
        builder: (context, text) => Text(
          text.data?.hafs[ayah] ?? '',
          textDirection: TextDirection.rtl,
          style: TextStyle(
              fontFamily: hafsFont,
              fontSize: 24,
              height: 1.9,
              color: context.colors.ink),
        ),
      );
}

class _BookButton extends StatelessWidget {
  final TafsirBook book;
  final ValueChanged<TafsirBook> onChanged;
  const _BookButton({required this.book, required this.onChanged});

  @override
  Widget build(BuildContext context) => BlocBuilder<MarksCubit, QuranMarks>(
        builder: (context, _) => DropdownButtonFormField<TafsirBook>(
          initialValue: book,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.quranBook),
          items: [
            for (final one in TafsirBook.values)
              DropdownMenuItem(
                value: one,
                child: Text(
                  one.isOffline
                      ? context.bookName(one)
                      : '${context.bookName(one)} · '
                          '${context.l10n.quranBookOnline}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          // Once chosen, the name is enough.
          selectedItemBuilder: (context) => [
            for (final one in TafsirBook.values)
              Text(context.bookName(one), overflow: TextOverflow.ellipsis),
          ],
          onChanged: (one) {
            if (one != null) onChanged(one);
          },
        ),
      );
}
