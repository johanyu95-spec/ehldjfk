import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_cubit.dart';
import '../../diary/data/diary_service.dart';
import '../../diary/ui/diary_screen.dart';
import '../../diary/ui/analysis_screen.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_state.dart';
import '../../features/visualizer/visualizer_widget.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<double> _defaultFrequencies = [0.1, 0.1, 0.1, 0.1, 0.1];

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;
    context.read<ChatBloc>().add(SendMessage(_textController.text));
    _textController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _endSession() {
    context.read<ChatBloc>().add(EndSession());
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("일기를 저장하는 중입니다...")));
    // Navigate to Diary after a delay or listen to listener
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    DiaryScreen(diaryService: context.read<DiaryService>())));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: AppColors.matchaGreen),
              child: const Text('AI 친구 다이어리',
                  style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('나의 일기장'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => DiaryScreen(
                            diaryService: context.read<DiaryService>())));
              },
            ),
            ListTile(
              leading: const Icon(Icons.analytics),
              title: const Text('감정 흐름'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => AnalysisScreen(
                            diaryService: context.read<DiaryService>())));
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('AI 친구 다이어리'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.check_circle_outline),
            tooltip: "대화 종료 및 저장",
            onPressed: _endSession,
          ),
          IconButton(
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background: 3D Visualizer
          BlocBuilder<ChatBloc, ChatState>(
            buildWhen: (previous, current) =>
                previous.visualizerFrequencies !=
                    current.visualizerFrequencies ||
                previous.isTyping != current.isTyping,
            builder: (context, state) {
              final freqs = state.isTyping
                  ? [0.5, 0.6, 0.7, 0.8, 0.5]
                  : (state.visualizerFrequencies.isEmpty
                      ? _defaultFrequencies
                      : state.visualizerFrequencies);

              return Positioned.fill(
                child: VisualizerWidget(
                  frequencies: freqs,
                  isPlaying: true,
                ),
              );
            },
          ),

          // Foreground: Chat UI
          Column(
            children: [
              Expanded(
                child: BlocConsumer<ChatBloc, ChatState>(
                  listener: (context, state) {
                    if (state.error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.error!)),
                      );
                    }
                    _scrollToBottom();
                  },
                  builder: (context, state) {
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 120, 16, 20),
                      itemCount:
                          state.messages.length + (state.isTyping ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= state.messages.length) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surface
                                    .withOpacity(0.8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('...',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          );
                        }

                        final msg = state.messages[index];
                        final isUser = msg.isUser;

                        return Align(
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.7),
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? AppColors.matchaGreen
                                  : Theme.of(context)
                                      .colorScheme
                                      .surface
                                      .withOpacity(0.9),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: isUser
                                    ? const Radius.circular(20)
                                    : Radius.zero,
                                bottomRight: isUser
                                    ? Radius.zero
                                    : const Radius.circular(20),
                              ),
                            ),
                            child: Text(
                              msg.text,
                              style: TextStyle(
                                color: isUser
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Input Area
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          onSubmitted: (_) => _sendMessage(),
                          decoration: InputDecoration(
                            hintText: '친구에게 말을 걸어보세요...',
                            filled: true,
                            fillColor: Theme.of(context)
                                .colorScheme
                                .surface
                                .withOpacity(0.9),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FloatingActionButton(
                        mini: true,
                        backgroundColor: AppColors.matchaGreen,
                        onPressed: _sendMessage,
                        child: const Icon(Icons.send,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      BlocBuilder<ChatBloc, ChatState>(
                        builder: (context, state) {
                          return FloatingActionButton(
                            backgroundColor: state.isListening
                                ? Colors.redAccent
                                : AppColors.matchaGreen,
                            onPressed: () {
                              context.read<ChatBloc>().add(ToggleVoice());
                            },
                            child: Icon(
                                state.isListening ? Icons.mic_off : Icons.mic,
                                color: Colors.white),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
