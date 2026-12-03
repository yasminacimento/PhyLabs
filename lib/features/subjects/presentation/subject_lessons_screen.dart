import 'package:flutter/material.dart';

import '../../../core/settings/app_settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/physics_subject.dart';

class SubjectLessonsScreen extends StatelessWidget {
  const SubjectLessonsScreen({
    required this.subject,
    required this.settings,
    required this.onBack,
    super.key,
  });

  final PhysicsSubject subject;
  final AppSettingsController settings;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final completed = subject.lessons
            .where(
              (lesson) => settings.completedLessonKeys.contains(
                '${subject.name}::$lesson',
              ),
            )
            .length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Todas as matérias'),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Image.asset(subject.iconAsset, width: 54, height: 54),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            subject.name,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$completed de ${subject.lessons.length} aulas concluídas',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: subject.lessons.isEmpty
                          ? 0
                          : completed / subject.lessons.length,
                      minHeight: 6,
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      backgroundColor: context.appProgressTrack,
                      color: context.appAccentColor,
                    ),
                    const SizedBox(height: 18),
                    ...subject.lessons.indexed.map((entry) {
                      final (index, lesson) = entry;
                      final isCompleted = settings.completedLessonKeys.contains(
                        '${subject.name}::$lesson',
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          margin: EdgeInsets.zero,
                          color: context.appPanelColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: AppColors.blue.withValues(alpha: 0.28),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: context.appRaisedColor,
                              foregroundColor: context.appAccentColor,
                              child: Text('${index + 1}'),
                            ),
                            title: Text(
                              'Aula ${index + 1} - $lesson',
                              style: TextStyle(color: context.appPrimaryText),
                            ),
                            subtitle: Text(
                              isCompleted
                                  ? 'Concluída'
                                  : 'Toque para marcar como concluída',
                              style: TextStyle(color: context.appMutedText),
                            ),
                            trailing: IconButton(
                              tooltip: isCompleted
                                  ? 'Desmarcar aula concluída'
                                  : 'Marcar aula como concluída',
                              onPressed: () => _toggleLesson(
                                context,
                                '${subject.name}::$lesson',
                              ),
                              icon: Icon(
                                isCompleted
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                                color: context.appAccentColor,
                              ),
                            ),
                            onTap: () => _toggleLesson(
                              context,
                              '${subject.name}::$lesson',
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleLesson(BuildContext context, String key) async {
    try {
      await settings.toggleLessonCompleted(key);
    } on Exception catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível salvar o progresso: $error')),
      );
    }
  }
}
