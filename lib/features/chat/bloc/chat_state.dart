import 'package:equatable/equatable.dart';
import '../data/chat_message.dart';

// Events
abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object> get props => [];
}

class SendMessage extends ChatEvent {
  final String text;
  const SendMessage(this.text);
  @override
  List<Object> get props => [text];
}

class ToggleVoice extends ChatEvent {}

class UpdateVisualizer extends ChatEvent {
  final List<double> frequencies;
  const UpdateVisualizer(this.frequencies);
  @override
  List<Object> get props => [frequencies];
}

class EndSession extends ChatEvent {}

// States
class ChatState extends Equatable {
  final List<ChatMessage> messages;
  final bool isTyping; // AI is thinking
  final bool isListening; // Mic is on
  final List<double> visualizerFrequencies;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isTyping = false,
    this.isListening = false,
    this.visualizerFrequencies = const [],
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    bool? isListening,
    List<double>? visualizerFrequencies,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      isListening: isListening ?? this.isListening,
      visualizerFrequencies:
          visualizerFrequencies ?? this.visualizerFrequencies,
      error: error,
    );
  }

  @override
  List<Object?> get props =>
      [messages, isTyping, isListening, visualizerFrequencies, error];
}
