import 'package:ermp/core/brand.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design_system/enterprise_tokens.dart';

class OutlookCalendar extends StatefulWidget {
  const OutlookCalendar({super.key});

  @override
  State<OutlookCalendar> createState() => _OutlookCalendarState();
}

class _OutlookCalendarState extends State<OutlookCalendar> {
  DateTime _currentDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: t.surfaceBase,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.borderSubtle),
      ),
      child: Column(
        children: [
          _buildHeader(context, t),
          const Divider(height: 1),
          Expanded(child: _buildGrid(context, t)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, EnterpriseTokens t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() {
                  _currentDate = _currentDate.subtract(const Duration(days: 7));
                }),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() {
                  _currentDate = _currentDate.add(const Duration(days: 7));
                }),
              ),
              const SizedBox(width: 16),
              Text(
                DateFormat('MMMM yyyy').format(_currentDate),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Day', label: Text('Day')),
              ButtonSegment(value: 'Week', label: Text('Week')),
            ],
            selected: const {'Week'},
            onSelectionChanged: (_) {},
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, EnterpriseTokens t) {
    // Generate dates for the week (Mon-Sun)
    final startOfWeek = _currentDate.subtract(Duration(days: _currentDate.weekday - 1));
    final dates = List.generate(7, (i) => startOfWeek.add(Duration(days: i)));

    return Row(
      children: [
        // Time column
        SizedBox(
          width: 60,
          child: ListView.builder(
            itemCount: 24,
            itemBuilder: (context, index) {
              return SizedBox(
                height: 60,
                child: Center(
                  child: Text(
                    '${index.toString().padLeft(2, '0')}:00',
                    style: TextStyle(color: t.textSecondary, fontSize: 12),
                  ),
                ),
              );
            },
          ),
        ),
        const VerticalDivider(width: 1),
        // Day columns
        Expanded(
          child: Row(
            children: dates.map((date) {
              final isToday = date.day == DateTime.now().day &&
                  date.month == DateTime.now().month &&
                  date.year == DateTime.now().year;

              return Expanded(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isToday ? Brand.teal.withValues(alpha: 0.05) : null,
                        border: Border(
                          bottom: BorderSide(color: t.borderSubtle),
                          right: BorderSide(color: t.borderSubtle),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('EEE').format(date).toUpperCase(),
                            style: TextStyle(
                              color: isToday ? Brand.teal : t.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isToday ? Brand.teal : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${date.day}',
                              style: TextStyle(
                                color: isToday ? Colors.white : t.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: t.borderSubtle),
                          ),
                        ),
                        child: Stack(
                          children: [
                            // Grid lines
                            ...List.generate(
                              24,
                              (i) => Positioned(
                                top: i * 60.0,
                                left: 0,
                                right: 0,
                                child: const Divider(height: 1),
                              ),
                            ),
                            // Mock Events
                            if (isToday) ...[
                              _buildEvent(t, 'Interview: Ahmed', 10, 11, Colors.blue),
                              _buildEvent(t, 'Team Sync', 14, 15, Colors.orange),
                            ],
                            if (date.weekday == 3) ...[
                              _buildEvent(t, 'Interview: Sara', 11, 12.5, Colors.blue),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildEvent(EnterpriseTokens t, String title, double startHour, double endHour, MaterialColor color) {
    return Positioned(
      top: startHour * 60.0,
      height: (endHour - startHour) * 60.0,
      left: 4,
      right: 4,
      child: Container(
        margin: const EdgeInsets.only(top: 2, bottom: 2),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.shade100,
          borderRadius: BorderRadius.circular(4),
          border: Border(left: BorderSide(color: color.shade700, width: 4)),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: color.shade900,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
