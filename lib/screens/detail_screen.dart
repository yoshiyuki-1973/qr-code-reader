import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/qr_entry.dart';
import 'qr_fullscreen.dart';

class DetailScreen extends StatefulWidget {
  final int entryKey;

  const DetailScreen({super.key, required this.entryKey});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Box<QrEntry> _box;
  QrEntry? _entry;

  @override
  void initState() {
    super.initState();
    _box = Hive.box<QrEntry>('qr_entries');
    _entry = _box.get(widget.entryKey);
  }

  Future<void> _editTitle() async {
    final controller = TextEditingController(text: _entry!.title);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('タイトル編集'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'タイトルを入力'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result != null) {
      _entry!.title = result;
      await _entry!.save();
      setState(() {});
    }
  }

  Future<void> _editMemo() async {
    final controller = TextEditingController(text: _entry!.memo);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('メモ編集'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'メモを入力'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (result != null) {
      _entry!.memo = result;
      await _entry!.save();
      setState(() {});
    }
  }

  Future<void> _addUserTag() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('タグ追加'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'タグ名を入力'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('追加'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      if (!_entry!.userTags.contains(result)) {
        _entry!.userTags.add(result);
        await _entry!.save();
        setState(() {});
      }
    }
  }

  Future<void> _removeUserTag(String tag) async {
    _entry!.userTags.remove(tag);
    await _entry!.save();
    setState(() {});
  }

  Future<void> _toggleFavorite() async {
    _entry!.favorite = !_entry!.favorite;
    await _entry!.save();
    setState(() {});
  }

  Future<void> _deleteEntry() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('削除確認'),
        content: const Text('このQRコードを削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _entry!.delete();
      if (mounted) Navigator.pop(context);
    }
  }

  void _shareQr() {
    Share.share(_entry!.rawValue);
  }

  @override
  Widget build(BuildContext context) {
    if (_entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail')),
        body: const Center(child: Text('エントリが見つかりません')),
      );
    }

    final entry = _entry!;
    final displayTitle = entry.title.isNotEmpty ? entry.title : 'QR Detail';

    return Scaffold(
      appBar: AppBar(
        title: Text(displayTitle),
        actions: [
          IconButton(
            icon: Icon(
              entry.favorite ? Icons.star : Icons.star_border,
              color: entry.favorite ? Colors.amber.shade600 : null,
            ),
            onPressed: _toggleFavorite,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteEntry,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // QR表示
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          QrFullscreen(rawValue: entry.rawValue),
                    ),
                  );
                },
                child: QrImageView(
                  data: entry.rawValue,
                  version: QrVersions.auto,
                  size: 200,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Full Screenボタン
            Center(
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          QrFullscreen(rawValue: entry.rawValue),
                    ),
                  );
                },
                icon: const Icon(Icons.fullscreen),
                label: const Text('Full Screen'),
              ),
            ),
            const SizedBox(height: 16),
            // rawValue
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SelectableText(
                  entry.rawValue,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // タイトル
            ListTile(
              title: Text(
                entry.title.isEmpty ? '(タイトルなし)' : entry.title,
              ),
              subtitle: const Text('タイトル'),
              trailing: const Icon(Icons.edit),
              onTap: _editTitle,
            ),
            // メモ
            ListTile(
              title: Text(
                entry.memo.isEmpty ? '(メモなし)' : entry.memo,
              ),
              subtitle: const Text('メモ'),
              trailing: const Icon(Icons.edit),
              onTap: _editMemo,
            ),
            const SizedBox(height: 16),
            // System Tags
            const Text('System Tags',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: entry.systemTags
                  .map((tag) => Chip(label: Text(tag)))
                  .toList(),
            ),
            const SizedBox(height: 16),
            // User Tags
            Row(
              children: [
                const Text('User Tags',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addUserTag,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: entry.userTags
                  .map(
                    (tag) => InputChip(
                      label: Text(tag),
                      onDeleted: () => _removeUserTag(tag),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            // 共有ボタン
            FilledButton.icon(
              onPressed: _shareQr,
              icon: const Icon(Icons.share),
              label: const Text('QRコードを共有'),
            ),
          ],
        ),
      ),
    );
  }
}
