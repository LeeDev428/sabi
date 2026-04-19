import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SabiApp());
}

class SabiApp extends StatefulWidget {
  const SabiApp({super.key});

  @override
  State<SabiApp> createState() => _SabiAppState();
}

class _SabiAppState extends State<SabiApp> {
  bool _isDarkMode = false;

  void _setDarkMode(bool enabled) {
    setState(() {
      _isDarkMode = enabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1E3A8A);
    const accentColor = Color(0xFF22D3EE);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sabi',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentColor,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: accentColor,
          brightness: Brightness.dark,
        ),
      ),
      home: SabiHomePage(
        isDarkMode: _isDarkMode,
        onDarkModeChanged: _setDarkMode,
      ),
    );
  }
}

class SabiHomePage extends StatefulWidget {
  const SabiHomePage({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<SabiHomePage> createState() => _SabiHomePageState();
}

class _SabiHomePageState extends State<SabiHomePage> {
  final List<Note> _notes = [
    Note(
      id: 1,
      title: 'Morning idea',
      content: 'Build Sabi as an offline-first voice notes app.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      pinned: true,
    ),
    Note(
      id: 2,
      title: 'Meeting recap',
      content: 'Focus on one-tap capture and fast local search.',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      pinned: false,
    ),
  ];

  int _nextId = 3;
  bool _syncEnabled = false;
  String _language = 'English';

  List<Note> get _sortedNotes {
    final sorted = [..._notes];
    sorted.sort((a, b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  Future<void> _openRecorder() async {
    final transcript = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const RecordingPage()),
    );

    if (!mounted || transcript == null || transcript.trim().isEmpty) {
      return;
    }

    final text = transcript.trim();
    final title = _createTitle(text);

    setState(() {
      _notes.add(
        Note(
          id: _nextId,
          title: title,
          content: text,
          createdAt: DateTime.now(),
          pinned: false,
        ),
      );
      _nextId += 1;
    });
  }

  String _createTitle(String text) {
    final words = text.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    final title = words.take(4).join(' ');
    if (title.isEmpty) {
      return 'New note';
    }
    return title[0].toUpperCase() + title.substring(1);
  }

  Future<void> _openNoteDetail(Note note) async {
    final result = await Navigator.of(context).push<NoteEditorResult>(
      MaterialPageRoute(builder: (_) => NoteDetailPage(note: note)),
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      if (result.deleted) {
        _notes.removeWhere((item) => item.id == note.id);
        return;
      }

      if (result.updatedNote == null) {
        return;
      }

      final index = _notes.indexWhere((item) => item.id == note.id);
      if (index != -1) {
        _notes[index] = result.updatedNote!;
      }
    });
  }

  Future<void> _openSearch() async {
    final selectedId = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => SearchPage(notes: _sortedNotes)),
    );

    if (!mounted || selectedId == null) {
      return;
    }

    final selectedNote = _notes.where((note) => note.id == selectedId).firstOrNull;
    if (selectedNote != null) {
      await _openNoteDetail(selectedNote);
    }
  }

  Future<void> _openSettings() async {
    final result = await Navigator.of(context).push<SettingsResult>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          syncEnabled: _syncEnabled,
          darkMode: widget.isDarkMode,
          language: _language,
        ),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _syncEnabled = result.syncEnabled;
      _language = result.language;
    });
    widget.onDarkModeChanged(result.darkMode);
  }

  @override
  Widget build(BuildContext context) {
    final notes = _sortedNotes;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: _openSettings,
        ),
        title: const Text(
          'Sabi',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: _openSearch,
          ),
        ],
      ),
      body: notes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No notes yet. Tap the microphone to capture your first thought.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              itemCount: notes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final note = notes[index];
                return NoteCard(
                  note: note,
                  onTap: () => _openNoteDetail(note),
                );
              },
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: SizedBox(
        height: 72,
        width: 72,
        child: FloatingActionButton(
          onPressed: _openRecorder,
          shape: const CircleBorder(),
          child: const Icon(Icons.mic_rounded, size: 32),
        ),
      ),
    );
  }
}

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.keyboard_voice_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (note.pinned) const Icon(Icons.push_pin_rounded, size: 18),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatTimestamp(note.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecordingPage extends StatefulWidget {
  const RecordingPage({super.key});

  @override
  State<RecordingPage> createState() => _RecordingPageState();
}

class _RecordingPageState extends State<RecordingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final TextEditingController _transcriptController = TextEditingController();

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _transcriptController.dispose();
    super.dispose();
  }

  String _fallbackTranscript() {
    return 'Quick thought captured at ${formatTimestamp(DateTime.now())}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recording')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Icon(
                Icons.mic_rounded,
                size: 72,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Listening...',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(12, (index) {
                        final phase = (_controller.value + (index / 12)) % 1;
                        final magnitude = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
                        final barHeight = 10 + (magnitude * 32);

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 100),
                            width: 5,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _transcriptController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Live transcript preview appears here...',
                  border: OutlineInputBorder(),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final text = _transcriptController.text.trim();
                        Navigator.of(context).pop(
                          text.isEmpty ? _fallbackTranscript() : text,
                        );
                      },
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text('Stop & Save'),
                    ),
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

class NoteDetailPage extends StatefulWidget {
  const NoteDetailPage({super.key, required this.note});

  final Note note;

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
    _isPinned = widget.note.pinned;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveAndClose() {
    final updated = widget.note.copyWith(
      title: _titleController.text.trim().isEmpty
          ? 'Untitled note'
          : _titleController.text.trim(),
      content: _contentController.text.trim(),
      pinned: _isPinned,
    );
    Navigator.of(context).pop(NoteEditorResult.updated(updated));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note detail'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isPinned = !_isPinned;
              });
            },
            icon: Icon(_isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(NoteEditorResult.deleted()),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              minLines: 8,
              maxLines: 16,
              decoration: const InputDecoration(
                labelText: 'Note content',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Created: ${formatTimestamp(widget.note.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveAndClose,
                child: const Text('Save changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.notes});

  final List<Note> notes;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final normalized = _query.trim().toLowerCase();
    final filtered = widget.notes.where((note) {
      if (normalized.isEmpty) {
        return true;
      }
      final inTitle = note.title.toLowerCase().contains(normalized);
      final inBody = note.content.toLowerCase().contains(normalized);
      return inTitle || inBody;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (value) => setState(() => _query = value),
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final note = filtered[index];
                  return ListTile(
                    title: Text(note.title),
                    subtitle: Text(
                      note.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      formatTimestamp(note.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    onTap: () => Navigator.of(context).pop(note.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.syncEnabled,
    required this.darkMode,
    required this.language,
  });

  final bool syncEnabled;
  final bool darkMode;
  final String language;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool _syncEnabled;
  late bool _darkMode;
  late String _language;

  @override
  void initState() {
    super.initState();
    _syncEnabled = widget.syncEnabled;
    _darkMode = widget.darkMode;
    _language = widget.language;
  }

  void _save() {
    Navigator.of(context).pop(
      SettingsResult(
        syncEnabled: _syncEnabled,
        darkMode: _darkMode,
        language: _language,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Cloud sync'),
            subtitle: const Text('Enable future cross-device sync'),
            value: _syncEnabled,
            onChanged: (value) => setState(() => _syncEnabled = value),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark mode'),
            value: _darkMode,
            onChanged: (value) => setState(() => _darkMode = value),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _language,
            decoration: const InputDecoration(
              labelText: 'Language',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'English', child: Text('English')),
              DropdownMenuItem(value: 'Filipino', child: Text('Filipino')),
              DropdownMenuItem(value: 'Spanish', child: Text('Spanish')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _language = value);
              }
            },
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.workspace_premium_outlined),
            title: const Text('Upgrade to Premium'),
            subtitle: const Text('AI summaries, export, and cloud sync'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Premium flow will be added next.')),
              );
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _save,
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.pinned,
  });

  final int id;
  final String title;
  final String content;
  final DateTime createdAt;
  final bool pinned;

  Note copyWith({
    String? title,
    String? content,
    DateTime? createdAt,
    bool? pinned,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      pinned: pinned ?? this.pinned,
    );
  }
}

class NoteEditorResult {
  const NoteEditorResult._({this.updatedNote, this.deleted = false});

  final Note? updatedNote;
  final bool deleted;

  factory NoteEditorResult.updated(Note note) {
    return NoteEditorResult._(updatedNote: note);
  }

  factory NoteEditorResult.deleted() {
    return const NoteEditorResult._(deleted: true);
  }
}

class SettingsResult {
  const SettingsResult({
    required this.syncEnabled,
    required this.darkMode,
    required this.language,
  });

  final bool syncEnabled;
  final bool darkMode;
  final String language;
}

String formatTimestamp(DateTime value) {
  final now = DateTime.now();
  final sameDay =
      now.year == value.year && now.month == value.month && now.day == value.day;

  final hh = value.hour.toString().padLeft(2, '0');
  final mm = value.minute.toString().padLeft(2, '0');

  if (sameDay) {
    return 'Today $hh:$mm';
  }

  final yyyy = value.year.toString();
  final mo = value.month.toString().padLeft(2, '0');
  final dd = value.day.toString().padLeft(2, '0');
  return '$yyyy-$mo-$dd $hh:$mm';
}

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull {
    if (isEmpty) {
      return null;
    }
    return first;
  }
}
