import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:window_manager/window_manager.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import '../widgets/note_card.dart';
import '../widgets/note_form_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  List<Note> _notes = [];
  String _search = '';
  String _activeTag = 'All';
  late TabController _tabController;
  final _uuid = const Uuid();
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    _loadNotes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final notes = await StorageService.loadNotes();
    setState(() {
      _notes = notes;
      _rebuildTabs();
    });
  }

  List<String> get _tags {
    final tags = _notes.map((n) => n.tag).toSet().toList()..sort();
    return ['All', ...tags];
  }

  void _rebuildTabs() {
    final tags = _tags;
    if (!tags.contains(_activeTag)) _activeTag = 'All';
    final idx = tags.indexOf(_activeTag);
    _tabController.dispose();
    _tabController = TabController(length: tags.length, vsync: this, initialIndex: idx);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _activeTag = _tags[_tabController.index]);
      }
    });
  }

  List<Note> get _filtered {
    final tag = _activeTag;
    final q = _search.toLowerCase();
    return _notes.where((n) {
      final matchTag = tag == 'All' || n.tag == tag;
      final matchSearch = q.isEmpty ||
          n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          n.tag.toLowerCase().contains(q);
      return matchTag && matchSearch;
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> _addNote() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => NoteFormDialog(existingTags: _tags.where((t) => t != 'All').toList()),
    );
    if (result == null) return;
    final now = DateTime.now();
    final note = Note(
      id: _uuid.v4(),
      title: result['title']!,
      content: result['content']!,
      tag: result['tag']!,
      createdAt: now,
      updatedAt: now,
    );
    setState(() {
      _notes.add(note);
      _rebuildTabs();
    });
    await StorageService.saveNotes(_notes);
  }

  Future<void> _editNote(Note note) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => NoteFormDialog(
        note: note,
        existingTags: _tags.where((t) => t != 'All').toList(),
      ),
    );
    if (result == null) return;
    setState(() {
      note.title = result['title']!;
      note.content = result['content']!;
      note.tag = result['tag']!;
      note.updatedAt = DateTime.now();
      _rebuildTabs();
    });
    await StorageService.saveNotes(_notes);
  }

  Future<void> _deleteNote(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Delete Note', style: TextStyle(color: Colors.white, fontSize: 15)),
        content: Text(
          'Delete "${note.title}"?',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() {
      _notes.removeWhere((n) => n.id == note.id);
      _rebuildTabs();
    });
    await StorageService.saveNotes(_notes);
  }

  @override
  Widget build(BuildContext context) {
    final tags = _tags;
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: const Color(0xFF13131F),
      body: Column(
        children: [
          _buildTitleBar(),
          _buildSearchBar(),
          if (tags.length > 1)
            TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: const Color(0xFF7C3AED),
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: const Color(0xFFA78BFA),
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              tabs: tags.map((t) => Tab(text: t)).toList(),
            ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.note_outlined, color: Colors.grey.shade700, size: 36),
                        const SizedBox(height: 8),
                        Text(
                          _search.isNotEmpty ? 'No results found' : 'No notes yet',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 6, bottom: 80),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => NoteCard(
                      note: filtered[i],
                      onEdit: () => _editNote(filtered[i]),
                      onDelete: () => _deleteNote(filtered[i]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        mini: true,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTitleBar() {
    return Container(
      color: const Color(0xFF1A1A2E),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.sticky_note_2_outlined, color: Color(0xFF7C3AED), size: 18),
          const SizedBox(width: 8),
          const Text(
            'Notebook',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const Spacer(),
          Text(
            '${_notes.length} notes',
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => windowManager.hide(),
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.remove, color: Colors.grey, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search notes...',
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 18),
          suffixIcon: _search.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey, size: 16),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _search = '');
                  },
                )
              : null,
          filled: true,
          fillColor: const Color(0xFF1E1E2E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        onChanged: (v) => setState(() => _search = v),
      ),
    );
  }
}
