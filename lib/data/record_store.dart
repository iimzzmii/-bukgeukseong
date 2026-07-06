import 'models/record_entry.dart';

/// 저장된 기록을 보관하는 저장소.
/// MVP 단계에서는 메모리에만 보관한다.
class RecordStore {
  RecordStore._();

  static final RecordStore instance = RecordStore._();

  final List<RecordEntry> _entries = [];

  List<RecordEntry> get entries => List.unmodifiable(_entries);

  void save(RecordEntry entry) {
    _entries.add(entry);
  }
}
