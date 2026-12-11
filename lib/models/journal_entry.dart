class JournalEntry {
  final String id;
  final String serverName;
  final String flag;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool success;
  final String? error;
  final int bytesIn;
  final int bytesOut;

  JournalEntry({
    required this.id,
    required this.serverName,
    required this.flag,
    required this.startedAt,
    this.endedAt,
    this.success = true,
    this.error,
    this.bytesIn = 0,
    this.bytesOut = 0,
  });

  Duration get duration {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'serverName': serverName,
        'flag': flag,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'success': success,
        'error': error,
        'bytesIn': bytesIn,
        'bytesOut': bytesOut,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id'] as String,
        serverName: j['serverName'] as String,
        flag: j['flag'] as String? ?? '🌐',
        startedAt: DateTime.parse(j['startedAt'] as String),
        endedAt: j['endedAt'] != null
            ? DateTime.parse(j['endedAt'] as String)
            : null,
        success: j['success'] as bool? ?? true,
        error: j['error'] as String?,
        bytesIn: j['bytesIn'] as int? ?? 0,
        bytesOut: j['bytesOut'] as int? ?? 0,
      );
}
