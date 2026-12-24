import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/domain/logic/date_logic.dart';
import 'package:year_dots/domain/models/countdown.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';
import 'package:year_dots/presentation/widgets/glass_card.dart';
import 'package:year_dots/presentation/widgets/screen_scaffold.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  late final TextEditingController _title;
  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<HomeViewModel>();
    final saved = viewModel.countdown;
    _title = TextEditingController(text: saved?.title);
    _start = saved?.start ?? viewModel.today;
    _end = saved?.end ?? viewModel.today.add(const Duration(days: 99));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final picked = await _pick(_start, DateTime(2000), DateTime(2100));
    if (picked == null) return;
    setState(() {
      // Keep the same number of days.
      final length = DateLogic.daysBetween(_start, _end);
      _start = DateLogic.dateOnly(picked);
      _end = _start.add(Duration(days: length));
    });
  }

  Future<void> _pickEnd() async {
    final last = _start.add(const Duration(days: Countdown.maxDays - 1));
    final picked = await _pick(_end, _start, last);
    if (picked != null) setState(() => _end = DateLogic.dateOnly(picked));
  }

  Future<DateTime?> _pick(DateTime initial, DateTime first, DateTime last) {
    return showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
  }

  void _save() {
    final title = _title.text.trim();
    context.read<HomeViewModel>().startCountdown(
          Countdown(title: title.isEmpty ? 'Countdown' : title, start: _start, end: _end),
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final format = MaterialLocalizations.of(context);
    final days = DateLogic.daysBetween(_start, _end) + 1;

    return ScreenScaffold(
      title: 'Countdown',
      children: [
        const Text('Show an exam, a trip or a 100-day goal instead of the year, with one dot per day.'),
        const SizedBox(height: 20),
        TextField(
          controller: _title,
          maxLength: Countdown.maxTitleLength,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Title',
            hintText: 'e.g. Final Exam',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        GlassCard(
          isDark: viewModel.isDarkMode,
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.play_arrow_outlined),
                title: const Text('First day'),
                subtitle: Text(format.formatShortDate(_start)),
                onTap: _pickStart,
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Last day'),
                subtitle: Text(format.formatShortDate(_end)),
                onTap: _pickEnd,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(days == 1 ? '1 dot' : '$days dots', textAlign: TextAlign.center),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _save,
          child: Text(viewModel.isCountdownOn ? 'Save Countdown' : 'Show Countdown'),
        ),
        if (viewModel.isCountdownOn)
          TextButton(
            onPressed: () {
              viewModel.showYear();
              Navigator.pop(context);
            },
            child: const Text('Show the Year Instead'),
          ),
      ],
    );
  }
}
