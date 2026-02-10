import 'package:flutter/material.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime now = DateTime.now();
  late DateTime selectedMonth;

  @override
  void initState() {
    super.initState();
    selectedMonth = DateTime(now.year, now.month);
  }


  int daysInMonth(DateTime date) {
    final nextMonth =
        (date.month < 12) ? DateTime(date.year, date.month + 1) : DateTime(date.year + 1, 1);
    return nextMonth.subtract(const Duration(days: 1)).day;
  }

  int firstWeekdayOffset(DateTime date) {
    final first = DateTime(date.year, date.month, 1);
    return first.weekday % 7; // неделя начиналась с понедельника
  }

  bool isToday(DateTime day) {
    return day.year == now.year &&
        day.month == now.month &&
        day.day == now.day;
  }

  bool isCurrentMonth() {
    return selectedMonth.year == now.year &&
        selectedMonth.month == now.month;
  }

  Widget buildButton(IconData icon, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[800],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(12),
      ),
      onPressed: onTap,
      child: Icon(icon),
    );
  }

  // дни

  List<Widget> buildCalendarDays() {
    final totalDays = daysInMonth(selectedMonth);
    final offset = firstWeekdayOffset(selectedMonth);

    List<Widget> cells = [];

    for (int i = 0; i < offset; i++) {
      cells.add(const SizedBox());
    }

    for (int day = 1; day <= totalDays; day++) {
      final date = DateTime(selectedMonth.year, selectedMonth.month, day);

      cells.add(
        Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isToday(date) ? Colors.orange : Colors.grey[900],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              day.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: isToday(date) ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }

    return cells;
  }

  //смена месяца стрелки

  void prevMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    });
  }

  void nextMonth() {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    });
  }

  void goToday() {
    setState(() {
      selectedMonth = DateTime(now.year, now.month);
    });
  }

  String monthName(int m) {
    const months = [
      '',
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь',
    ];
    return months[m];
  }

  //UI 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Column(
        children: [
          const SizedBox(height: 8),

          // месяц + стрелки
          Row(
            children: [
              buildButton(Icons.arrow_left, prevMonth),

          Expanded(
            child: GestureDetector(
              onTap: pickMonthYear, 
              child: Center(
                child: Text(
                  '${monthName(selectedMonth.month)} ${selectedMonth.year}',
                  style: const TextStyle(fontSize: 22, decoration: TextDecoration.underline),
                ),
              ),
            ),
          ),


              buildButton(Icons.arrow_right, nextMonth),
            ],
          ),

          if (!isCurrentMonth())
            Padding(
              padding: const EdgeInsets.all(8),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                onPressed: goToday,
                child: const Text('Сегодня'),
              ),
            ),

          const SizedBox(height: 10),

          // дни недели
          const Row(
            children: [
              Expanded(child: Center(child: Text('Пн'))),
              Expanded(child: Center(child: Text('Вт'))),
              Expanded(child: Center(child: Text('Ср'))),
              Expanded(child: Center(child: Text('Чт'))),
              Expanded(child: Center(child: Text('Пт'))),
              Expanded(child: Center(child: Text('Сб'))),
              Expanded(child: Center(child: Text('Вс'))),
            ],
          ),

          const SizedBox(height: 6),

          // сетка
          Expanded(
            child: GridView.count(
              crossAxisCount: 7,
              children: buildCalendarDays(),
            ),
          ),
        ],
      ),
    );
  }
  // штука чтобы вибрать конкр месяц\год
  Future<void> pickMonthYear() async {
    int selectedY = selectedMonth.year;
    int selectedM = selectedMonth.month;

    // vtczw
    int? month = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Выберите месяц', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            height: 300, 
            child: ListView.builder(
              itemCount: 12,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(context, index + 1);
                    },
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          monthName(index + 1),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    if (month == null) return;

    selectedM = month;

    // год
    String? yearInput = await showDialog<String>(
      context: context,
      builder: (context) {
        TextEditingController controller = TextEditingController(text: selectedY.toString());
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Введите год', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Год',
              hintStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('ОК'),
            ),
          ],
        );
      },
    );

    if (yearInput != null && int.tryParse(yearInput) != null) {
      selectedY = int.parse(yearInput);
    }

    setState(() {
      selectedMonth = DateTime(selectedY, selectedM);
    });
  }


}
