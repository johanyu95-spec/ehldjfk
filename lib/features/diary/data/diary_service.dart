import 'package:hive_flutter/hive_flutter.dart';
import '../../core/services/gemini_service.dart';
import 'diary_entry.dart';

class DiaryService {
  final GeminiService _geminiService;
  late Box<DiaryEntry> _box;

  DiaryService(this._geminiService);

  Future<void> init() async {
    // Adapter registration should happen in main, but we check box here
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DiaryEntryAdapter());
    }
    _box = await Hive.openBox<DiaryEntry>('diary_box');
  }

  Future<void> generateAndSaveEntry(String fullConversation) async {
    // 1. Get Summary from Gemini
    // Using a specialized prompt (mocked here or added to GeminiService)
    // Real implementation would look like:
    // final summary = await _geminiService.sendMessage("Summarize this conversation for my diary: $fullConversation");
    final summary =
        "Had a chat about daily life. The user seems happy."; // Placeholder

    // 2. Analyze Emotion
    // final emotionRaw = await _geminiService.sendMessage("Analyze the emotion... output JSON...");
    final emotionLabel = "Calm";
    final emotionScore = 0.8;

    final entry = DiaryEntry(
      date: DateTime.now(),
      summary: summary,
      fullTranscript: fullConversation,
      emotionLabel: emotionLabel,
      emotionScore: emotionScore,
    );

    await _box.add(entry);
  }

  List<DiaryEntry> getAllEntries() {
    return _box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}

// Temporary manual adapter if codegen is not run
class DiaryEntryAdapter extends TypeAdapter<DiaryEntry> {
  @override
  final int typeId = 0;

  @override
  DiaryEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DiaryEntry(
      date: fields[0] as DateTime,
      summary: fields[1] as String,
      fullTranscript: fields[2] as String,
      emotionScore: fields[3] as double,
      emotionLabel: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DiaryEntry obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.summary)
      ..writeByte(2)
      ..write(obj.fullTranscript)
      ..writeByte(3)
      ..write(obj.emotionScore)
      ..writeByte(4)
      ..write(obj.emotionLabel);
  }
}
