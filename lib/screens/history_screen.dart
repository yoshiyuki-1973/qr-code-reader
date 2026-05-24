import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/qr_entry.dart';
import 'detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _searchQuery = '';
  String _typeFilter = 'all';

  static const _typeFilters = [
    'all',
    'url',
    'wifi',
    'event',
    'contact',
    'phone',
    'email',
    'location',
    'text',
  ];

  static const _typeIcons = <String, IconData>{
    'all': Icons.select_all,
    'url': Icons.link,
    'wifi': Icons.wifi,
    'event': Icons.event,
    'contact': Icons.contact_page,
    'phone': Icons.phone,
    'email': Icons.email,
    'location': Icons.location_on,
    'text': Icons.text_fields,
    'sms': Icons.sms,
  };

  List<QrEntry> _filteredEntries(Box<QrEntry> box) {
    var entries = box.values.toList();

    if (_typeFilter != 'all') {
      entries = entries.where((e) => e.systemType == _typeFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      entries = entries.where((e) {
        return e.rawValue.toLowerCase().contains(query) ||
            e.title.toLowerCase().contains(query) ||
            e.memo.toLowerCase().contains(query) ||
            e.systemTags.any((t) => t.toLowerCase().contains(query)) ||
            e.userTags.any((t) => t.toLowerCase().contains(query));
      }).toList();
    }

    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: Column(
        children: [
          // 検索バー
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: '検索...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          // タイプフィルタ
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _typeFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final type = _typeFilters[index];
                final selected = _typeFilter == type;
                return FilterChip(
                  label: Text(type),
                  selected: selected,
                  onSelected: (_) => setState(() => _typeFilter = type),
                  avatar: Icon(_typeIcons[type] ?? Icons.label, size: 16),
                );
              },
            ),
          ),
          // リスト
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<QrEntry>('qr_entries').listenable(),
              builder: (context, Box<QrEntry> box, _) {
                final entries = _filteredEntries(box);
                if (entries.isEmpty) {
                  return const Center(
                    child: Text('QRコードがありません'),
                  );
                }
                return ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return _EntryTile(
                      entry: entry,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetailScreen(entryKey: entry.key as int),
                          ),
                        );
                        setState(() {}); // リフレッシュ
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final QrEntry entry;
  final VoidCallback onTap;

  const _EntryTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final displayTitle = entry.title.isNotEmpty
        ? entry.title
        : (entry.rawValue.length > 50
            ? '${entry.rawValue.substring(0, 50)}...'
            : entry.rawValue);

    return ListTile(
      leading: Icon(
        _HistoryScreenState._typeIcons[entry.systemType] ?? Icons.qr_code,
      ),
      title: Text(displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Wrap(
        spacing: 4,
        children: [
          ...entry.systemTags.map(
            (tag) => Chip(
              label: Text(tag, style: const TextStyle(fontSize: 10)),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          ...entry.userTags.map(
            (tag) => Chip(
              label: Text(tag, style: const TextStyle(fontSize: 10)),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.copy, size: 20),
            tooltip: 'コピー',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: entry.rawValue));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('クリップボードにコピーしました'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          if (entry.favorite)
            Icon(Icons.star, color: Colors.amber.shade600),
        ],
      ),
      onTap: onTap,
    );
  }
}
