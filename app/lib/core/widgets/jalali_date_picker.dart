import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

const List<String> _monthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

const List<String> _weekDays = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

/// A small Jalali (Persian) calendar picker.
///
/// We use it instead of `persian_datetime_picker`, whose current release does
/// not compile against the Flutter SDK used by this project.
Future<Jalali?> showJalaliDatePicker(
  BuildContext context, {
  required Jalali initialDate,
  Jalali? firstDate,
  Jalali? lastDate,
}) {
  return showDialog<Jalali>(
    context: context,
    builder: (_) => _JalaliDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    ),
  );
}

int _dateKey(Jalali date) => date.year * 10000 + date.month * 100 + date.day;

class _JalaliDatePickerDialog extends StatefulWidget {
  const _JalaliDatePickerDialog({
    required this.initialDate,
    this.firstDate,
    this.lastDate,
  });

  final Jalali initialDate;
  final Jalali? firstDate;
  final Jalali? lastDate;

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late int _year;
  late int _month;
  late Jalali _selected;

  int get _minYear => widget.firstDate?.year ?? 1390;
  int get _maxYear => widget.lastDate?.year ?? 1450;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _year = widget.initialDate.year;
    _month = widget.initialDate.month;
  }

  bool _isWithinBounds(int year, int month, int day) {
    final key = year * 10000 + month * 100 + day;
    final first = widget.firstDate;
    final last = widget.lastDate;
    if (first != null && key < _dateKey(first)) return false;
    if (last != null && key > _dateKey(last)) return false;
    return true;
  }

  int get _daysInMonth {
    final Jalali next;
    if (_month == 12) {
      next = Jalali(_year + 1, 1, 1);
    } else {
      next = Jalali(_year, _month + 1, 1);
    }
    final difference = next.toDateTime().difference(
          Jalali(_year, _month, 1).toDateTime(),
        );
    return (difference.inHours / 24).round();
  }

  int get _leadingBlanks {
    // Persian weeks start on Saturday. DateTime.weekday is 1 (Monday) .. 7.
    final weekday = Jalali(_year, _month, 1).toDateTime().weekday;
    return (weekday + 1) % 7;
  }

  void _changeMonth(int delta) {
    var month = _month + delta;
    var year = _year;
    if (month > 12) {
      month = 1;
      year++;
    } else if (month < 1) {
      month = 12;
      year--;
    }
    if (year < _minYear || year > _maxYear) return;
    setState(() {
      _year = year;
      _month = month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = Jalali.now();
    final cells = <Widget>[];

    for (var i = 0; i < _leadingBlanks; i++) {
      cells.add(const SizedBox.shrink());
    }

    for (var day = 1; day <= _daysInMonth; day++) {
      final enabled = _isWithinBounds(_year, _month, day);
      final isSelected = _selected.year == _year &&
          _selected.month == _month &&
          _selected.day == day;
      final isToday =
          today.year == _year && today.month == _month && today.day == day;

      cells.add(
        Padding(
          padding: const EdgeInsets.all(2),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: enabled
                ? () {
                    final picked = Jalali(_year, _month, day);
                    Navigator.of(context).pop(picked);
                  }
                : null,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.teal
                    : (isToday ? Colors.teal.shade50 : null),
                borderRadius: BorderRadius.circular(8),
                border: isToday && !isSelected
                    ? Border.all(color: Colors.teal.shade200)
                    : null,
              ),
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: !enabled
                      ? Colors.grey.shade300
                      : (isSelected ? Colors.white : Colors.black87),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 380,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_month, color: Colors.teal),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'انتخاب تاریخ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  DropdownButton<int>(
                    value: _month,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (var month = 1; month <= 12; month++)
                        DropdownMenuItem(
                          value: month,
                          child: Text(_monthNames[month - 1]),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _month = value);
                    },
                  ),
                  DropdownButton<int>(
                    value: _year.clamp(_minYear, _maxYear),
                    underline: const SizedBox.shrink(),
                    items: [
                      for (var year = _minYear; year <= _maxYear; year++)
                        DropdownMenuItem(value: year, child: Text('$year')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _year = value);
                    },
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final day in _weekDays)
                    Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.1,
                children: cells,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _isWithinBounds(
                      today.year,
                      today.month,
                      today.day,
                    )
                        ? () => Navigator.of(context).pop(today)
                        : null,
                    icon: const Icon(Icons.today, size: 18),
                    label: const Text('امروز'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('انصراف'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
