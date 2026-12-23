import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';
import 'package:tdb_shuttle_mobile/core/utils/date_time_util.dart';
import 'package:tdb_shuttle_mobile/l10n/generated/app_localizations.dart';

/// Date-range restriction presets for [showCommonDatePicker].
enum DateRestrictionMode { none, pastAndToday, futureAndToday, todayOnly }

/// PaperBala instant-select compact calendar dialog (no OK/Cancel button required).
/// Tapping any enabled day cell immediately pops and returns the selected [DateTime].
Future<DateTime?> showCommonDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  DateRestrictionMode restrictionMode = DateRestrictionMode.none,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  var minDate = firstDate ?? DateTime(2000);
  var maxDate = lastDate ?? DateTime(now.year + 5);

  switch (restrictionMode) {
    case DateRestrictionMode.pastAndToday:
      maxDate = today;
    case DateRestrictionMode.futureAndToday:
      minDate = today;
    case DateRestrictionMode.todayOnly:
      minDate = today;
      maxDate = today;
    case DateRestrictionMode.none:
      break;
  }

  if (minDate.isAfter(maxDate)) {
    maxDate = minDate;
  }

  var initial = initialDate ?? today;
  if (initial.isBefore(minDate)) {
    initial = minDate;
  }
  if (initial.isAfter(maxDate)) {
    initial = maxDate;
  }

  return showDialog<DateTime>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder:
        (_) => _InstantCalendarDialog(
          initialDate: initial,
          minDate: minDate,
          maxDate: maxDate,
        ),
  );
}

/// Compact accessible date picker tile backed by [showCommonDatePicker].
class AppDatePicker extends StatelessWidget {
  const AppDatePicker({
    required this.label,
    required this.onDateSelected,
    super.key,
    this.selectedDate,
    this.firstDate,
    this.lastDate,
    this.restrictionMode = DateRestrictionMode.none,
    this.errorText,
  });

  final String label;
  final DateTime? selectedDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateRestrictionMode restrictionMode;
  final ValueChanged<DateTime?> onDateSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text =
        selectedDate != null
            ? DateTimeUtil.formatShort(selectedDate!, locale: locale)
            : '';
    final semanticLabel = text.isEmpty ? label : '$label, $text';

    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
      child: Semantics(
        button: true,
        label: semanticLabel,
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          onTap: () async {
            final picked = await showCommonDatePicker(
              context,
              initialDate: selectedDate,
              firstDate: firstDate,
              lastDate: lastDate,
              restrictionMode: restrictionMode,
            );
            if (picked != null) {
              onDateSelected(picked);
            }
          },
          child: InputDecorator(
            isEmpty: text.isEmpty,
            decoration: InputDecoration(
              labelText: label,
              errorText: errorText,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
            ),
            child: Text(
              text.isEmpty ? '-' : text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

class _InstantCalendarDialog extends StatefulWidget {
  const _InstantCalendarDialog({
    required this.initialDate,
    required this.minDate,
    required this.maxDate,
  });

  final DateTime initialDate;
  final DateTime minDate;
  final DateTime maxDate;

  @override
  State<_InstantCalendarDialog> createState() => _InstantCalendarDialogState();
}

class _InstantCalendarDialogState extends State<_InstantCalendarDialog> {
  late DateTime _viewMonth;
  late DateTime _selectedDate;
  bool _isMonthYearMode = false;
  late int _pickerYear;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _viewMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
    _pickerYear = _viewMonth.year;
  }

  bool get _canGoPrevMonth {
    final target = DateTime(_viewMonth.year, _viewMonth.month - 1);
    final minMonth = DateTime(widget.minDate.year, widget.minDate.month);
    return !target.isBefore(minMonth);
  }

  bool get _canGoNextMonth {
    final target = DateTime(_viewMonth.year, _viewMonth.month + 1);
    final maxMonth = DateTime(widget.maxDate.year, widget.maxDate.month);
    return !target.isAfter(maxMonth);
  }

  void _prevMonth() {
    if (!_canGoPrevMonth) {
      return;
    }
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
      _pickerYear = _viewMonth.year;
    });
  }

  void _nextMonth() {
    if (!_canGoNextMonth) {
      return;
    }
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1);
      _pickerYear = _viewMonth.year;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final l10n = AppLocalizations.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton(
                  tooltip: l10n.previousMonth,
                  icon: const Icon(Icons.chevron_left_rounded, size: 22),
                  onPressed: _canGoPrevMonth ? _prevMonth : null,
                ),
                Semantics(
                  button: true,
                  label: l10n.chooseMonthYear,
                  child: InkWell(
                    onTap:
                        () => setState(() {
                          _isMonthYearMode = !_isMonthYearMode;
                          _pickerYear = _viewMonth.year;
                        }),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            DateFormat('MMMM yyyy', locale).format(_viewMonth),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color:
                                  isDark
                                      ? Colors.white
                                      : const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isMonthYearMode
                                ? Icons.arrow_drop_up_rounded
                                : Icons.arrow_drop_down_rounded,
                            size: 18,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.nextMonth,
                  icon: const Icon(Icons.chevron_right_rounded, size: 22),
                  onPressed: _canGoNextMonth ? _nextMonth : null,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_isMonthYearMode)
              _buildMonthYearGrid(context, isDark, primaryColor, locale)
            else
              _buildCalendarDaysGrid(context, isDark, primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarDaysGrid(
    BuildContext context,
    bool isDark,
    Color primaryColor,
  ) {
    final firstDayWeekday =
        DateTime(_viewMonth.year, _viewMonth.month).weekday % 7;
    final daysInMonth = DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final totalCells = firstDayWeekday + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    const weekdays = <String>['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final now = DateTime.now();
    final isCurrentMonth =
        now.year == _viewMonth.year && now.month == _viewMonth.month;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children:
              weekdays
                  .map(
                    (w) => SizedBox(
                      width: 32,
                      child: Text(
                        w,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              isDark
                                  ? Colors.grey.shade400
                                  : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  )
                  .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rowCount * 7,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 2,
            mainAxisExtent: DesignTokens.minTapTarget,
          ),
          itemBuilder: (ctx, index) {
            if (index < firstDayWeekday || index >= totalCells) {
              return const SizedBox.shrink();
            }

            final dayNumber = index - firstDayWeekday + 1;
            final cellDate = DateTime(
              _viewMonth.year,
              _viewMonth.month,
              dayNumber,
            );
            final isSelected =
                _selectedDate.year == cellDate.year &&
                _selectedDate.month == cellDate.month &&
                _selectedDate.day == cellDate.day;
            final isToday = isCurrentMonth && now.day == dayNumber;

            final minCompare = DateTime(
              widget.minDate.year,
              widget.minDate.month,
              widget.minDate.day,
            );
            final maxCompare = DateTime(
              widget.maxDate.year,
              widget.maxDate.month,
              widget.maxDate.day,
            );
            final isDisabled =
                cellDate.isBefore(minCompare) || cellDate.isAfter(maxCompare);

            return Semantics(
              button: !isDisabled,
              selected: isSelected,
              label: DateFormat.yMMMMEEEEd(
                Localizations.localeOf(ctx).toLanguageTag(),
              ).format(cellDate),
              child: InkWell(
                key: ValueKey<String>(
                  'calendar_day_${cellDate.year}_${cellDate.month}_$dayNumber',
                ),
                onTap:
                    isDisabled ? null : () => Navigator.pop(context, cellDate),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? primaryColor : Colors.transparent,
                    border:
                        (!isSelected && isToday)
                            ? Border.all(
                              color: primaryColor.withValues(alpha: 0.5),
                              width: 1.2,
                            )
                            : null,
                  ),
                  child: Text(
                    '$dayNumber',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          (isSelected || isToday)
                              ? FontWeight.bold
                              : FontWeight.w500,
                      color:
                          isDisabled
                              ? (isDark
                                  ? Colors.grey.shade700
                                  : const Color(0xFFCBD5E1))
                              : isSelected
                              ? (isDark
                                  ? const Color(0xFF0E1A3D)
                                  : Colors.white)
                              : (isDark
                                  ? Colors.white
                                  : const Color(0xFF334155)),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMonthYearGrid(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    String locale,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              IconButton(
                tooltip: AppLocalizations.of(context).previousYear,
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                onPressed:
                    _pickerYear > widget.minDate.year
                        ? () => setState(() => _pickerYear--)
                        : null,
              ),
              Text(
                '$_pickerYear',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context).nextYear,
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                onPressed:
                    _pickerYear < widget.maxDate.year
                        ? () => setState(() => _pickerYear++)
                        : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.2,
          ),
          itemBuilder: (context, index) {
            final month = index + 1;
            final isCurrentView =
                _viewMonth.year == _pickerYear && _viewMonth.month == month;
            final cellMonth = DateTime(_pickerYear, month);
            final minMonth = DateTime(
              widget.minDate.year,
              widget.minDate.month,
            );
            final maxMonth = DateTime(
              widget.maxDate.year,
              widget.maxDate.month,
            );
            final isDisabled =
                cellMonth.isBefore(minMonth) || cellMonth.isAfter(maxMonth);

            return InkWell(
              onTap:
                  isDisabled
                      ? null
                      : () => setState(() {
                        _viewMonth = DateTime(_pickerYear, month);
                        _isMonthYearMode = false;
                      }),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isCurrentView
                          ? primaryColor
                          : (isDark
                              ? const Color(0xFF334155)
                              : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  DateFormat(
                    'MMM',
                    locale,
                  ).format(DateTime(_pickerYear, month)),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        isCurrentView ? FontWeight.bold : FontWeight.w600,
                    color:
                        isDisabled
                            ? (isDark
                                ? Colors.grey.shade700
                                : const Color(0xFFCBD5E1))
                            : isCurrentView
                            ? (isDark ? const Color(0xFF0E1A3D) : Colors.white)
                            : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
