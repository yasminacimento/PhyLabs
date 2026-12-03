import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/settings/app_settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../subjects/data/subject_catalog.dart';
import '../data/activity_catalog.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({
    required this.settings,
    this.initialActivityName,
    super.key,
  });

  final AppSettingsController settings;
  final String? initialActivityName;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final _searchController = TextEditingController();
  ActivitySet? _selectedSet;
  String _query = '';
  String _activityFilter = 'Todas';
  int _questionIndex = 0;
  int? _selectedOption;
  bool _checked = false;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    final initialActivityName = widget.initialActivityName;
    if (initialActivityName != null) {
      _selectedSet = activityCatalog.firstWhere(
        (activity) => activity.subjectName == initialActivityName,
        orElse: () => activityCatalog.first,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedSet = _selectedSet;
    return selectedSet == null
        ? _buildCatalog(context)
        : _questionIndex == selectedSet.questions.length
        ? _buildResult(context, selectedSet)
        : _buildQuestion(context, selectedSet);
  }

  Widget _buildCatalog(BuildContext context) {
    final activities = activityCatalog.where((activity) {
      final matchesSearch =
          '${activity.subjectName} ${activity.summary} ${activity.keyIdea}'
              .toLowerCase()
              .contains(_query.toLowerCase());
      final isCompleted = widget.settings.completedActivityKeys.contains(
        activity.subjectName,
      );
      final matchesFilter = switch (_activityFilter) {
        'Pendentes' => !isCompleted,
        'Concluídas' => isCompleted,
        _ => true,
      };
      return matchesSearch && matchesFilter;
    }).toList();
    final totalQuestions = activityCatalog.fold<int>(
      0,
      (count, activity) => count + activity.questions.length,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Atividades de Física',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Escolha uma matéria, resolva as questões e entenda cada resposta.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                _ActivityOverview(
                  topics: activityCatalog.length,
                  completed: widget.settings.completedActivityCount,
                  questions: totalQuestions,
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
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: ['Todas', 'Pendentes', 'Concluídas']
                      .map(
                        (filter) => ChoiceChip(
                          label: Text(filter),
                          selected: _activityFilter == filter,
                          onSelected: (_) =>
                              setState(() => _activityFilter = filter),
                          selectedColor: context.appAccentColor.withValues(
                            alpha: 0.18,
                          ),
                          labelStyle: TextStyle(
                            color: context.appPrimaryText,
                            fontWeight: _activityFilter == filter
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                          side: BorderSide(
                            color: AppColors.blue.withValues(alpha: 0.32),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                if (activities.isEmpty)
                  _NoActivitiesFound(
                    onClear: () => setState(() {
                      _query = '';
                      _activityFilter = 'Todas';
                      _searchController.clear();
                    }),
                  )
                else
                  ...activities.map((activity) {
                    final subject = physicsSubjects.firstWhere(
                      (item) => item.name == activity.subjectName,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ActivityCard(
                        activity: activity,
                        iconAsset: subject.iconAsset,
                        completed: widget.settings.completedActivityKeys
                            .contains(activity.subjectName),
                        onTap: () => setState(() {
                          _selectedSet = activity;
                          _resetQuiz();
                        }),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestion(BuildContext context, ActivitySet activity) {
    final question = activity.questions[_questionIndex];
    final subject = physicsSubjects.firstWhere(
      (item) => item.name == activity.subjectName,
    );

    return ListView(
      key: const ValueKey('activity-question'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: _returnToCatalog,
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Todas as matérias'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Image.asset(subject.iconAsset, width: 48, height: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activity.subjectName,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Text(
                            activity.summary,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _QuestionProgress(
                  current: _questionIndex + 1,
                  total: activity.questions.length,
                  score: _score,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: _activityCardDecoration(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CONCEITO-CHAVE', style: _eyebrowStyle(context)),
                      const SizedBox(height: 5),
                      Text(
                        activity.keyIdea,
                        style: TextStyle(
                          color: context.appPrimaryText,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('RELAÇÃO ÚTIL', style: _eyebrowStyle(context)),
                      const SizedBox(height: 5),
                      Text(
                        question.formula,
                        style: TextStyle(
                          color: context.appAccentColor,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Divider(height: 26, color: AppColors.blue),
                      Text(
                        'QUESTÃO ${_questionIndex + 1}',
                        style: _eyebrowStyle(context),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question.prompt,
                        style: TextStyle(
                          color: context.appPrimaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ...question.options.indexed.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ActivityAnswer(
                            label: entry.$2,
                            selected: _selectedOption == entry.$1,
                            checked: _checked,
                            correct: entry.$1 == question.answerIndex,
                            onTap: _checked
                                ? null
                                : () => setState(
                                    () => _selectedOption = entry.$1,
                                  ),
                          ),
                        ),
                      ),
                      if (_checked) ...[
                        const SizedBox(height: 4),
                        _ExplanationCard(
                          isCorrect: _selectedOption == question.answerIndex,
                          explanation: question.explanation,
                        ),
                      ],
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _checked
                              ? _nextQuestion
                              : _selectedOption == null
                              ? null
                              : _checkAnswer,
                          style: FilledButton.styleFrom(
                            backgroundColor: context.appAccentColor,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            _checked
                                ? _questionIndex ==
                                          activity.questions.length - 1
                                      ? 'Ver resultado'
                                      : 'Próxima questão'
                                : 'Conferir resposta',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context, ActivitySet activity) {
    final percentage = (_score / activity.questions.length * 100).round();
    final subject = physicsSubjects.firstWhere(
      (item) => item.name == activity.subjectName,
    );

    return ListView(
      key: const ValueKey('activity-result'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: _activityCardDecoration(context),
              child: Column(
                children: [
                  Image.asset(subject.iconAsset, width: 62, height: 62),
                  const SizedBox(height: 12),
                  Icon(
                    Icons.emoji_events_outlined,
                    color: context.appAccentColor,
                    size: 52,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Desafio concluído!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activity.subjectName,
                    style: TextStyle(
                      color: context.appAccentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Você acertou $_score de ${activity.questions.length} questões ($percentage%).',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('PARA LEMBRAR', style: _eyebrowStyle(context)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activity.keyIdea,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: context.appPrimaryText,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => setState(_resetQuiz),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                      style: FilledButton.styleFrom(
                        backgroundColor: context.appAccentColor,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _returnToCatalog,
                    child: const Text('Escolher outra matéria'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _checkAnswer() {
    final activity = _selectedSet!;
    setState(() {
      _checked = true;
      if (_selectedOption == activity.questions[_questionIndex].answerIndex) {
        _score++;
      }
    });
    if (widget.settings.quizSoundsEnabled) {
      unawaited(SystemSound.play(SystemSoundType.click));
    }
  }

  Future<void> _nextQuestion() async {
    final activity = _selectedSet!;
    if (_questionIndex == activity.questions.length - 1) {
      try {
        await widget.settings.markActivityCompleted(activity.subjectName);
      } on Exception catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Não foi possível salvar o progresso: $error'),
            ),
          );
        }
      }
    }
    setState(() {
      _questionIndex++;
      _selectedOption = null;
      _checked = false;
    });
  }

  void _resetQuiz() {
    _questionIndex = 0;
    _selectedOption = null;
    _checked = false;
    _score = 0;
  }

  void _returnToCatalog() {
    setState(() {
      _selectedSet = null;
      _resetQuiz();
    });
  }
}

class _ActivityOverview extends StatelessWidget {
  const _ActivityOverview({
    required this.topics,
    required this.completed,
    required this.questions,
  });

  final int topics;
  final int completed;
  final int questions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: _activityCardDecoration(context),
      child: Row(
        children: [
          Icon(Icons.auto_stories_outlined, color: context.appAccentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$completed de $topics desafios concluídos',
              style: TextStyle(
                color: context.appPrimaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '$questions questões',
            style: TextStyle(color: context.appMutedText),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.iconAsset,
    required this.completed,
    required this.onTap,
  });

  final ActivitySet activity;
  final String iconAsset;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: context.appPanelColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Image.asset(iconAsset, width: 48, height: 48),
        title: Text(
          activity.subjectName,
          style: TextStyle(
            color: context.appPrimaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '${activity.summary}\n${activity.questions.length} questões  ·  Conceito: ${activity.keyIdea}',
            style: TextStyle(color: context.appMutedText),
          ),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (completed)
              const Icon(Icons.check_circle, color: Color(0xFF81C784)),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: context.appAccentColor),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

class _QuestionProgress extends StatelessWidget {
  const _QuestionProgress({
    required this.current,
    required this.total,
    required this.score,
  });

  final int current;
  final int total;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: _activityCardDecoration(context),
      child: Row(
        children: [
          Icon(Icons.quiz_outlined, color: context.appAccentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Questão $current de $total',
              style: TextStyle(
                color: context.appPrimaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text('$score acertos', style: TextStyle(color: context.appMutedText)),
        ],
      ),
    );
  }
}

class _ActivityAnswer extends StatelessWidget {
  const _ActivityAnswer({
    required this.label,
    required this.selected,
    required this.checked,
    required this.correct,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool checked;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor;
    if (checked && correct) {
      borderColor = const Color(0xFF81C784);
    } else if (checked && selected) {
      borderColor = const Color(0xFFFF8A80);
    } else {
      borderColor = selected
          ? context.appAccentColor
          : AppColors.blue.withValues(alpha: 0.3);
    }

    return Material(
      color: selected ? context.appRaisedColor : context.appPanelColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Icon(
                checked && correct
                    ? Icons.check_circle_outline
                    : checked && selected
                    ? Icons.cancel_outlined
                    : selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: borderColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: context.appPrimaryText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.isCorrect, required this.explanation});

  final bool isCorrect;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (isCorrect ? const Color(0xFF81C784) : const Color(0xFFFFAB91))
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isCorrect ? const Color(0xFF81C784) : const Color(0xFFFFAB91))
              .withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCorrect ? 'Correto!' : 'Vamos entender:',
            style: TextStyle(
              color: isCorrect
                  ? const Color(0xFF81C784)
                  : const Color(0xFFFFAB91),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            explanation,
            style: TextStyle(color: context.appPrimaryText, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _NoActivitiesFound extends StatelessWidget {
  const _NoActivitiesFound({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: _activityCardDecoration(context),
        child: Column(
          children: [
            Icon(Icons.search_off, color: context.appAccentColor, size: 42),
            const SizedBox(height: 10),
            Text(
              'Nenhuma atividade encontrada.',
              style: TextStyle(
                color: context.appPrimaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ajuste a busca ou os filtros para ver os desafios.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.appMutedText),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Limpar filtros'),
            ),
          ],
        ),
      ),
    );
  }
}

TextStyle _eyebrowStyle(BuildContext context) => TextStyle(
  color: context.appAccentColor,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.8,
  fontSize: 11,
);

BoxDecoration _activityCardDecoration(BuildContext context) => BoxDecoration(
  color: context.appPanelColor,
  borderRadius: BorderRadius.circular(14),
  border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
);
