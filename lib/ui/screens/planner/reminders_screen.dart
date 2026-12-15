import 'package:material_ui/material_ui.dart';

import '../../../app_scope.dart';
import '../../../core/app_theme.dart';
import '../../../data/reminders_repository.dart';
import '../../../domain/reminder.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../labels.dart';
import '../../widgets/cards.dart';
import '../../widgets/inputs.dart';
import '../../widgets/tool_scaffold.dart';

/// Localized notification text for a reminder.
ReminderTextBuilder reminderText(AppLocalizations l) => (r, daysBefore) {
      final name = r.title.isEmpty ? l.reminderTypeLabel(r.type) : r.title;
      return (
        title: daysBefore == 0 ? l.notifTitleToday(name) : l.notifTitleSoon(name),
        body: daysBefore == 0 ? l.notifBodyToday : l.notifBodyDays(daysBefore),
      );
    };

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final v = await context.services.reminders.scheduler.notificationsEnabled();
    if (mounted) setState(() => _enabled = v);
  }

  Future<void> _requestPermission() async {
    final v = await context.services.reminders.scheduler.requestPermission();
    if (mounted) setState(() => _enabled = v);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fm = context.fmt;
    final fc = FinanceColors.of(context);
    final repo = context.services.reminders;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final list = repo.all;
        final today = DateTime.now();
        return ToolScaffold(
          title: l.toolReminders,
          showBanner: true,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReminderEditorScreen()));
              _check();
            },
            icon: const Icon(Icons.add_alert_outlined),
            label: Text(l.addReminder),
          ),
          children: [
            if (_enabled == false)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NoteCard(tone: NoteTone.warning, text: l.notificationsOff),
                      const SizedBox(height: 10),
                      FilledButton.tonal(onPressed: _requestPermission, child: Text(l.allowNotifications)),
                    ],
                  ),
                ),
              ),
            NoteCard(text: l.remindersInfo),
            if (list.isEmpty) EmptyResult(text: l.remindersEmpty),
            for (final r in list)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4, top: 6, bottom: 6),
                  leading: CircleAvatar(
                    backgroundColor: context.colors.primaryContainer,
                    foregroundColor: context.colors.onPrimaryContainer,
                    child: Icon(_icon(r.type)),
                  ),
                  title: Text(r.title.isEmpty ? l.reminderTypeLabel(r.type) : r.title,
                      style: context.text.titleSmall),
                  subtitle: Text('${fm.date(r.date)}\n${_daysText(l, r.daysLeft(today))}'),
                  isThreeLine: true,
                  trailing: _DaysBadge(days: r.daysLeft(today), fc: fc),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ReminderEditorScreen(reminder: r))),
                ),
              ),
            const SizedBox(height: 70),
          ],
        );
      },
    );
  }

  String _daysText(AppLocalizations l, int d) {
    if (d < 0) return l.expiredDaysAgo(-d);
    if (d == 0) return l.expiresToday;
    return l.daysLeft(d);
  }

  static IconData _icon(ReminderType t) => switch (t) {
        ReminderType.visaExpiry => Icons.badge_outlined,
        ReminderType.emiratesIdExpiry => Icons.credit_card_outlined,
        ReminderType.tenancyExpiry => Icons.home_work_outlined,
        ReminderType.insuranceRenewal => Icons.health_and_safety_outlined,
        ReminderType.other => Icons.event_note_outlined,
      };
}

class _DaysBadge extends StatelessWidget {
  const _DaysBadge({required this.days, required this.fc});
  final int days;
  final FinanceColors fc;

  @override
  Widget build(BuildContext context) {
    final color = days < 0
        ? fc.negative
        : (days <= 30 ? fc.warning : fc.positive);
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        days < 0 ? '!' : '$days',
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class ReminderEditorScreen extends StatefulWidget {
  const ReminderEditorScreen({super.key, this.reminder});
  final Reminder? reminder;

  @override
  State<ReminderEditorScreen> createState() => _ReminderEditorScreenState();
}

class _ReminderEditorScreenState extends State<ReminderEditorScreen> {
  late ReminderType _type;
  late final TextEditingController _title;
  late final TextEditingController _note;
  DateTime? _date;
  late Set<int> _offsets;
  bool _dateError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final r = widget.reminder;
    _type = r?.type ?? ReminderType.visaExpiry;
    _title = TextEditingController(text: r?.title ?? '');
    _note = TextEditingController(text: r?.note ?? '');
    _date = r?.date;
    _offsets = {...(r?.offsets ?? const [30, 7, 1])};
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_date == null) {
      setState(() => _dateError = true);
      return;
    }
    if (_saving) return;
    _saving = true;
    final l = context.l10n;
    final repo = context.services.reminders;
    await repo.scheduler.requestPermission();
    final r = Reminder(
      id: widget.reminder?.id ?? repo.nextId(),
      type: _type,
      title: _title.text.trim(),
      date: _date!,
      offsets: _offsets.toList()..sort((a, b) => b.compareTo(a)),
      note: _note.text.trim(),
    );
    await repo.save(r, reminderText(l));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.reminderSaved)));
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await confirmDialog(context,
        title: l.deleteReminder, message: l.deleteReminderMessage, confirm: l.delete);
    if (!ok || !mounted) return;
    await context.services.reminders.delete(widget.reminder!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.reminder == null ? l.addReminder : l.editReminder),
        actions: [
          if (widget.reminder != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SectionCard(
            child: FieldColumn(children: [
              LabeledDropdown<ReminderType>(
                label: l.reminderType,
                value: _type,
                items: ReminderType.values,
                itemLabel: l.reminderTypeLabel,
                onChanged: (v) => setState(() => _type = v),
              ),
              TextField(
                controller: _title,
                maxLength: 50,
                decoration: InputDecoration(labelText: l.titleOptional, hintText: l.reminderTypeLabel(_type)),
              ),
              DateField(
                label: l.expiryDate,
                value: _date,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 15)),
                errorText: _dateError ? l.errRequired : null,
                onChanged: (d) => setState(() {
                  _date = d;
                  _dateError = false;
                }),
              ),
              Text(l.remindMe, style: context.text.labelLarge),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in kReminderOffsets)
                    FilterChip(
                      label: Text(l.daysBefore(o)),
                      selected: _offsets.contains(o),
                      onSelected: (v) => setState(() => v ? _offsets.add(o) : _offsets.remove(o)),
                    ),
                ],
              ),
              Text(l.onTheDayNote, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
              TextField(
                controller: _note,
                maxLines: 3,
                maxLength: 200,
                decoration: InputDecoration(labelText: l.notesOptional),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l.saveReminder),
          ),
        ],
      ),
    );
  }
}
