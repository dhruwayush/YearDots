import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:year_dots/domain/logic/date_logic.dart';
import 'package:year_dots/domain/models/special_day.dart';
import 'package:year_dots/presentation/viewmodels/home_viewmodel.dart';
import 'package:year_dots/presentation/widgets/glass_card.dart';
import 'package:year_dots/presentation/widgets/screen_scaffold.dart';

class SpecialDaysScreen extends StatelessWidget {
  const SpecialDaysScreen({super.key});

  Future<void> _edit(BuildContext context, {int? index}) async {
    final viewModel = context.read<HomeViewModel>();
    final result = await showDialog<SpecialDay>(
      context: context,
      builder: (_) => _SpecialDayDialog(
        initial: index == null ? null : viewModel.specialDays[index],
        today: viewModel.today,
      ),
    );
    if (result == null) return;
    final days = [...viewModel.specialDays];
    index == null ? days.add(result) : days[index] = result;
    await viewModel.setSpecialDays(days);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final days = viewModel.specialDays;
    final format = MaterialLocalizations.of(context);

    return ScreenScaffold(
      title: 'Special Days',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Day'),
      ),
      children: [
        const Text('These days get their own color on the wallpaper and widget.'),
        const SizedBox(height: 20),
        if (days.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text('No special days yet. Add a birthday or a holiday.', textAlign: TextAlign.center),
          ),
        for (final (index, day) in days.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              isDark: viewModel.isDarkMode,
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(radius: 10, backgroundColor: day.color),
                title: Text(day.name),
                subtitle: Text(day.yearly
                    ? 'Every year on ${format.formatShortMonthDay(day.date)}'
                    : format.formatShortDate(day.date)),
                trailing: IconButton(
                  tooltip: 'Delete ${day.name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => viewModel.setSpecialDays([...days]..removeAt(index)),
                ),
                onTap: () => _edit(context, index: index),
              ),
            ),
          ),
      ],
    );
  }
}

class _SpecialDayDialog extends StatefulWidget {
  final SpecialDay? initial;
  final DateTime today;

  const _SpecialDayDialog({required this.initial, required this.today});

  @override
  State<_SpecialDayDialog> createState() => _SpecialDayDialogState();
}

class _SpecialDayDialogState extends State<_SpecialDayDialog> {
  static const _colors = {
    'Pink': Color(0xFFFF4081),
    'Orange': Color(0xFFFF6D00),
    'Yellow': Color(0xFFFFD740),
    'Green': Color(0xFF00C853),
    'Blue': Color(0xFF2979FF),
    'Purple': Color(0xFFD500F9),
  };

  late final _name = TextEditingController(text: widget.initial?.name);
  late DateTime _date = widget.initial?.date ?? widget.today;
  late bool _yearly = widget.initial?.yearly ?? true;
  late Color _color = widget.initial?.color ?? _colors.values.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null) setState(() => _date = DateLogic.dateOnly(picked));
  }

  void _save() {
    final name = _name.text.trim();
    Navigator.pop(
      context,
      SpecialDay(name: name.isEmpty ? 'Special day' : name, date: _date, yearly: _yearly, color: _color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.initial == null ? 'Add Day' : 'Edit Day'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name', hintText: "e.g. Mom's birthday"),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(MaterialLocalizations.of(context).formatShortDate(_date)),
            onTap: _pickDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Every year'),
            value: _yearly,
            onChanged: (value) => setState(() => _yearly = value),
          ),
          const SizedBox(height: 8),
          Wrap(
            children: [
              for (final MapEntry(key: name, value: color) in _colors.entries)
                IconButton(
                  tooltip: name,
                  isSelected: _color == color,
                  icon: CircleAvatar(
                    radius: 14,
                    backgroundColor: color,
                    child: _color == color ? const Icon(Icons.check, size: 18, color: Colors.black) : null,
                  ),
                  onPressed: () => setState(() => _color = color),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
