import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../themes/app_theme.dart';
import 'three_d_container.dart';

class ThreeDDatePicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool isRetro;
  final ThemeProvider themeProvider;

  const ThreeDDatePicker({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.isRetro,
    required this.themeProvider,
  });

  @override
  State<ThreeDDatePicker> createState() => _ThreeDDatePickerState();

  // Helper static function to show the dialog
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required bool isRetro,
    required ThemeProvider themeProvider,
  }) {
    return showDialog<DateTime>(
      context: context,
      builder: (context) => ThreeDDatePicker(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        isRetro: isRetro,
        themeProvider: themeProvider,
      ),
    );
  }
}

class _ThreeDDatePickerState extends State<ThreeDDatePicker> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(widget.initialDate.year, widget.initialDate.month, widget.initialDate.day);
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  void _prevMonth() {
    setState(() {
      int prevMonth = _displayedMonth.month - 1;
      int year = _displayedMonth.year;
      if (prevMonth == 0) {
        prevMonth = 12;
        year -= 1;
      }
      final newMonth = DateTime(year, prevMonth, 1);
      if (newMonth.isAfter(widget.firstDate) || newMonth.year == widget.firstDate.year && newMonth.month == widget.firstDate.month) {
        _displayedMonth = newMonth;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      int nextMonth = _displayedMonth.month + 1;
      int year = _displayedMonth.year;
      if (nextMonth == 13) {
        nextMonth = 1;
        year += 1;
      }
      final newMonth = DateTime(year, nextMonth, 1);
      if (newMonth.isBefore(widget.lastDate) || newMonth.year == widget.lastDate.year && newMonth.month == widget.lastDate.month) {
        _displayedMonth = newMonth;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = widget.themeProvider;
    final isRetro = widget.isRetro;

    final firstDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    // Sunday is index 0 in our week row. Dart's weekday returns 1 for Monday to 7 for Sunday.
    final firstDayOfWeek = firstDayOfMonth.weekday % 7; 
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;

    final monthLabel = DateFormat('MMMM yyyy').format(_displayedMonth);
    final weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ThreeDContainer(
        isRetro: isRetro,
        width: 340,
        borderRadius: 16.0,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Selected Date Display
            _buildSelectionHeader(themeProvider, isRetro),
            const SizedBox(height: 16),

            // Month Selector Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  borderRadius: 6.0,
                  onTap: _prevMonth,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(Icons.chevron_left, color: themeProvider.textPrimary, size: 18),
                  ),
                ),
                Text(
                  monthLabel,
                  style: TextStyle(
                    color: themeProvider.accentColor,
                    fontWeight: FontWeight.bold,
                    fontFamily: isRetro ? 'Courier' : null,
                    fontSize: 14,
                  ),
                ),
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  borderRadius: 6.0,
                  onTap: _nextMonth,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(Icons.chevron_right, color: themeProvider.textPrimary, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Weekdays Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weekDays.map<Widget>((day) {
                return SizedBox(
                  width: 36,
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        color: themeProvider.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        fontFamily: isRetro ? 'Courier' : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            // Days Calendar Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: firstDayOfWeek + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                if (index < firstDayOfWeek) {
                  return const SizedBox.shrink(); // empty cell
                }

                final dayNumber = index - firstDayOfWeek + 1;
                final cellDate = DateTime(_displayedMonth.year, _displayedMonth.month, dayNumber);
                final isSelected = cellDate.year == _selectedDate.year &&
                    cellDate.month == _selectedDate.month &&
                    cellDate.day == _selectedDate.day;

                final isToday = cellDate.year == DateTime.now().year &&
                    cellDate.month == DateTime.now().month &&
                    cellDate.day == DateTime.now().day;

                // Disable if outside range
                final isDisabled = cellDate.isBefore(widget.firstDate) || cellDate.isAfter(widget.lastDate);

                return Opacity(
                  opacity: isDisabled ? 0.3 : 1.0,
                  child: ThreeDContainer(
                    isRetro: isRetro,
                    isClickable: !isDisabled,
                    borderRadius: 6.0,
                    surfaceColor: isSelected
                        ? themeProvider.highlightBg
                        : (isToday ? themeProvider.bgSecondary : themeProvider.bgSurface),
                    onTap: isDisabled
                        ? null
                        : () {
                            setState(() {
                              _selectedDate = cellDate;
                            });
                          },
                    child: Center(
                      child: Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: isSelected
                              ? themeProvider.highlightText
                              : (isToday ? themeProvider.accentColor : themeProvider.textPrimary),
                          fontWeight: (isSelected || isToday) ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                          fontFamily: isRetro ? 'Courier' : null,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Actions (Cancel / OK)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  borderRadius: 8.0,
                  onTap: () => Navigator.pop(context, null),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: themeProvider.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        fontFamily: isRetro ? 'Courier' : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ThreeDContainer(
                  isRetro: isRetro,
                  isClickable: true,
                  borderRadius: 8.0,
                  surfaceColor: isRetro ? null : themeProvider.accentColor,
                  onTap: () => Navigator.pop(context, _selectedDate),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        color: isRetro ? themeProvider.textPrimary : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        fontFamily: isRetro ? 'Courier' : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionHeader(ThemeProvider themeProvider, bool isRetro) {
    final dayName = DateFormat('EE, MMM d').format(_selectedDate);
    final year = DateFormat('yyyy').format(_selectedDate);

    return ThreeDContainer(
      isRetro: isRetro,
      borderRadius: 12.0,
      surfaceColor: isRetro ? const Color(0xFF003311) : themeProvider.bgSecondary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            year,
            style: TextStyle(
              color: themeProvider.textSecondary,
              fontSize: 12,
              fontFamily: isRetro ? 'Courier' : null,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dayName,
            style: TextStyle(
              color: themeProvider.textPrimary,
              fontSize: 22,
              fontFamily: isRetro ? 'Courier' : null,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
