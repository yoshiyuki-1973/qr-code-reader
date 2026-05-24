import 'package:flutter_test/flutter_test.dart';
import 'package:qr_wallet/services/tag_rules.dart';

void main() {
  group('TagRules.analyze', () {
    test('URL (http) を正しく判定する', () {
      final result = TagRules.analyze('http://example.com');
      expect(result.systemType, 'url');
      expect(result.systemTags, ['url', 'web']);
    });

    test('URL (https) を正しく判定する', () {
      final result = TagRules.analyze('https://example.com/path?q=1');
      expect(result.systemType, 'url');
      expect(result.systemTags, ['url', 'web']);
    });

    test('WiFi を正しく判定する', () {
      final result = TagRules.analyze('WIFI:T:WPA;S:MyNetwork;P:password;;');
      expect(result.systemType, 'wifi');
      expect(result.systemTags, ['wifi', 'network']);
    });

    test('電話番号を正しく判定する', () {
      final result = TagRules.analyze('tel:+81901234567');
      expect(result.systemType, 'phone');
      expect(result.systemTags, ['phone']);
    });

    test('メールを正しく判定する', () {
      final result = TagRules.analyze('mailto:test@example.com');
      expect(result.systemType, 'email');
      expect(result.systemTags, ['email']);
    });

    test('SMSを正しく判定する', () {
      final result = TagRules.analyze('SMSTO:+81901234567:Hello');
      expect(result.systemType, 'sms');
      expect(result.systemTags, ['sms']);
    });

    test('SMS (小文字) を正しく判定する', () {
      final result = TagRules.analyze('smsto:+81901234567');
      expect(result.systemType, 'sms');
      expect(result.systemTags, ['sms']);
    });

    test('位置情報を正しく判定する', () {
      final result = TagRules.analyze('geo:35.6762,139.6503');
      expect(result.systemType, 'location');
      expect(result.systemTags, ['location', 'map']);
    });

    test('vCard を正しく判定する', () {
      final result = TagRules.analyze(
        'BEGIN:VCARD\nVERSION:3.0\nN:Doe;John\nEND:VCARD',
      );
      expect(result.systemType, 'contact');
      expect(result.systemTags, ['contact']);
    });

    test('vEvent を正しく判定する', () {
      final result = TagRules.analyze(
        'BEGIN:VEVENT\nSUMMARY:Meeting\nEND:VEVENT',
      );
      expect(result.systemType, 'event');
      expect(result.systemTags, ['event', 'calendar']);
    });

    test('テキスト (その他) を正しく判定する', () {
      final result = TagRules.analyze('Hello World');
      expect(result.systemType, 'text');
      expect(result.systemTags, ['text']);
    });

    test('空白を含むURLを正しく判定する', () {
      final result = TagRules.analyze('  https://example.com  ');
      expect(result.systemType, 'url');
    });

    test('空文字はテキストとして判定する', () {
      final result = TagRules.analyze('');
      expect(result.systemType, 'text');
      expect(result.systemTags, ['text']);
    });
  });
}
