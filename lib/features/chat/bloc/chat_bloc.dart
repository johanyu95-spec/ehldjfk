import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/services/gemini_service.dart';
import '../../diary/data/diary_service.dart';
import '../data/chat_message.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GeminiService _geminiService;
  final DiaryService _diaryService;
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  ChatBloc(this._geminiService, this._diaryService) : super(const ChatState()) {
    on<SendMessage>(_onSendMessage);
    on<ToggleVoice>(_onToggleVoice);
    on<UpdateVisualizer>(_onUpdateVisualizer);
    on<EndSession>(_onEndSession);

    _initTts();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("ko-KR");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5); // Friendly slow pace
  }

  Future<void> _onSendMessage(
      SendMessage event, Emitter<ChatState> emit) async {
    if (event.text.trim().isEmpty) return;

    // 1. Add User Message
    final userMsg =
        ChatMessage(text: event.text, isUser: true, timestamp: DateTime.now());
    emit(state.copyWith(
      messages: List.from(state.messages)..add(userMsg),
      isTyping: true,
      error: null,
    ));

    try {
      // 2. Call Gemini
      final responseText = await _geminiService.sendMessage(event.text);

      // 3. Add AI Message
      final aiMsg = ChatMessage(
          text: responseText, isUser: false, timestamp: DateTime.now());
      emit(state.copyWith(
        messages: List.from(state.messages)..add(aiMsg),
        isTyping: false,
      ));

      // AI Speaks
      await _flutterTts.speak(responseText);

      // Simulate visualizer activity while speaking
      // In a real app, we'd listen to _flutterTts.setProgressHandler
    } catch (e) {
      emit(state.copyWith(
        isTyping: false,
        error: e.toString(),
      ));
    }
  }

  Future<void> _onToggleVoice(
      ToggleVoice event, Emitter<ChatState> emit) async {
    if (state.isListening) {
      // Stop Listening
      await _speech.stop();
      emit(state.copyWith(isListening: false));
    } else {
      // Start Listening
      bool available = await _speech.initialize(
        onStatus: (status) => print('STT Status: $status'),
        onError: (error) => print('STT Error: $error'),
      );

      if (available) {
        emit(state.copyWith(isListening: true));
        _speech.listen(
          onResult: (result) {
            if (result.finalResult) {
              add(SendMessage(result.recognizedWords));
              add(ToggleVoice()); // Turn off mic after recognition
            }
          },
        );
      } else {
        emit(state.copyWith(error: "음성 인식을 사용할 수 없습니다."));
      }
    }
  }

  void _onUpdateVisualizer(UpdateVisualizer event, Emitter<ChatState> emit) {
    emit(state.copyWith(visualizerFrequencies: event.frequencies));
  }

  Future<void> _onEndSession(EndSession event, Emitter<ChatState> emit) async {
    if (state.messages.isEmpty) return;

    final fullText = state.messages
        .map((m) => "${m.isUser ? 'User' : 'AI'}: ${m.text}")
        .join("\n");

    emit(state.copyWith(isTyping: true)); // Reuse loading indicator
    try {
      await _diaryService.generateAndSaveEntry(fullText);
      // Clear messages/start fresh or navigate?
      // For now, we keep messages but showing a system message could be nice.
      // emit(const ChatState()); // Optional reset
    } catch (e) {
      emit(state.copyWith(error: "일기 저장 실패: $e"));
    } finally {
      emit(state.copyWith(isTyping: false));
    }
  }
}
