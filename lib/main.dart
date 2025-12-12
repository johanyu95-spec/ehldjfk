import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/services/gemini_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/chat/bloc/chat_bloc.dart';
import 'features/chat/ui/chat_screen.dart';
import 'features/diary/data/diary_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Initialize Services
  final geminiService = GeminiService();
  final diaryService = DiaryService(geminiService);
  await diaryService.init(); // Open Hive Box

  runApp(AntigravityDiaryApp(
    geminiService: geminiService,
    diaryService: diaryService,
  ));
}

class AntigravityDiaryApp extends StatelessWidget {
  final GeminiService geminiService;
  final DiaryService diaryService;

  const AntigravityDiaryApp({
    super.key,
    required this.geminiService,
    required this.diaryService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: geminiService),
        RepositoryProvider.value(value: diaryService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (context) => ChatBloc(geminiService, diaryService),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Antigravity Diary',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: const ChatScreen(),
            );
          },
        ),
      ),
    );
  }
}
