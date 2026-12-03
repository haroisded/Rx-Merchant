import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../db/singles.dart';
import '../numbers/format.dart';
import '../numbers/formats.dart';

/// A date picked with `showDatePicker`, stored as `YYYY-MM-DD` and shown in
/// the Date Format. With [withTime] it also asks for the time and stores
/// `YYYY-MM-DD HH:MM:SS` (00-overview 6.4). An optional field can be cleared.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.formats,
    required this.onChanged,
    this.withTime = false,
    this.mandatory = false,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final Formats formats;
  final ValueChanged<String?> onChanged;
  final bool withTime;
  final bool mandatory;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final current = value == null ? DateTime.now() : DateTime.parse(value!);
    final day = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: systemDates(formats),
    );
    if (day == null || !context.mounted) return;
    if (!withTime) return onChanged(toStorage(day).substring(0, 10));
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;
    onChanged(
      toStorage(DateTime(day.year, day.month, day.day, time.hour, time.minute)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = value;
    final shown = v == null
        ? null
        : withTime
        ? '${formats.date(DateTime.parse(v))} ${formats.time(DateTime.parse(v))}'
        : formats.date(DateTime.parse(v));
    return InkWell(
      onTap: enabled ? () => _pick(context) : null,
      child: InputDecorator(
        isEmpty: v == null,
        decoration: InputDecoration(
          labelText: mandatory ? '$label *' : label,
          enabled: enabled,
          suffixIcon: v != null && !mandatory && enabled
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  onPressed: () => onChanged(null),
                )
              : const Icon(Icons.calendar_today_rounded),
        ),
        child: shown == null ? null : Text(shown),
      ),
    );
  }
}

/// The `builder` of every date and date range picker: typed dates, the week
/// and the error for a date that cannot be read follow System Settings, as
/// ERPNext's date picker does, not the app's English (US) locale (bug
/// reports 7 #5, 9 #3). Its error keeps to one line: the range dialog has a
/// fixed height, so a second line overflowed it (bug report 10 #1).
TransitionBuilder systemDates(Formats formats) => (context, child) {
  final theme = Theme.of(context);
  return Theme(
    data: theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        errorMaxLines: 1,
      ),
    ),
    child: Localizations.override(
      context: context,
      delegates: [
        _SystemDates(formats.system, AppLocalizations.of(context).invalidDate),
      ],
      child: child,
    ),
  );
};

/// The date picker's English texts with the System Settings Date Format and
/// First Day of the Week (Monday when not a weekday name).
class _SystemDates extends LocalizationsDelegate<MaterialLocalizations> {
  const _SystemDates(this.system, this.invalidDate);

  final SystemSettings system;
  final String invalidDate;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(_SystemDateTexts(system, invalidDate));

  @override
  bool shouldReload(_SystemDates old) => false;
}

class _SystemDateTexts extends DefaultMaterialLocalizations {
  const _SystemDateTexts(this.system, this.invalidDate);

  final SystemSettings system;
  final String invalidDate;

  /// Replaces "Invalid format.", which also showed for 31.02 (bug report 9
  /// #3): the picker cannot tell a wrong format from an impossible date.
  /// Short, without the format (the field's hint shows it), so it fits one
  /// line in the range dialog's half-width field (bug report 10 #1).
  @override
  String get invalidDateFormatLabel => invalidDate;

  @override
  int get firstDayOfWeekIndex => switch (const [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ].indexOf(system.firstDayOfWeek)) {
    -1 => 1,
    final i => i,
  };

  @override
  String formatCompactDate(DateTime date) =>
      formatDate(date, system.dateFormat);

  @override
  DateTime? parseCompactDate(String? input) =>
      input == null ? null : parseDate(input, system.dateFormat);

  @override
  String get dateHelpText => system.dateFormat;
}
