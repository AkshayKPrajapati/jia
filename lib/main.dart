// Folio Notes: single-file Flutter app, data stored on the device.
// pubspec.yaml dependencies:
//   shared_preferences: ^2.3.0
//   image_picker: ^1.1.0
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

const categories = ['Personal', 'Work', 'Ideas', 'Checklist'];
const filters = ['All', 'Pinned', 'Reminders', ...categories];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store(await SharedPreferences.getInstance())..load();
  runApp(FolioApp(store));
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

String fmt(BuildContext c, DateTime d) {
  final l = MaterialLocalizations.of(c);
  return '${l.formatShortMonthDay(d)}, ${l.formatTimeOfDay(TimeOfDay.fromDateTime(d))}';
}

void toast(BuildContext c, String msg) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(msg)));

class Note {
  String id, title, content, category;
  bool pinned, notified;
  DateTime? reminder;
  DateTime updated;
  Note({
    required this.id,
    this.title = '',
    this.content = '',
    this.category = 'Personal',
    this.pinned = false,
    this.notified = false,
    this.reminder,
    DateTime? updated,
  }) : updated = updated ?? DateTime.now();

  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final first = content.trim().split('\n').first;
    return first.isEmpty ? 'Untitled note' : first;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'category': category,
    'pinned': pinned,
    'notified': notified,
    'reminder': reminder?.toIso8601String(),
    'updated': updated.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id: j['id'],
    title: j['title'],
    content: j['content'],
    category: j['category'],
    pinned: j['pinned'],
    notified: j['notified'],
    reminder: DateTime.tryParse(j['reminder'] ?? ''),
    updated: DateTime.parse(j['updated']),
  );
}

class Store extends ChangeNotifier {
  Store(this.prefs);
  final SharedPreferences prefs;
  List<Note> notes = [];
  List<Map<String, dynamic>> alerts = [], bugs = [];
  ThemeMode theme = ThemeMode.system;
  bool alertsOn = true;

  int get unread => alerts.where((a) => a['read'] != true).length;

  void load() {
    final raw = prefs.getString('folio');
    if (raw == null) {
      notes = [
        Note(
          id: 'welcome',
          title: 'Weekly priorities',
          content:
              'Finish roadmap milestones\nBook dental checkup\nBack up photos',
          category: 'Work',
          pinned: true,
        ),
        Note(
          id: 'market',
          title: 'Market checklist',
          content: 'Coffee\nOats and yogurt\nApples',
          category: 'Checklist',
        ),
      ];
      return;
    }
    final j = jsonDecode(raw);
    notes = [for (final n in j['notes']) Note.fromJson(n)];
    alerts = List<Map<String, dynamic>>.from(j['alerts']);
    bugs = List<Map<String, dynamic>>.from(j['bugs']);
    theme = ThemeMode.values.byName(j['theme']);
    alertsOn = j['alertsOn'];
  }

  void commit() {
    prefs.setString(
      'folio',
      jsonEncode({
        'notes': [for (final n in notes) n.toJson()],
        'alerts': alerts,
        'bugs': bugs,
        'theme': theme.name,
        'alertsOn': alertsOn,
      }),
    );
    notifyListeners();
  }

  void saveNote(Note note) {
    notes.removeWhere((n) => n.id == note.id);
    notes.add(note);
    commit();
  }

  void deleteNote(String id) {
    notes.removeWhere((n) => n.id == id);
    commit();
  }

  void addAlert(String title, String body, [String noteId = '']) {
    alerts.insert(0, {
      'id': newId(),
      'title': title,
      'body': body,
      'noteId': noteId,
      'read': false,
    });
    commit();
  }

  /// Returns the titles of reminders that have just become due.
  List<String> checkReminders() {
    if (!alertsOn) return [];
    final due = notes
        .where(
          (n) =>
              !n.notified &&
              n.reminder != null &&
              !n.reminder!.isAfter(DateTime.now()),
        )
        .toList();
    for (final n in due) {
      n.notified = true;
      addAlert('Reminder: ${n.displayTitle}', n.content, n.id);
    }
    return [for (final n in due) 'Reminder: ${n.displayTitle}'];
  }
}

class FolioApp extends StatelessWidget {
  const FolioApp(this.store, {super.key});
  final Store store;

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    return ThemeData(
      brightness: b,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2B50EC),
        brightness: b,
        primary: dark ? const Color(0xFF7C9BFF) : const Color(0xFF2B50EC),
      ),
      scaffoldBackgroundColor: dark
          ? const Color(0xFF0D1117)
          : const Color(0xFFF6F7FA),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (_, __) => MaterialApp(
      title: 'Folio Notes',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: store.theme,
      home: Home(store),
    ),
  );
}

class Home extends StatefulWidget {
  const Home(this.store, {super.key});
  final Store store;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  String query = '', filter = 'All';
  Timer? timer;
  Store get s => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    timer = Timer.periodic(const Duration(seconds: 30), (_) => _check());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final due = s.checkReminders();
    if (due.isNotEmpty) toast(context, due.join('\n'));
  }

  void _open([Note? note]) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => Editor(s, note)),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final wide = MediaQuery.sizeOf(context).width >= 900;
      final body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: tab == 0 ? _notes() : _more(),
        ),
      );
      final moreLabel = s.unread > 0 ? 'More (${s.unread})' : 'More';
      return Scaffold(
        appBar: AppBar(
          title: Text(tab == 0 ? 'Folio Notes' : 'More'),
          actions: [
            IconButton(
              tooltip: 'Toggle dark mode',
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () {
                s.theme = Theme.of(context).brightness == Brightness.dark
                    ? ThemeMode.light
                    : ThemeMode.dark;
                s.commit();
              },
            ),
          ],
        ),
        body: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: tab,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (i) => setState(() => tab = i),
                    destinations: [
                      const NavigationRailDestination(
                        icon: Icon(Icons.description_outlined),
                        label: Text('Notes'),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.grid_view),
                        label: Text(moreLabel),
                      ),
                    ],
                  ),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: tab,
                onDestinationSelected: (i) => setState(() => tab = i),
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.description_outlined),
                    label: 'Notes',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.grid_view),
                    label: moreLabel,
                  ),
                ],
              ),
        floatingActionButton: tab == 0
            ? FloatingActionButton.extended(
                onPressed: () => _open(),
                icon: const Icon(Icons.add),
                label: const Text('New note'),
              )
            : null,
      );
    },
  );

  Widget _notes() {
    final q = query.trim().toLowerCase();
    final list =
        s.notes.where((n) {
          final match = switch (filter) {
            'All' => true,
            'Pinned' => n.pinned,
            'Reminders' => n.reminder != null,
            _ => n.category == filter,
          };
          return match &&
              '${n.title} ${n.content} ${n.category}'.toLowerCase().contains(q);
        }).toList()..sort(
          (a, b) => a.pinned != b.pinned
              ? (a.pinned ? -1 : 1)
              : b.updated.compareTo(a.updated),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        TextFormField(
          key: const ValueKey('search'),
          initialValue: query,
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
            hintText: 'Search notes…',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final f in filters)
              ChoiceChip(
                label: Text(f),
                selected: filter == f,
                onSelected: (_) => setState(() => filter = f),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'No notes here. Tap New note to add one.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final n in list)
          Card(
            child: ListTile(
              onTap: () => _open(n),
              title: Text(
                n.displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${n.content}\n${n.category}'
                '${n.reminder == null ? '' : ' | ${fmt(context, n.reminder!)}'}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: n.pinned ? const Icon(Icons.push_pin, size: 18) : null,
            ),
          ),
      ],
    );
  }

  Widget _more() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Theme'),
      const SizedBox(height: 8),
      SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.light, label: Text('Light')),
          ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
          ButtonSegment(value: ThemeMode.system, label: Text('System')),
        ],
        selected: {s.theme},
        onSelectionChanged: (v) {
          s.theme = v.first;
          s.commit();
        },
      ),
      SwitchListTile(
        title: const Text('Reminder alerts'),
        subtitle: const Text('Shown while the app is open'),
        value: s.alertsOn,
        onChanged: (v) {
          s.alertsOn = v;
          s.commit();
        },
      ),
      ListTile(
        leading: const Icon(Icons.send),
        title: const Text('Send test notification'),
        onTap: () {
          s.addAlert('Test notification', 'Reminder alerts are working.');
          toast(context, 'Test notification sent.');
        },
      ),
      ListTile(
        leading: const Icon(Icons.bug_report_outlined),
        title: const Text('Report a bug'),
        subtitle: Text('${s.bugs.length} saved on this device'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BugPage(s)),
        ),
      ),
      const Divider(),
      Text('Recent alerts (${s.alerts.length})'),
      for (final a in s.alerts)
        ListTile(
          title: Text(
            a['title'],
            style: TextStyle(
              fontWeight: a['read'] ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Text(
            a['body'],
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            a['read'] = true;
            s.commit();
            final match = s.notes.where((n) => n.id == a['noteId']);
            if (match.isNotEmpty) _open(match.first);
          },
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              s.alerts.remove(a);
              s.commit();
            },
          ),
        ),
    ],
  );
}

class Editor extends StatefulWidget {
  const Editor(this.store, this.note, {super.key});
  final Store store;
  final Note? note;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  late final title = TextEditingController(text: widget.note?.title);
  late final content = TextEditingController(text: widget.note?.content);
  late String category = widget.note?.category ?? 'Personal';
  late bool pinned = widget.note?.pinned ?? false;
  late DateTime? reminder = widget.note?.reminder;
  bool dirty = false;

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    super.dispose();
  }

  void _change(VoidCallback f) => setState(() {
    f();
    dirty = true;
  });

  Future<bool> _confirm(String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;
    _change(
      () => reminder = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _save() {
    if (title.text.trim().isEmpty && content.text.trim().isEmpty) {
      toast(context, 'Add a title or some text before saving.');
      return;
    }
    widget.store.saveNote(
      Note(
        id: widget.note?.id ?? newId(),
        title: title.text.trim(),
        content: content.text,
        category: category,
        pinned: pinned,
        reminder: reminder,
      ),
    );
    toast(context, 'Note saved.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirm('Discard unsaved changes?', 'Discard') &&
            context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.note == null ? 'New note' : 'Edit note'),
          actions: [
            IconButton(
              tooltip: 'Pin',
              icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
              onPressed: () => _change(() => pinned = !pinned),
            ),
            IconButton(
              tooltip: 'Set reminder',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: _pickReminder,
            ),
            if (widget.note != null)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await _confirm(
                        'Delete this note permanently?',
                        'Delete',
                      ) &&
                      context.mounted) {
                    widget.store.deleteNote(widget.note!.id);
                    Navigator.pop(context);
                  }
                },
              ),
            IconButton(
              tooltip: 'Save',
              icon: const Icon(Icons.check),
              onPressed: _save,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 6,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: category == c,
                    onSelected: (_) => _change(() => category = c),
                  ),
              ],
            ),
            Wrap(
              spacing: 6,
              children: [
                ActionChip(
                  label: const Text('In 1 hour'),
                  onPressed: () => _change(
                    () =>
                        reminder = DateTime.now().add(const Duration(hours: 1)),
                  ),
                ),
                ActionChip(
                  label: const Text('Tomorrow 9 AM'),
                  onPressed: () => _change(
                    () => reminder = DateTime(
                      tomorrow.year,
                      tomorrow.month,
                      tomorrow.day,
                      9,
                    ),
                  ),
                ),
                if (reminder != null)
                  InputChip(
                    label: Text(fmt(context, reminder!)),
                    onDeleted: () => _change(() => reminder = null),
                  ),
              ],
            ),
            TextField(
              controller: title,
              maxLength: 140,
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: const InputDecoration(
                hintText: 'Note title',
                border: InputBorder.none,
              ),
              onChanged: (_) => _change(() {}),
            ),
            TextField(
              controller: content,
              maxLength: 10000,
              minLines: 12,
              maxLines: null,
              decoration: const InputDecoration(
                hintText: 'Write your note…',
                border: InputBorder.none,
              ),
              onChanged: (_) => _change(() {}),
            ),
          ],
        ),
      ),
    );
  }
}

class BugPage extends StatefulWidget {
  const BugPage(this.store, {super.key});
  final Store store;
  @override
  State<BugPage> createState() => _BugPageState();
}

class _BugPageState extends State<BugPage> {
  final form = GlobalKey<FormState>();
  final point = TextEditingController();
  final problem = TextEditingController();
  final email = TextEditingController();
  String? image;

  @override
  void dispose() {
    point.dispose();
    problem.dispose();
    email.dispose();
    super.dispose();
  }

  String get deviceInfo {
    final m = MediaQuery.of(context);
    return 'Platform: ${kIsWeb ? 'Web, ' : ''}${defaultTargetPlatform.name}\n'
        'Screen: ${m.size.width.round()} × ${m.size.height.round()}\n'
        'Language: ${Localizations.localeOf(context).toLanguageTag()}\n'
        'Timezone: ${DateTime.now().timeZoneName}\n'
        'Theme: ${Theme.of(context).brightness.name}';
  }

  Future<void> _pick() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 960,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 180000) {
        toast(context, 'Image is too large. Try a smaller crop.');
        return;
      }
      setState(() => image = base64Encode(bytes));
    } catch (_) {
      if (mounted) toast(context, 'Could not open the image.');
    }
  }

  void _submit() {
    if (!form.currentState!.validate()) return;
    widget.store.bugs.insert(0, {
      'point': point.text.trim(),
      'problem': problem.text.trim(),
      'email': email.text.trim(),
      'device': deviceInfo,
      'image': image,
    });
    widget.store.commit();
    form.currentState!.reset();
    point.clear();
    problem.clear();
    email.clear();
    setState(() => image = null);
    toast(context, 'Bug report saved on this device.');
  }

  Widget _field(
    TextEditingController c,
    String label,
    int max,
    String? Function(String) check, {
    int lines = 1,
  }) => TextFormField(
    controller: c,
    maxLength: max,
    maxLines: lines,
    decoration: InputDecoration(labelText: label),
    validator: (v) => check((v ?? '').trim()),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Report a bug')),
    body: Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(
              point,
              'Main point',
              120,
              (v) => v.length < 3 ? 'Enter at least 3 characters.' : null,
            ),
            _field(
              problem,
              'What is the problem?',
              2000,
              (v) => v.length < 10 ? 'Enter at least 10 characters.' : null,
              lines: 4,
            ),
            _field(
              email,
              'Your email address',
              160,
              (v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)
                  ? null
                  : 'Enter a valid email address.',
            ),
            OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.image_outlined),
              label: Text(
                image == null ? 'Add screenshot' : 'Replace screenshot',
              ),
            ),
            if (image != null) Image.memory(base64Decode(image!), height: 140),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Device info'),
              subtitle: Text(deviceInfo),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: deviceInfo));
                  toast(context, 'Device info copied.');
                },
              ),
            ),
            FilledButton(
              onPressed: _submit,
              child: const Text('Save bug report'),
            ),
            for (final b in widget.store.bugs)
              ExpansionTile(
                key: ObjectKey(b),
                title: Text(b['point']),
                subtitle: Text(b['email']),
                children: [
                  Text('${b['problem']}\n\n${b['device']}'),
                  if (b['image'] != null)
                    Image.memory(base64Decode(b['image']), height: 180),
                  TextButton(
                    onPressed: () {
                      setState(() => widget.store.bugs.remove(b));
                      widget.store.commit();
                    },
                    child: const Text('Delete report'),
                  ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
