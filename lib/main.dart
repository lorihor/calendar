import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:table_calendar/table_calendar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru_RU', null);
  runApp(const CalendarApp());
}

class Event {
  final String id;
  final String title;
  final DateTime date;

  Event({required this.id, required this.title, required this.date});
}

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Календарь',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru', 'RU'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ru', 'RU')],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff455a64),
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xff263238),
          elevation: 0,
        ),
      ),
      home: const CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final Map<DateTime, List<Event>> _events = {};
  int _nextId = 0;

  static const _months = [
    'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
    'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь',
  ];

  DateTime _dayKey(DateTime day) => DateTime(day.year, day.month, day.day);

  List<Event> _getEventsForDay(DateTime day) => _events[_dayKey(day)] ?? [];

  void _addEvent(String title) {
    final key = _dayKey(_selectedDay);
    setState(() {
      (_events[key] ??= []).add(Event(
        id: '${_nextId++}',
        title: title,
        date: key,
      ));
    });
  }

  void _deleteEvent(Event event) {
    setState(() {
      final key = _dayKey(event.date);
      _events[key]?.removeWhere((item) => item.id == event.id);
      if (_events[key]?.isEmpty ?? false) _events.remove(key);
    });
  }

  Future<void> _showAddEventDialog() async {
    var title = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новое мероприятие'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Название'),
          onChanged: (value) => title = value,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) Navigator.pop(context, value.trim());
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              if (title.trim().isNotEmpty) Navigator.pop(context, title.trim());
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
    if (mounted && result != null) _addEvent(result);
  }

  void _selectMonth(int month) {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, month, 1);
      _selectedDay = _focusedDay;
    });
  }

  Future<void> _showMonthPicker() async {
    final month = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Выберите месяц'),
        children: [
          for (var i = 0; i < _months.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, i + 1),
              child: Text(_months[i]),
            ),
        ],
      ),
    );
    if (mounted && month != null) _selectMonth(month);
  }

  Future<void> _showYearPicker() async {
    var input = _focusedDay.year.toString();
    final year = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Введите год'),
        content: TextFormField(
          initialValue: input,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Год от 1900 до 2100'),
          onChanged: (value) => input = value,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              final value = int.tryParse(input.trim());
              if (value != null && value >= 1900 && value <= 2100) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Выбрать'),
          ),
        ],
      ),
    );
    if (!mounted || year == null) return;
    setState(() {
      _focusedDay = DateTime(year, _focusedDay.month, 1);
      _selectedDay = _focusedDay;
    });
  }

  void _moveMonth(int offset) {
    final next = DateTime(_focusedDay.year, _focusedDay.month + offset, 1);
    if (next.year < 1900 || next.year > 2100) return;
    setState(() {
      _focusedDay = next;
      _selectedDay = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final events = _getEventsForDay(_selectedDay);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь'),
        actions: [
          TextButton(
            onPressed: () {
              final now = DateTime.now();
              setState(() {
                _focusedDay = now;
                _selectedDay = now;
              });
            },
            child: const Text('Сегодня'),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Предыдущий месяц',
                        onPressed: _focusedDay.year == 1900 && _focusedDay.month == 1
                            ? null : () => _moveMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Flexible(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            TextButton(
                              onPressed: _showMonthPicker,
                              child: Text(_months[_focusedDay.month - 1]),
                            ),
                            TextButton(
                              onPressed: _showYearPicker,
                              child: Text('${_focusedDay.year}'),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Следующий месяц',
                        onPressed: _focusedDay.year == 2100 && _focusedDay.month == 12
                            ? null : () => _moveMonth(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
                TableCalendar<Event>(
                  locale: 'ru_RU',
                  firstDay: DateTime.utc(1900, 1, 1),
                  lastDay: DateTime.utc(2100, 12, 31),
                  focusedDay: _focusedDay,
                  headerVisible: false,
                  calendarFormat: CalendarFormat.month,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  eventLoader: _getEventsForDay,
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay = selected;
                      _focusedDay = focused;
                    });
                  },
                  onPageChanged: (focused) {
                    setState(() => _focusedDay = focused);
                  },
                  calendarStyle: CalendarStyle(
                    outsideDaysVisible: false,
                    selectedDecoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: TextStyle(color: theme.colorScheme.onPrimaryContainer),
                    markerDecoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Мероприятия на ${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (events.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Нет мероприятий'),
              ),
            )
          else
            SliverList.builder(
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return ListTile(
                  title: Text(event.title),
                  trailing: IconButton(
                    tooltip: 'Удалить мероприятие',
                    onPressed: () => _deleteEvent(event),
                    icon: const Icon(Icons.delete_outline),
                  ),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Добавить мероприятие',
        onPressed: _showAddEventDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
