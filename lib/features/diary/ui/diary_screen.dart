import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../data/diary_entry.dart';
import '../data/diary_service.dart';

class DiaryScreen extends StatelessWidget {
  final DiaryService diaryService;

  const DiaryScreen({super.key, required this.diaryService});

  @override
  Widget build(BuildContext context) {
    final entries = diaryService.getAllEntries();

    return Scaffold(
      appBar: AppBar(title: const Text("나의 일기장")),
      body: entries.isEmpty
          ? const Center(child: Text("아직 기록된 추억이 없어요..."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Card(
                  color: Theme.of(context).cardColor,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat.yMMMd().add_jm().format(entry.date),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Chip(
                              label: Text(
                                entry.emotionLabel,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                              backgroundColor: AppColors.matchaGreen,
                            )
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          entry.summary,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
