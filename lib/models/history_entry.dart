/// One item in the Recent list: which number, and when the dialer was opened.
class HistoryEntry {
  final String number;
  final DateTime time;

  const HistoryEntry({required this.number, required this.time});

  Map<String, dynamic> toJson() => {
        'number': number,
        'time': time.millisecondsSinceEpoch,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        number: json['number'] as String,
        time: DateTime.fromMillisecondsSinceEpoch(json['time'] as int),
      );
}