import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/labels.dart';
import '../theme/app_theme.dart';
import 'page_frame.dart';

/// A pushed page of rows: settings, backup and the like.
class RowsPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  /// Stays at the foot of the page, above the keyboard.
  final Widget? footer;

  const RowsPage({
    super.key,
    required this.title,
    required this.children,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final side = pageSide(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(side, 8, side, 32),
                children: children,
              ),
            ),
            if (footer != null)
              Padding(
                padding: EdgeInsets.fromLTRB(side, 12, side, 16),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

/// Rows under one heading.
class RowGroup extends StatelessWidget {
  final String title;
  final String? note;
  final List<Widget> children;

  const RowGroup({
    super.key,
    required this.title,
    required this.children,
    this.note,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(title),
            if (note != null) ...[
              const SizedBox(height: 2),
              Text(note!, style: context.text.bodyMedium),
            ],
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      );
}

class _RowFrame extends StatelessWidget {
  final Widget child;
  const _RowFrame({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.colors.line)),
        ),
        child: child,
      );
}

class _RowText extends StatelessWidget {
  final String title;
  final String? note;
  final Color? color;
  const _RowText(this.title, this.note, {this.color});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: context.text.bodyLarge
                  .weight(FontWeight.w500)
                  .copyWith(color: color, height: 1.35)),
          if (note != null && note!.isNotEmpty)
            Text(note!,
                style: context.text.bodyMedium.copyWith(fontSize: 13)),
        ],
      );
}

/// One thing for a screen reader. Without it, a row that is the only button in
/// its group is read together with the heading.
Widget _rowButton(Widget child) =>
    MergeSemantics(child: Semantics(button: true, child: child));

/// Opens something.
class LinkRow extends StatelessWidget {
  final String title;
  final String? note;
  final bool destructive;
  final VoidCallback onTap;

  const LinkRow({
    super.key,
    required this.title,
    required this.onTap,
    this.note,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) => _rowButton(InkWell(
        onTap: onTap,
        child: _RowFrame(
          child: Row(
            children: [
              Expanded(
                child: _RowText(title, note,
                    color: destructive
                        ? context.colors.error
                        : context.colors.ink),
              ),
              Icon(Icons.chevron_right, size: 22, color: context.colors.hint),
            ],
          ),
        ),
      ));
}

/// Turns something on or off. The whole row is the target.
class SwitchRow extends StatelessWidget {
  final String title;
  final String? note;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.note,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: InkWell(
          onTap: () => onChanged(!value),
          child: _RowFrame(
            child: Row(
              children: [
                Expanded(child: _RowText(title, note)),
                const SizedBox(width: 12),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      );
}

/// One choice out of a few.
class ChoiceRow extends StatelessWidget {
  final String title;
  final String? note;
  final bool selected;
  final VoidCallback onTap;

  /// For lists where several can be chosen.
  final bool multiple;

  /// A control of its own in front of the choice, such as a play button.
  final Widget? leading;

  const ChoiceRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.note,
    this.multiple = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final leading = this.leading;
    Widget frame(Widget child) =>
        leading == null ? _RowFrame(child: child) : child;
    final choice = MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: !multiple,
        child: InkWell(
          onTap: onTap,
          child: frame(
            Row(
              children: [
                Expanded(child: _RowText(title, note)),
                const SizedBox(width: 12),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: multiple ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius: multiple ? BorderRadius.circular(6) : null,
                    color: selected ? c.primary : null,
                    border: selected
                        ? null
                        : Border.all(color: c.hint, width: 1.5),
                  ),
                  child: selected
                      ? Icon(Icons.check, size: 16, color: c.onPrimary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (leading == null) return choice;
    return _RowFrame(
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(child: choice),
        ],
      ),
    );
  }
}

/// A number picked on a slider, with its meaning written out.
class SliderRow extends StatelessWidget {
  final String title;
  final String Function(int) label;
  final String? note;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  const SliderRow({
    super.key,
    required this.title,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.note,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: context.text.bodyLarge.weight(FontWeight.w500)),
                ),
                const SizedBox(width: 12),
                Text(label(value), style: context.text.titleMedium),
              ],
            ),
            Slider(
              value: value.clamp(min, max).toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: (max - min) ~/ step,
              padding: const EdgeInsets.symmetric(vertical: 14),
              semanticFormatterCallback: (v) => label(v.round()),
              onChanged: (v) => onChanged(v.round()),
            ),
            if (note != null)
              Text(note!,
                  style: context.text.bodyMedium.copyWith(fontSize: 13)),
          ],
        ),
      );
}

/// A time of day; tapping it opens the picker.
class TimeRow extends StatelessWidget {
  final String title;
  final int hour;
  final int minute;
  final ValueChanged<TimeOfDay> onChanged;

  const TimeRow({
    super.key,
    required this.title,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => _rowButton(InkWell(
        onTap: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(hour: hour, minute: minute),
          );
          if (picked != null) onChanged(picked);
        },
        child: _RowFrame(
          child: Row(
            children: [
              Expanded(child: _RowText(title, null)),
              Text(
                context.time(DateTime(2026, 1, 1, hour, minute)),
                style: context.text.titleMedium,
              ),
            ],
          ),
        ),
      ));
}

/// The seven days, 0 being Monday as in the saved profile. They are laid out
/// in the order of the person's own week.
class DayPicker extends StatelessWidget {
  final Iterable<int> selected;
  final ValueChanged<int> onToggle;

  const DayPicker({super.key, required this.selected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = context.l10n.localeName;
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(child: _day(context, c, locale, (first + i + 6) % 7)),
      ],
    );
  }

  Widget _day(BuildContext context, AppPalette c, String locale, int day) {
    final on = selected.contains(day);
    // 5 January 2026 was a Monday.
    final date = DateTime(2026, 1, 5 + day);
    return Semantics(
      button: true,
      checked: on,
      label: DateFormat('EEEE', locale).format(date),
      excludeSemantics: true,
      onTap: () => onToggle(day),
      child: InkResponse(
        onTap: () => onToggle(day),
        child: Container(
          height: 48,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? c.primary : c.soft,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: FittedBox(
            child: Text(
              DateFormat('EEEEE', locale).format(date),
              style: context.text.labelLarge
                  .copyWith(color: on ? c.onPrimary : c.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button that shows it is working and cannot be pressed twice.
class BusyButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: busy ? null : onPressed,
        child: busy
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: context.colors.hint),
              )
            : Text(label),
      );
}

/// Asks before something that changes or removes data.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(dialog.l10n.buttonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: destructive
                ? TextButton.styleFrom(foregroundColor: dialog.colors.error)
                : null,
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

void showNote(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
