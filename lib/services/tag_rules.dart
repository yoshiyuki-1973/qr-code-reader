class QrAnalysisResult {
  final String systemType;
  final List<String> systemTags;

  const QrAnalysisResult({
    required this.systemType,
    required this.systemTags,
  });
}

class TagRules {
  static QrAnalysisResult analyze(String rawValue) {
    final trimmed = rawValue.trim();

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return const QrAnalysisResult(
        systemType: 'url',
        systemTags: ['url', 'web'],
      );
    }

    if (trimmed.startsWith('WIFI:')) {
      return const QrAnalysisResult(
        systemType: 'wifi',
        systemTags: ['wifi', 'network'],
      );
    }

    if (trimmed.startsWith('tel:')) {
      return const QrAnalysisResult(
        systemType: 'phone',
        systemTags: ['phone'],
      );
    }

    if (trimmed.startsWith('mailto:')) {
      return const QrAnalysisResult(
        systemType: 'email',
        systemTags: ['email'],
      );
    }

    if (trimmed.startsWith('SMSTO:') || trimmed.startsWith('smsto:')) {
      return const QrAnalysisResult(
        systemType: 'sms',
        systemTags: ['sms'],
      );
    }

    if (trimmed.startsWith('geo:')) {
      return const QrAnalysisResult(
        systemType: 'location',
        systemTags: ['location', 'map'],
      );
    }

    if (trimmed.startsWith('BEGIN:VCARD')) {
      return const QrAnalysisResult(
        systemType: 'contact',
        systemTags: ['contact'],
      );
    }

    if (trimmed.startsWith('BEGIN:VEVENT')) {
      return const QrAnalysisResult(
        systemType: 'event',
        systemTags: ['event', 'calendar'],
      );
    }

    return const QrAnalysisResult(
      systemType: 'text',
      systemTags: ['text'],
    );
  }
}
