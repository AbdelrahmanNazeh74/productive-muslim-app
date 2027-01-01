import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../data/page_fonts.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_text.dart';
import '../cubit/marks_cubit.dart';
import '../cubit/recitation_cubit.dart';
import '../widgets/mushaf_sheet.dart';
import '../widgets/options_sheet.dart';
import '../widgets/quran_labels.dart';
import '../widgets/tafsir_sheet.dart';

/// The mushaf itself, page by page.
class MushafPage extends StatefulWidget {
  final Mushaf mushaf;
  final int page;

  /// Coloured until the page is touched, for a search result or a bookmark.
  final int? ayah;

  const MushafPage(
      {super.key, required this.mushaf, required this.page, this.ayah});

  static Future<void> open(BuildContext context, Mushaf mushaf,
      {int? page, int? ayah}) {
    final marks = context.read<MarksCubit>();
    final to = page ?? (ayah == null ? 1 : mushaf.pageOf(ayah));
    marks.turnTo(to);
    return Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: marks),
          BlocProvider(create: (_) => RecitationCubit()),
        ],
        child: MushafPage(mushaf: mushaf, page: to, ayah: ayah),
      ),
    ));
  }

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  late final _pages = PageController(initialPage: widget.page - 1);
  late int _page = widget.page;
  late AyahRange? _cameFor =
      widget.ayah == null ? null : AyahRange.single(widget.ayah!);
  AyahRange? _selected;

  /// Where a long press began. The selection runs from there to the finger.
  int _heldFrom = 0;

  /// The choices open away from the finger, so they don't cover the ayah.
  bool _choicesAtTop = false;
  bool _showBars = true;

  Mushaf get _mushaf => widget.mushaf;

  @override
  void initState() {
    super.initState();
    _keepScreenOn(true);
  }

  @override
  void dispose() {
    _keepScreenOn(false);
    _pages.dispose();
    super.dispose();
  }

  /// People read without touching the phone.
  static Future<void> _keepScreenOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {
      // The screen turning off is no reason to stop.
    }
  }

  void _select(AyahRange? range) => setState(() {
        _selected = range;
        _cameFor = null;
      });

  void _toggleBars() => setState(() {
        _showBars = !_showBars;
        _cameFor = null;
      });

  void _onTapAyah(int ayah) {
    final selected = _selected;
    if (selected == null) {
      _toggleBars();
    } else {
      _select(selected.tapped(ayah));
    }
  }

  void _onHoldStart(int ayah, double depth) {
    HapticFeedback.selectionClick();
    _heldFrom = ayah;
    _choicesAtTop = depth > 0.55;
    _select(AyahRange.single(ayah));
  }

  void _onHoldMove(int ayah) {
    final range = AyahRange.between(_heldFrom, ayah);
    if (range == _selected) return;
    HapticFeedback.selectionClick();
    _select(range);
  }

  void _turnTo(int page) {
    if (page == _page) return;
    (page - _page).abs() == 1
        ? _pages.animateToPage(page - 1,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut)
        : _pages.jumpToPage(page - 1);
  }

  Future<void> _copy(AyahRange range) async {
    final text = await AppDependencies.quran.text;
    await Clipboard.setData(ClipboardData(text: copyOf(_mushaf, text, range)));
    if (!mounted) return;
    _select(null);
    showNote(context, context.l10n.quranCopied);
  }

  void _openTafsir(AyahRange range) => TafsirSheet.show(
        context,
        mushaf: _mushaf,
        ayah: range.first,
        onAyah: (ayah) {
          _select(AyahRange.single(ayah));
          _turnTo(_mushaf.pageOf(ayah));
        },
      );

  /// A few chosen ayahs are read as chosen. One ayah starts a recitation that
  /// goes on to the end of its surah.
  void _listen(AyahRange range) {
    final to =
        range.length > 1 ? range.last : _mushaf.surahOf(range.first).last;
    context.read<RecitationCubit>().play(_mushaf, AyahRange(range.first, to),
        context.read<MarksCubit>().state.reciter);
    setState(() {
      _selected = null;
      _cameFor = null;
      _showBars = true;
    });
  }

  void _listenToPage() {
    // The first ayah that begins here.
    var ayah = _mushaf.firstAyahOf(_page);
    if (_mushaf.pageOf(ayah) < _page && ayah < _mushaf.lastAyahOf(_page)) {
      ayah++;
    }
    _listen(AyahRange.single(ayah));
  }

  void _onRecitation(BuildContext context, RecitationState state) {
    if (state.hasFailed) {
      showNote(context, context.l10n.quranPlayFailed);
      return;
    }
    final ayah = state.ayah;
    if (ayah == null) return;
    final page = _mushaf.pageOf(ayah);
    if (page != _page) _turnTo(page);
  }

  void _toggleBookmark(AyahRange range) {
    context.read<MarksCubit>().toggleBookmarks(range);
    _select(null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = MushafColors.of(context);
    final night = colors == MushafColors.night;
    final ink = PageInk.of(
        tajweed: context.select((MarksCubit m) => m.state.tajweed),
        night: night);
    final selected = _selected;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: BlocListener<RecitationCubit, RecitationState>(
        listenWhen: (a, b) => a.ayah != b.ayah || (!a.hasFailed && b.hasFailed),
        listener: _onRecitation,
        child: PopScope(
          // Back lets go of the selection first.
          canPop: selected == null,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) _select(null);
          },
          child: Scaffold(
            backgroundColor: colors.paper,
            body: Stack(
              children: [
                // Pages turn to the right, whatever the language of the app.
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: NotificationListener<ScrollStartNotification>(
                    // Turning the page by hand means reading goes on.
                    onNotification: (start) {
                      if (start.dragDetails != null && _showBars) {
                        setState(() => _showBars = false);
                      }
                      return false;
                    },
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: pageCount,
                      onPageChanged: (index) {
                        context.read<MarksCubit>().turnTo(index + 1);
                        setState(() {
// The selection goes on from the near end of the new page.
                          _choicesAtTop = index + 1 < _page;
                          _page = index + 1;
                        });
                      },
                      itemBuilder: (context, index) => _Leaf(
                        mushaf: _mushaf,
                        page: index + 1,
                        ink: ink,
                        selected: selected ?? _cameFor,
                        onTap: () =>
                            selected == null ? _toggleBars() : _select(null),
                        onTapAyah: _onTapAyah,
                        onHoldStart: _onHoldStart,
                        onHoldMove: _onHoldMove,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: _Bar(
                    isShown: selected == null ? _showBars : _choicesAtTop,
                    atTop: true,
                    child: selected != null && _choicesAtTop
                        ? _choices(context, selected)
                        : _topBar(context),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: BlocBuilder<RecitationCubit, RecitationState>(
                    builder: (context, recitation) => _Bar(
                      isShown: selected == null ? _showBars : !_choicesAtTop,
                      child: selected != null && !_choicesAtTop
                          ? _choices(context, selected)
                          : recitation.isOn
                              ? _PlayerBar(mushaf: _mushaf, state: recitation)
                              : _BrowseBar(
                                  page: _page,
                                  onTurn: _turnTo,
                                  onListen: _listenToPage,
                                ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _choices(BuildContext context, AyahRange selected) => _SelectionBar(
        title: context.reference(_mushaf, selected),
        count: selected.length,
        isMarked: context.watch<MarksCubit>().isMarked(selected),
        onCopy: () => _copy(selected),
        onTafsir: () => _openTafsir(selected),
        onListen: () => _listen(selected),
        onBookmark: () => _toggleBookmark(selected),
        onClose: () => _select(null),
      );

  Widget _topBar(BuildContext context) {
    final l = context.l10n;
    final surah = _mushaf.surahOfPage(_page);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          BackButton(color: context.colors.ink),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.surahName(surah),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium),
                Text(
                    '${context.juzNumber(_mushaf.juzOf(_mushaf.firstAyahOf(_page)))}'
                    ' · ${context.pageNumber(_page)}',
                    style: context.text.labelSmall),
              ],
            ),
          ),
          IconButton(
            tooltip: l.quranOptions,
            onPressed: () => OptionsSheet.show(context),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
    );
  }
}

/// One page of the mushaf with the surah, juz and page number around it, as in
/// print.
class _Leaf extends StatefulWidget {
  final Mushaf mushaf;
  final int page;
  final PageInk ink;
  final AyahRange? selected;
  final VoidCallback onTap;
  final ValueChanged<int> onTapAyah;
  final void Function(int ayah, double depth) onHoldStart;
  final ValueChanged<int> onHoldMove;

  const _Leaf({
    required this.mushaf,
    required this.page,
    required this.ink,
    required this.selected,
    required this.onTap,
    required this.onTapAyah,
    required this.onHoldStart,
    required this.onHoldMove,
  });

  @override
  State<_Leaf> createState() => _LeafState();
}

class _LeafState extends State<_Leaf> {
  PageFonts get _fonts => AppDependencies.pageFonts;
  QuranText? _text;
  bool _failed = false;

  bool get _isReady =>
      _fonts.isReady(widget.page, widget.ink) &&
      (!_opensSurah || _fonts.isReady(1, widget.ink));

  /// A basmala borrows the writing of the first page.
  bool get _opensSurah =>
      widget.mushaf.linesOf(widget.page).any((line) => line is BasmalaLine);

  @override
  void initState() {
    super.initState();
    _load();
    AppDependencies.quran.text.then((text) {
      if (mounted) setState(() => _text = text);
    }, onError: (_) {});
  }

  @override
  void didUpdateWidget(_Leaf old) {
    super.didUpdateWidget(old);
    if (old.ink != widget.ink) _load();
  }

  Future<void> _load() async {
    final ink = widget.ink;
    try {
      if (!_isReady) {
        await Future.wait([
          _fonts.load(widget.page, ink),
          if (_opensSurah) _fonts.load(1, ink),
        ]);
      }
      if (!mounted || ink != widget.ink) return;
      setState(() => _failed = false);
      // The pages on either side, so that they are there when turned to.
      for (final page in [widget.page + 1, widget.page - 1]) {
        if (page >= 1 && page <= pageCount) {
          _fonts.load(page, ink).ignore();
        }
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = MushafColors.of(context);
    final mushaf = widget.mushaf, page = widget.page;
    final small = context.text.labelSmall
        .copyWith(color: Color.lerp(colors.ink, colors.paper, 0.35));
    final reciting = context.select((RecitationCubit r) => r.state.ayah);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          // Lines longer than this would stand too far apart on a tablet.
          constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).height * 0.62),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                ExcludeSemantics(
                  child: MediaQuery.withNoTextScaling(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                                  'سورة ${mushaf.surahOfPage(page).nameAr}',
                                  style: small)),
                          Text(
                              'الجزء ${arabicNumber(mushaf.juzOf(mushaf.firstAyahOf(page)))}',
                              style: small),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _isReady
                      ? MushafSheet(
                          mushaf: mushaf,
                          page: page,
                          ink: widget.ink,
                          fonts: _fonts,
                          text: _text,
                          marked: widget.selected ??
                              (reciting == null
                                  ? null
                                  : AyahRange.single(reciting)),
                          onTap: widget.onTap,
                          onTapAyah: widget.onTapAyah,
                          onHoldStart: widget.onHoldStart,
                          onHoldMove: widget.onHoldMove,
                        )
                      : Center(
                          child: _failed
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(context.l10n.quranFailed,
                                        style: context.text.bodyLarge),
                                    TextButton(
                                        onPressed: _load,
                                        child: Text(context.l10n.buttonRetry)),
                                  ],
                                )
                              : const SizedBox(),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 0, 6),
                  child: MediaQuery.withNoTextScaling(
                    child: Text(arabicNumber(page), style: small),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slides in from its edge of the screen.
class _Bar extends StatelessWidget {
  final bool isShown;
  final bool atTop;
  final Widget child;
  const _Bar({required this.isShown, required this.child, this.atTop = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final side = BorderSide(color: c.line);
    return ExcludeSemantics(
      excluding: !isShown,
      child: IgnorePointer(
        ignoring: !isShown,
        child: AnimatedSlide(
          offset: isShown ? Offset.zero : Offset(0, atTop ? -1 : 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: Material(
            color: c.surface,
            shape: Border(
                top: atTop ? BorderSide.none : side,
                bottom: atTop ? side : BorderSide.none),
            child: SafeArea(
              top: atTop,
              bottom: !atTop,
              child: SizedBox(
                width: double.infinity,
                child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves through the mushaf.
class _BrowseBar extends StatefulWidget {
  final int page;
  final ValueChanged<int> onTurn;
  final VoidCallback onListen;
  const _BrowseBar(
      {required this.page, required this.onTurn, required this.onListen});

  @override
  State<_BrowseBar> createState() => _BrowseBarState();
}

class _BrowseBarState extends State<_BrowseBar> {
  /// The page under the finger, until it is let go.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final page = _dragged?.round() ?? widget.page;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.quranHint,
              textAlign: TextAlign.center, style: context.text.labelSmall),
          Row(
            children: [
              IconButton(
                tooltip: l.quranListen,
                onPressed: widget.onListen,
                icon: const Icon(Icons.play_arrow_rounded, size: 30),
              ),
              Expanded(
                // Follows the pages, which run from right to left.
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Slider(
                    min: 1,
                    max: pageCount.toDouble(),
                    value: page.toDouble(),
                    semanticFormatterCallback: (v) =>
                        context.pageNumber(v.round()),
                    onChanged: (v) => setState(() => _dragged = v),
                    onChangeEnd: (v) {
                      setState(() => _dragged = null);
                      widget.onTurn(v.round());
                    },
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(context.digits(page),
                    textAlign: TextAlign.center,
                    style: context.text.titleMedium),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What can be done with the chosen ayahs.
class _SelectionBar extends StatelessWidget {
  final String title;
  final int count;
  final bool isMarked;
  final VoidCallback onCopy;
  final VoidCallback onTafsir;
  final VoidCallback onListen;
  final VoidCallback onBookmark;
  final VoidCallback onClose;

  const _SelectionBar({
    required this.title,
    required this.count,
    required this.isMarked,
    required this.onCopy,
    required this.onTafsir,
    required this.onListen,
    required this.onBookmark,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  count == 1
                      ? title
                      : '$title · ${context.digits(l.quranAyahs(count))}',
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l.quranClear,
                onPressed: onClose,
                icon: const Icon(Icons.close, size: 22),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Action(Icons.copy_outlined, l.quranCopy, onCopy, isMain: true),
              _Action(Icons.menu_book_outlined, l.quranTafsir, onTafsir),
              _Action(Icons.play_arrow_rounded, l.quranListen, onListen),
              _Action(isMarked ? Icons.bookmark : Icons.bookmark_outline,
                  isMarked ? l.quranUnbookmark : l.quranBookmark, onBookmark),
            ],
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isMain;
  const _Action(this.icon, this.label, this.onTap, {this.isMain = false});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = isMain ? c.onPrimary : c.ink;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: Material(
              color: isMain ? c.primary : c.soft,
              borderRadius: BorderRadius.circular(AppRadius.md),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 60),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 22, color: ink),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(label,
                              style:
                                  context.text.labelSmall.copyWith(color: ink)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerBar extends StatelessWidget {
  final Mushaf mushaf;
  final RecitationState state;
  const _PlayerBar({required this.mushaf, required this.state});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final player = context.read<RecitationCubit>();
    final reciter = context.select((MarksCubit m) => m.state.reciter);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${context.reference(mushaf, AyahRange.single(state.ayah!))}'
            ' · ${context.reciterName(reciter)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelLarge,
          ),
          // Players look the same in every language.
          Row(
            textDirection: TextDirection.ltr,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: l.quranRepeat,
                isSelected: state.isRepeating,
                color: state.isRepeating ? c.accentText : c.hint,
                onPressed: () => player.repeat(!state.isRepeating),
                icon: const Icon(Icons.repeat),
              ),
              IconButton(
                tooltip: l.quranPreviousAyah,
                onPressed: () => player.move(-1),
                icon: const Icon(Icons.skip_previous_rounded, size: 30),
              ),
              IconButton.filled(
                tooltip: state.isPlaying ? l.quranPause : l.quranPlay,
                onPressed: player.toggle,
                icon: state.isLoading
                    ? SizedBox.square(
                        dimension: 30,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: c.onPrimary),
                        ),
                      )
                    : Icon(
                        state.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 30),
              ),
              IconButton(
                tooltip: l.quranNextAyah,
                onPressed: () => player.move(1),
                icon: const Icon(Icons.skip_next_rounded, size: 30),
              ),
              IconButton(
                tooltip: l.quranStop,
                onPressed: player.stop,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
