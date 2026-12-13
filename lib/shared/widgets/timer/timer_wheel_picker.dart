import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

/// 3-column Hours / Minutes / Seconds wheel picker with quick-select presets.
///
/// Always renders numbers in [TextDirection.ltr] so `HH : MM : SS` stays
/// consistent in RTL locales.
class TimerWheelPicker extends StatefulWidget {
  const TimerWheelPicker({
    super.key,
    required this.totalSeconds,
    required this.onChanged,
    this.showUnitLabels = true,
  });

  final int totalSeconds;
  final ValueChanged<int> onChanged;
  final bool showUnitLabels;

  static const List<int> presetMinutes = <int>[45, 30, 25];

  @override
  State<TimerWheelPicker> createState() => _TimerWheelPickerState();
}

class _TimerWheelPickerState extends State<TimerWheelPicker> {
  late FixedExtentScrollController _hoursController;
  late FixedExtentScrollController _minutesController;
  late FixedExtentScrollController _secondsController;
  bool _isSyncingFromWidget = false;

  int get _hours => (widget.totalSeconds ~/ 3600).clamp(0, 23);
  int get _minutes => ((widget.totalSeconds % 3600) ~/ 60).clamp(0, 59);
  int get _seconds => (widget.totalSeconds % 60).clamp(0, 59);

  @override
  void initState() {
    super.initState();
    _hoursController = FixedExtentScrollController(initialItem: _hours);
    _minutesController = FixedExtentScrollController(initialItem: _minutes);
    _secondsController = FixedExtentScrollController(initialItem: _seconds);
  }

  @override
  void didUpdateWidget(TimerWheelPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.totalSeconds != widget.totalSeconds) {
      _isSyncingFromWidget = true;
      try {
        if (_hoursController.hasClients &&
            _hoursController.selectedItem != _hours) {
          _hoursController.jumpToItem(_hours);
        }
        if (_minutesController.hasClients &&
            _minutesController.selectedItem != _minutes) {
          _minutesController.jumpToItem(_minutes);
        }
        if (_secondsController.hasClients &&
            _secondsController.selectedItem != _seconds) {
          _secondsController.jumpToItem(_seconds);
        }
      } finally {
        _isSyncingFromWidget = false;
      }
    }
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  void _emitCurrent({int? h, int? m, int? s}) {
    if (_isSyncingFromWidget) return;
    final int nextH = h ?? _hours;
    final int nextM = m ?? _minutes;
    final int nextS = s ?? _seconds;
    widget.onChanged(nextH * 3600 + nextM * 60 + nextS);
  }

  Future<void> _openDurationInputDialog() async {
    final int? updatedSeconds = await showDialog<int>(
      context: context,
      builder: (_) => _DurationInputDialog(
        initialHours: _hours,
        initialMinutes: _minutes,
        initialSeconds: _seconds,
      ),
    );
    if (updatedSeconds == null || !mounted) return;
    widget.onChanged(updatedSeconds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Color primaryText = context.isLightTheme
        ? context.brand.headlineText
        : context.colors.onSurface;
    final Color mutedText = context.isLightTheme
        ? context.brand.mutedText.withValues(alpha: 0.7)
        : context.colors.onSurface.withValues(alpha: 0.55);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 280,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.showUnitLabels) ...<Widget>[
                  Row(
                    children: <Widget>[
                      _UnitLabel(text: l10n.hours),
                      const SizedBox(width: 14),
                      _UnitLabel(text: l10n.minutes),
                      const SizedBox(width: 14),
                      _UnitLabel(text: l10n.seconds),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _openDurationInputDialog,
                  child: SizedBox(
                    height: 168,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _WheelColumn(
                          key: const ValueKey<String>('wheel-hours'),
                          controller: _hoursController,
                          count: 24,
                          selectedValue: _hours,
                          primaryText: primaryText,
                          mutedText: mutedText,
                          onSelectedItemChanged: (int value) =>
                              _emitCurrent(h: value),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            ':',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: primaryText,
                            ),
                          ),
                        ),
                        _WheelColumn(
                          key: const ValueKey<String>('wheel-minutes'),
                          controller: _minutesController,
                          count: 60,
                          selectedValue: _minutes,
                          primaryText: primaryText,
                          mutedText: mutedText,
                          onSelectedItemChanged: (int value) =>
                              _emitCurrent(m: value),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            ':',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: primaryText,
                            ),
                          ),
                        ),
                        _WheelColumn(
                          key: const ValueKey<String>('wheel-seconds'),
                          controller: _secondsController,
                          count: 60,
                          selectedValue: _seconds,
                          primaryText: primaryText,
                          mutedText: mutedText,
                          onSelectedItemChanged: (int value) =>
                              _emitCurrent(s: value),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          key: const ValueKey<String>('timer-edit-duration-btn'),
          onPressed: _openDurationInputDialog,
          icon: const Icon(Icons.keyboard_alt_outlined, size: 16),
          label: Text(l10n.tapToEditTime),
          style: TextButton.styleFrom(
            foregroundColor: mutedText,
            textStyle: context.typo.captionBold,
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: TimerWheelPicker.presetMinutes.map((int mins) {
              final int presetSeconds = mins * 60;
              final bool isSelected = widget.totalSeconds == presetSeconds;
              final String label = '00:${mins.toString().padLeft(2, '0')}:00';
              return _PresetChip(
                label: label,
                selected: isSelected,
                onTap: () => widget.onChanged(presetSeconds),
              );
            }).toList(growable: false),
          ),
        ),
      ],
    );
  }
}

class _UnitLabel extends StatelessWidget {
  const _UnitLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.typo.captionBold.copyWith(
          color: context.isLightTheme
              ? context.brand.mutedText
              : context.colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _WheelColumn extends StatelessWidget {
  const _WheelColumn({
    super.key,
    required this.controller,
    required this.count,
    required this.selectedValue,
    required this.primaryText,
    required this.mutedText,
    required this.onSelectedItemChanged,
  });

  final FixedExtentScrollController controller;
  final int count;
  final int selectedValue;
  final Color primaryText;
  final Color mutedText;
  final ValueChanged<int> onSelectedItemChanged;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: CupertinoPicker.builder(
        scrollController: controller,
        itemExtent: 54,
        diameterRatio: 1.4,
        squeeze: 1.0,
        selectionOverlay: const SizedBox.shrink(),
        onSelectedItemChanged: onSelectedItemChanged,
        childCount: count,
        itemBuilder: (BuildContext context, int index) {
          final bool isSelected = index == selectedValue;
          return Center(
            child: Text(
              index.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: isSelected ? 38 : 22,
                fontWeight: FontWeight.w800,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                color: isSelected ? primaryText : mutedText,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = context.isLightTheme;
    final Color bg = selected
        ? (isLight ? context.brand.primaryAction : const Color(0xFF6B9485))
        : (isLight ? context.colors.surface : const Color(0xFF31443A));
    final Color fg = selected
        ? Colors.white
        : (isLight ? context.brand.headlineText : Colors.white.withValues(alpha: 0.9));
    final Color border = selected
        ? Colors.transparent
        : (isLight
            ? context.colors.outlineVariant.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.12));

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.md,
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: context.radius.md,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: context.typo.captionBold.copyWith(
              color: fg,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _DurationInputDialog extends StatefulWidget {
  const _DurationInputDialog({
    required this.initialHours,
    required this.initialMinutes,
    required this.initialSeconds,
  });

  final int initialHours;
  final int initialMinutes;
  final int initialSeconds;

  @override
  State<_DurationInputDialog> createState() => _DurationInputDialogState();
}

class _DurationInputDialogState extends State<_DurationInputDialog> {
  late final TextEditingController _hoursCtrl = TextEditingController(
    text: widget.initialHours.toString().padLeft(2, '0'),
  );
  late final TextEditingController _minutesCtrl = TextEditingController(
    text: widget.initialMinutes.toString().padLeft(2, '0'),
  );
  late final TextEditingController _secondsCtrl = TextEditingController(
    text: widget.initialSeconds.toString().padLeft(2, '0'),
  );

  final FocusNode _hoursFocus = FocusNode();
  final FocusNode _minutesFocus = FocusNode();
  final FocusNode _secondsFocus = FocusNode();

  @override
  void dispose() {
    _hoursCtrl.dispose();
    _minutesCtrl.dispose();
    _secondsCtrl.dispose();
    _hoursFocus.dispose();
    _minutesFocus.dispose();
    _secondsFocus.dispose();
    super.dispose();
  }

  void _confirm() {
    final int h = (int.tryParse(_hoursCtrl.text) ?? 0).clamp(0, 23);
    final int m = (int.tryParse(_minutesCtrl.text) ?? 0).clamp(0, 59);
    final int s = (int.tryParse(_secondsCtrl.text) ?? 0).clamp(0, 59);
    Navigator.of(context).pop(h * 3600 + m * 60 + s);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: context.radius.xl),
      title: Text(
        l10n.enterDuration,
        textAlign: TextAlign.center,
        style: context.typo.title1Bold.copyWith(
          color: context.isLightTheme
              ? context.brand.headlineText
              : context.colors.onSurface,
        ),
      ),
      content: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _TimeNumberField(
              fieldKey: const ValueKey<String>('duration-input-hours'),
              controller: _hoursCtrl,
              focusNode: _hoursFocus,
              label: l10n.hours,
              onTwoDigits: () => _minutesFocus.requestFocus(),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                ':',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
            _TimeNumberField(
              fieldKey: const ValueKey<String>('duration-input-minutes'),
              controller: _minutesCtrl,
              focusNode: _minutesFocus,
              label: l10n.minutes,
              onTwoDigits: () => _secondsFocus.requestFocus(),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                ':',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
            _TimeNumberField(
              fieldKey: const ValueKey<String>('duration-input-seconds'),
              controller: _secondsCtrl,
              focusNode: _secondsFocus,
              label: l10n.seconds,
              onSubmitted: _confirm,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('duration-input-confirm-btn'),
          onPressed: _confirm,
          style: FilledButton.styleFrom(
            backgroundColor: context.brand.primaryAction,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.setLabel),
        ),
      ],
    );
  }
}

class _TimeNumberField extends StatelessWidget {
  const _TimeNumberField({
    required this.fieldKey,
    required this.controller,
    required this.focusNode,
    required this.label,
    this.onTwoDigits,
    this.onSubmitted,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final VoidCallback? onTwoDigits;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            key: fieldKey,
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 2,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: context.radius.md,
              ),
            ),
            onChanged: (String value) {
              if (value.length == 2) onTwoDigits?.call();
            },
            onSubmitted: (_) => onSubmitted?.call(),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: context.typo.captionBold.copyWith(
              color: context.brand.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
