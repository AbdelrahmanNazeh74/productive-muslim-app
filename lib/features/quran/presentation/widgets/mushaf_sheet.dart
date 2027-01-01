import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../data/page_fonts.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_text.dart';

/// The font for single ayahs and for the names of the surahs.
const hafsFont = 'UthmanicHafs';

/// The paper and ink of the mushaf: warm by day, the night sky after dark.
class MushafColors {
  final Color paper;
  final Color ink;
  final Color frame;
  final Color frameFill;
  final Color selection;

  const MushafColors._(
      this.paper, this.ink, this.frame, this.frameFill, this.selection);

  static const day = MushafColors._(Color(0xFFFFFBF0), Color(0xFF14263A),
      Color(0xFF9A7B3C), Color(0xFFF6ECD3), Color(0x52FFB21A));
  static const night = MushafColors._(Color(0xFF12162F), Color(0xFFFFFFFF),
      Color(0xFFC9A65A), Color(0xFF1F2547), Color(0x4D8CB8DA));

  static MushafColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? night : day;
}

class _Word {
  final TextPainter text;
  final int ayah;

  /// Its left edge.
  final double x;
  const _Word(this.text, this.ayah, this.x);
}

/// Where every word of a page stands in a given space.
class PageLayout {
  final int page;
  final Size size;
  final double _scale;
  final double _pitch;
  final double _top;
  final List<List<_Word>> _words;
  final List<MushafLine> _lines;
  final List<TextPainter?> _titles;

  PageLayout._(this.page, this.size, this._scale, this._pitch, this._top,
      this._words, this._lines, this._titles);

  /// The closest and the widest the lines may stand, in letter heights.
  static const _tight = 1.72, _loose = 2.35;

  factory PageLayout(
      Mushaf mushaf, int page, Size size, PageInk ink, MushafColors colors) {
    final lines = mushaf.linesOf(page);
    final opening = page <= 2;
    final width = opening ? size.width * 0.86 : size.width;
    // A full line is about 17 letter heights wide. Once the widest line of the
    // page is known, everything is scaled to fit it exactly.
    final letter = width / 17;

    TextPainter write(int word, int fontPage) => TextPainter(
          text: TextSpan(
            text: mushaf.glyphOf(word),
            style: TextStyle(
                fontFamily: PageFonts.family(fontPage, ink),
                fontSize: letter,
                color: colors.ink),
          ),
          textDirection: TextDirection.rtl,
        )..layout();

    final painters = <List<(TextPainter, int)>>[
      for (final line in lines)
        switch (line) {
          WordsLine(:final first, :final last) => [
              for (var w = first; w <= last; w++)
                (write(w, page), mushaf.ayahOfWord(w)),
            ],
          // The opening words of the first page, without the end mark.
          BasmalaLine() => [for (var w = 1; w <= 4; w++) (write(w, 1), -1)],
          SurahTitleLine() => const [],
        },
    ];
    double natural(List<(TextPainter, int)> line) =>
        line.fold(0, (sum, word) => sum + word.$1.width);

    final widest = painters.map(natural).reduce(max);
    final rows = opening ? 8 : 15;
    var scale = min(width / max(widest, opening ? letter * 9 : letter * 15.5),
        size.height / rows / _tight / letter);
    if (opening) scale = min(scale, 1.3);
    final pitch =
        min(size.height / rows, letter * scale * (opening ? 2.6 : _loose));
    final top = (size.height - pitch * lines.length) / 2;

    final words = <List<_Word>>[];
    for (final (i, line) in lines.indexed) {
      final row = painters[i];
      final own = natural(row) * scale;
      final filled =
          line is WordsLine && !line.isCentred && row.length > 1 && !opening;
      // When the height sets the size, the lines keep a common narrower width.
      final target = min(width, widest * scale);
      final gap = filled ? (target - own) / (row.length - 1) : 0.0;
      var right = size.width / 2 + (filled ? target : own) / 2;
      words.add([
        for (final (text, ayah) in row)
          _Word(text, ayah, () {
            final x = right - text.width * scale;
            right = x - gap;
            return x;
          }()),
      ]);
    }

    return PageLayout._(page, size, scale, pitch, top, words, lines, [
      for (final line in lines)
        if (line is SurahTitleLine)
          TextPainter(
            text: TextSpan(
              text: 'سورة ${mushaf.surahs[line.surah - 1].nameAr}',
              style: TextStyle(
                  fontFamily: hafsFont,
                  fontSize: letter * scale * 1.05,
                  height: 1,
                  color: colors.ink),
            ),
            textDirection: TextDirection.rtl,
          )..layout()
        else
          null,
    ]);
  }

  Rect _rectOf(_Word word, int row) => Rect.fromLTWH(
      word.x, _top + row * _pitch, word.text.width * _scale, _pitch);

  /// The ayah at a point, or the closest on its line.
  int? ayahAt(Offset at) {
    final row = ((at.dy - _top) / _pitch).floor();
    if (row < 0 || row >= _words.length) return null;
    _Word? closest;
    var distance = double.infinity;
    for (final word in _words[row]) {
      if (word.ayah < 0) continue;
      final rect = _rectOf(word, row);
      final away = at.dx < rect.left
          ? rect.left - at.dx
          : at.dx > rect.right
              ? at.dx - rect.right
              : 0.0;
      if (away < distance) {
        distance = away;
        closest = word;
      }
    }
    return closest?.ayah;
  }

  /// One box on each line that [range] has words on.
  List<Rect> boxesOf(AyahRange range) => [
        for (final (row, words) in _words.indexed)
          if (words
                  .where((w) => w.ayah >= 0 && range.contains(w.ayah))
                  .map((w) => _rectOf(w, row))
                  .fold<Rect?>(null, (all, r) => all?.expandToInclude(r) ?? r)
              case final box?)
            box,
      ];

  void _paint(Canvas canvas, MushafColors colors, AyahRange? marked) {
    if (marked != null) {
      final paint = Paint()..color = colors.selection;
      for (final box in boxesOf(marked)) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                box.inflate(1).deflate(1), const Radius.circular(6)),
            paint);
      }
    }
    for (final (row, line) in _lines.indexed) {
      final top = _top + row * _pitch;
      if (line is SurahTitleLine) {
        final title = _titles[row]!;
        final box =
            Rect.fromLTWH(0, top + _pitch * 0.08, size.width, _pitch * 0.84);
        _paintTitleFrame(canvas, box, title.width, colors);
        title.paint(
            canvas,
            Offset((size.width - title.width) / 2,
                box.center.dy - title.height / 2));
        continue;
      }
      for (final word in _words[row]) {
        final baseline =
            word.text.computeDistanceToActualBaseline(TextBaseline.alphabetic);
        canvas
          ..save()
          ..translate(
              word.x,
              top +
                  _pitch / 2 +
                  _letterDrop * word.text.text!.style!.fontSize! * _scale)
          ..scale(_scale);
        word.text.paint(canvas, Offset(0, -baseline));
        canvas.restore();
      }
    }
  }

  /// How far the baseline is below the middle of the line.
  static const _letterDrop = 0.27;

  static void _paintTitleFrame(
      Canvas canvas, Rect box, double name, MushafColors colors) {
    final h = box.height;
    final line = Paint()
      ..color = colors.frame
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final thin = Paint()
      ..color = colors.frame
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final outer = box.deflate(0.6);
    canvas
      ..drawRect(outer, Paint()..color = colors.frameFill)
      ..drawRect(outer, line)
      ..drawRect(outer.deflate(3), thin);

    // The name lies in a cartouche with pointed ends.
    final half = min(name / 2 + h * 0.9, box.width / 2 - h * 0.9);
    final c = box.center;
    final inner = h / 2 - 3.5;
    canvas
      ..drawPath(
          Path()
            ..moveTo(c.dx - half, c.dy)
            ..quadraticBezierTo(c.dx - half + inner * 0.5, c.dy - inner * 0.35,
                c.dx - half + inner, c.dy - inner)
            ..lineTo(c.dx + half - inner, c.dy - inner)
            ..quadraticBezierTo(c.dx + half - inner * 0.5, c.dy - inner * 0.35,
                c.dx + half, c.dy)
            ..quadraticBezierTo(c.dx + half - inner * 0.5, c.dy + inner * 0.35,
                c.dx + half - inner, c.dy + inner)
            ..lineTo(c.dx - half + inner, c.dy + inner)
            ..quadraticBezierTo(c.dx - half + inner * 0.5, c.dy + inner * 0.35,
                c.dx - half, c.dy)
            ..close(),
          Paint()..color = colors.paper)
      ..drawLine(Offset(c.dx - half + inner, c.dy - inner),
          Offset(c.dx + half - inner, c.dy - inner), thin)
      ..drawLine(Offset(c.dx - half + inner, c.dy + inner),
          Offset(c.dx + half - inner, c.dy + inner), thin);
    for (final side in [-1.0, 1.0]) {
      // Eight-pointed stars fill what is left on either side.
      final from = c.dx + side * half, to = c.dx + side * box.width / 2;
      final room = (to - from).abs();
      final r = min(h * 0.24, room / 3);
      final at = Offset(from + side * room / 2, c.dy);
      final star = Path();
      for (var i = 0; i < 16; i++) {
        final angle = i * pi / 8, reach = i.isEven ? r : r * 0.68;
        final p = at + Offset(cos(angle), sin(angle)) * reach;
        i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      canvas
        ..drawPath(star..close(), thin)
        ..drawCircle(at, r * 0.3, Paint()..color = colors.frame);
    }
  }

  void dispose() {
    for (final row in _words) {
      for (final word in row) {
        word.text.dispose();
      }
    }
    for (final title in _titles) {
      title?.dispose();
    }
  }
}

/// The written part of one page, ready to be touched.
class MushafSheet extends StatefulWidget {
  final Mushaf mushaf;
  final int page;
  final PageInk ink;
  final PageFonts fonts;

  /// What is selected or being recited.
  final AyahRange? marked;

  /// Read out by screen readers once it has loaded.
  final QuranText? text;
  final VoidCallback onTap;
  final ValueChanged<int> onTapAyah;

  /// Also tells how far down the page the finger is, from 0 to 1.
  final void Function(int ayah, double depth) onHoldStart;
  final ValueChanged<int> onHoldMove;

  const MushafSheet({
    super.key,
    required this.mushaf,
    required this.page,
    required this.ink,
    required this.fonts,
    required this.onTap,
    required this.onTapAyah,
    required this.onHoldStart,
    required this.onHoldMove,
    this.marked,
    this.text,
  });

  @override
  State<MushafSheet> createState() => _MushafSheetState();
}

class _MushafSheetState extends State<MushafSheet> {
  PageLayout? _layout;
  Object? _layoutKey;

  @override
  void dispose() {
    _layout?.dispose();
    super.dispose();
  }

  PageLayout _layoutFor(Size size, MushafColors colors) {
    final key = (size, colors, widget.ink, widget.page);
    if (key != _layoutKey) {
      _layout?.dispose();
      _layout =
          PageLayout(widget.mushaf, widget.page, size, widget.ink, colors);
      _layoutKey = key;
    }
    return _layout!;
  }

  void _at(Offset point, ValueChanged<int> then) {
    final ayah = _layout?.ayahAt(point);
    if (ayah != null) then(ayah);
  }

  @override
  Widget build(BuildContext context) {
    final colors = MushafColors.of(context);
    return LayoutBuilder(builder: (context, room) {
      final layout = _layoutFor(room.biggest, colors);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (d) {
          final ayah = layout.ayahAt(d.localPosition);
          ayah == null ? widget.onTap() : widget.onTapAyah(ayah);
        },
        onLongPressStart: (d) => _at(
            d.localPosition,
            (ayah) =>
                widget.onHoldStart(ayah, d.localPosition.dy / room.maxHeight)),
        onLongPressMoveUpdate: (d) => _at(d.localPosition, widget.onHoldMove),
        child: CustomPaint(
          size: room.biggest,
          painter: _SheetPainter(layout, colors, widget),
        ),
      );
    });
  }
}

class _SheetPainter extends CustomPainter {
  final PageLayout layout;
  final MushafColors colors;
  final MushafSheet sheet;
  const _SheetPainter(this.layout, this.colors, this.sheet);

  @override
  void paint(Canvas canvas, Size size) =>
      layout._paint(canvas, colors, sheet.marked);

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.layout != layout || old.sheet.marked != sheet.marked;

  @override
  SemanticsBuilderCallback get semanticsBuilder => (_) => [
        for (var i = sheet.mushaf.firstAyahOf(sheet.page);
            i <= sheet.mushaf.lastAyahOf(sheet.page);
            i++)
          CustomPainterSemantics(
            rect: layout
                .boxesOf(AyahRange.single(i))
                .reduce((a, b) => a.expandToInclude(b)),
            properties: SemanticsProperties(
              label: '${sheet.text?.copy[i] ?? ''} '
                  '${arabicNumber(sheet.mushaf.numberInSurah(i))}',
              textDirection: TextDirection.rtl,
              selected: sheet.marked?.contains(i) ?? false,
              onTap: () => sheet.onTapAyah(i),
              onLongPress: () => sheet.onHoldStart(i, 0),
            ),
          ),
      ];

  @override
  bool shouldRebuildSemantics(_SheetPainter old) =>
      old.layout != layout ||
      old.sheet.marked != sheet.marked ||
      old.sheet.text != sheet.text;
}
