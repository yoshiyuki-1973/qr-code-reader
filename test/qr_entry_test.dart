import 'package:flutter_test/flutter_test.dart';
import 'package:qr_wallet/models/qr_entry.dart';

void main() {
  group('QrEntry', () {
    test('デフォルト値で正しく作成できる', () {
      final entry = QrEntry(
        id: 'test-id',
        rawValue: 'https://example.com',
        systemType: 'url',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(entry.id, 'test-id');
      expect(entry.rawValue, 'https://example.com');
      expect(entry.systemType, 'url');
      expect(entry.title, '');
      expect(entry.memo, '');
      expect(entry.systemTags, isEmpty);
      expect(entry.userTags, isEmpty);
      expect(entry.favorite, false);
      expect(entry.lastUsedAt, isNull);
    });

    test('全フィールドを指定して作成できる', () {
      final now = DateTime.now();
      final entry = QrEntry(
        id: 'full-id',
        rawValue: 'tel:123',
        systemType: 'phone',
        title: 'My Phone',
        memo: 'Some memo',
        systemTags: ['phone'],
        userTags: ['work', 'important'],
        favorite: true,
        createdAt: now,
        lastUsedAt: now,
      );

      expect(entry.title, 'My Phone');
      expect(entry.memo, 'Some memo');
      expect(entry.systemTags, ['phone']);
      expect(entry.userTags, ['work', 'important']);
      expect(entry.favorite, true);
      expect(entry.lastUsedAt, now);
    });
  });

  group('QrEntryAdapter', () {
    test('typeIdが0である', () {
      final adapter = QrEntryAdapter();
      expect(adapter.typeId, 0);
    });
  });
}
