import 'package:flutter/material.dart';

import '../../../core/settings/app_settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/physics_subject.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({
    required this.subjects,
    required this.settings,
    required this.onSelectSubject,
    super.key,
  });

  final List<PhysicsSubject> subjects;
  final AppSettingsController settings;
  final ValueChanged<PhysicsSubject> onSelectSubject;

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleSubjects = widget.subjects
        .where(
          (subject) =>
              subject.name.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return AnimatedBuilder(
      animation: widget.settings,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Matérias',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Escolha um assunto para explorar as aulas.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: InputDecoration(
                      hintText: 'Buscar matéria',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar busca',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${visibleSubjects.length} ${visibleSubjects.length == 1 ? 'matéria encontrada' : 'matérias encontradas'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (visibleSubjects.isEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: context.appPanelColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.blue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_outlined,
                            color: context.appAccentColor,
                            size: 38,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Nenhuma matéria encontrada',
                            style: TextStyle(
                              color: context.appPrimaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tente buscar por outro assunto.',
                            style: TextStyle(color: context.appMutedText),
                          ),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            child: const Text('Limpar busca'),
                          ),
                        ],
                      ),
                    ),
                  ...visibleSubjects.map(
                    (subject) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SubjectTile(
                        subject: subject,
                        settings: widget.settings,
                        onTap: () => widget.onSelectSubject(subject),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({
    required this.subject,
    required this.settings,
    required this.onTap,
  });

  final PhysicsSubject subject;
  final AppSettingsController settings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final completed = subject.lessons
        .where(
          (lesson) =>
              settings.completedLessonKeys.contains('${subject.name}::$lesson'),
        )
        .length;
    final progress = subject.lessons.isEmpty
        ? 0.0
        : completed / subject.lessons.length;

    return Card(
      margin: EdgeInsets.zero,
      color: context.appPanelColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.blue.withValues(alpha: 0.28)),
      ),
      child: ListTile(
        minVerticalPadding: 12,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Image.asset(
          subject.iconAsset,
          width: 52,
          height: 52,
          fit: BoxFit.contain,
        ),
        title: Text(
          subject.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ).copyWith(color: context.appPrimaryText),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$completed de ${subject.lessons.length} aulas concluídas',
              style: TextStyle(color: context.appMutedText),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              backgroundColor: context.appProgressTrack,
              color: context.appAccentColor,
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right, color: context.appAccentColor),
        onTap: onTap,
      ),
    );
  }
}
