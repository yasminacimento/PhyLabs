import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/settings/app_settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../activities/data/activity_catalog.dart';
import '../../activities/presentation/activities_screen.dart';
import '../../subjects/data/subject_catalog.dart';
import '../../subjects/domain/physics_subject.dart';
import '../../subjects/presentation/subject_lessons_screen.dart';
import '../../subjects/presentation/subjects_screen.dart';
import 'learning_screens.dart';

enum _HomePage {
  welcome,
  subjects,
  videos,
  activities,
  profile,
  settings,
  about,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.settings, super.key});

  static const routeName = '/inicio';

  final AppSettingsController settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _HomePage _page = _HomePage.welcome;
  PhysicsSubject? _selectedSubject;
  int _selectedTab = 0;
  String? _nameOverride;
  String? _initialLessonKey;
  String? _pendingActivityName;

  void _selectPage(_HomePage page) {
    Navigator.of(context).maybePop();
    setState(() {
      if (page == _HomePage.subjects && _page != _HomePage.subjects) {
        _selectedSubject = null;
      }
      _page = page;
      _initialLessonKey = null;
      if (page != _HomePage.activities) _pendingActivityName = null;
      if (page == _HomePage.welcome) _selectedTab = 0;
      if (page == _HomePage.subjects) _selectedTab = 1;
      if (page == _HomePage.activities) _selectedTab = 2;
    });
  }

  void _openVideoLesson(String lessonKey) {
    setState(() {
      _page = _HomePage.videos;
      _initialLessonKey = lessonKey;
    });
  }

  void _openActivity(String activityName) {
    setState(() {
      _page = _HomePage.activities;
      _selectedTab = 2;
      _pendingActivityName = activityName;
    });
  }

  void _selectTab(int index) {
    setState(() {
      _selectedTab = index;
      _page = switch (index) {
        0 => _HomePage.welcome,
        1 => _HomePage.subjects,
        _ => _HomePage.activities,
      };
      _initialLessonKey = null;
      _pendingActivityName = null;
      if (index == 1) _selectedSubject = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final name =
        _nameOverride ??
        widget.settings.studentName ??
        ModalRoute.of(context)?.settings.arguments as String? ??
        'Estudante';
    final pageTitle = switch (_page) {
      _HomePage.welcome => 'PhyLabs',
      _HomePage.subjects => _selectedSubject?.name ?? 'Matérias',
      _HomePage.videos => 'Videoaulas',
      _HomePage.activities => 'Atividades',
      _HomePage.profile => 'Meu perfil',
      _HomePage.settings => 'Configurações',
      _HomePage.about => 'Sobre o PhyLabs',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle),
        actions: [
          AnimatedBuilder(
            animation: widget.settings,
            builder: (context, _) {
              final profilePhoto = _decodeProfilePhoto(
                widget.settings.profilePhotoBase64,
              );
              return IconButton(
                tooltip: 'Meu perfil',
                onPressed: () => setState(() => _page = _HomePage.profile),
                icon: CircleAvatar(
                  radius: 17,
                  backgroundColor: context.appRaisedColor,
                  backgroundImage: profilePhoto == null
                      ? null
                      : MemoryImage(profilePhoto),
                  child: profilePhoto == null
                      ? Text(
                          _nameInitials(name),
                          style: TextStyle(
                            color: context.appAccentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: AppColors.deepBlue),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Image.asset(
                      'assets/images/phylabs_icon_transparente.png',
                      height: 50,
                      width: 50,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'PhyLabs',
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: AppColors.text),
                    ),
                  ],
                ),
              ),
              _drawerItem('Início', Icons.home_outlined, _HomePage.welcome),
              _drawerItem(
                'Matérias',
                Icons.science_outlined,
                _HomePage.subjects,
              ),
              _drawerItem(
                'Videoaulas',
                Icons.play_circle_outline,
                _HomePage.videos,
              ),
              _drawerItem(
                'Atividades',
                Icons.assignment_outlined,
                _HomePage.activities,
              ),
              const Divider(),
              _drawerItem(
                'Meu perfil',
                Icons.person_outline,
                _HomePage.profile,
              ),
              _drawerItem(
                'Configurações',
                Icons.settings_outlined,
                _HomePage.settings,
              ),
              _drawerItem('Sobre', Icons.info_outline, _HomePage.about),
            ],
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: switch (_page) {
          _HomePage.welcome => _WelcomePage(
            key: const ValueKey(_HomePage.welcome),
            name: name,
            settings: widget.settings,
            onOpenVideos: _openVideoLesson,
            onOpenActivities: _openActivity,
          ),
          _HomePage.subjects =>
            _selectedSubject == null
                ? SubjectsScreen(
                    key: const ValueKey('subjects-list'),
                    subjects: physicsSubjects,
                    settings: widget.settings,
                    onSelectSubject: (subject) =>
                        setState(() => _selectedSubject = subject),
                  )
                : SubjectLessonsScreen(
                    key: ValueKey(_selectedSubject!.name),
                    subject: _selectedSubject!,
                    settings: widget.settings,
                    onBack: () => setState(() => _selectedSubject = null),
                  ),
          _HomePage.videos => VideoLessonsScreen(
            key: ValueKey('videos-$_initialLessonKey'),
            settings: widget.settings,
            initialLessonKey: _initialLessonKey,
          ),
          _HomePage.activities => ActivitiesScreen(
            key: ValueKey(_HomePage.activities),
            settings: widget.settings,
            initialActivityName: _pendingActivityName,
          ),
          _HomePage.profile => ProfileScreen(
            key: const ValueKey(_HomePage.profile),
            name: name,
            settings: widget.settings,
            onSaveName: (newName) async {
              await widget.settings.setStudentName(newName);
              if (mounted) setState(() => _nameOverride = newName);
            },
            onOpenSettings: _openSettings,
          ),
          _HomePage.settings => SettingsScreen(
            key: ValueKey(_HomePage.settings),
            settings: widget.settings,
          ),
          _HomePage.about => const AboutScreen(key: ValueKey(_HomePage.about)),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science),
            label: 'Matérias',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Atividades',
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(String label, IconData icon, _HomePage page) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: _page == page,
      onTap: () => _selectPage(page),
    );
  }

  void _openSettings() {
    setState(() {
      _page = _HomePage.settings;
      _pendingActivityName = null;
      _initialLessonKey = null;
    });
  }
}

Uint8List? _decodeProfilePhoto(String? encodedPhoto) {
  if (encodedPhoto == null || encodedPhoto.isEmpty) return null;
  try {
    return base64Decode(encodedPhoto);
  } on FormatException {
    return null;
  }
}

String _nameInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'E';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return '$first$last'.toUpperCase();
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.name,
    required this.settings,
    required this.onOpenVideos,
    required this.onOpenActivities,
    super.key,
  });

  final String name;
  final AppSettingsController settings;
  final ValueChanged<String> onOpenVideos;
  final ValueChanged<String> onOpenActivities;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final lessons = [
          for (final subject in physicsSubjects)
            for (final title in subject.lessons) (subject, title),
        ];
        final total = lessons.length + activityCatalog.length;
        final completed =
            settings.completedLessonCount + settings.completedActivityCount;
        final progress = total == 0 ? 0.0 : completed / total;
        final suggested = lessons.firstWhere(
          (entry) => !settings.completedLessonKeys.contains(
            '${entry.$1.name}::${entry.$2}',
          ),
          orElse: () => lessons.first,
        );
        final recentKey = settings.lastOpenedLessonKey;
        final isResuming =
            recentKey != null &&
            !settings.completedLessonKeys.contains(recentKey);
        final recent = !isResuming
            ? suggested
            : lessons.firstWhere(
                (entry) => '${entry.$1.name}::${entry.$2}' == recentKey,
                orElse: () => suggested,
              );
        final currentActivity = activityCatalog.firstWhere(
          (activity) =>
              !settings.completedActivityKeys.contains(activity.subjectName),
          orElse: () => activityCatalog.first,
        );
        final allLessonsCompleted =
            settings.completedLessonCount >= lessons.length;
        final allActivitiesCompleted =
            settings.completedActivityCount >= activityCatalog.length;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Olá, $name',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pronto para descobrir algo novo hoje?',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.appPanelColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.blue.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Seu progresso',
                          style: TextStyle(
                            color: context.appPrimaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$completed',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                              ).copyWith(color: context.appAccentColor),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Text(
                                ' de $total conteúdos concluídos',
                                style: TextStyle(color: context.appMutedText),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(8),
                          ),
                          backgroundColor: context.appProgressTrack,
                          color: context.appAccentColor,
                        ),
                        const SizedBox(height: 9),
                        Text(
                          '${(progress * 100).round()}% da trilha concluída',
                          style: TextStyle(
                            color: context.appMutedText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    isResuming ? 'Continue de onde parou' : 'Comece por aqui',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: context.appPrimaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ContinueTile(
                    iconPath: recent.$1.iconAsset,
                    title: recent.$2,
                    subtitle: 'Videoaula  ·  ${recent.$1.name}',
                    actionLabel: allLessonsCompleted
                        ? 'Revisar videoaula'
                        : isResuming
                        ? 'Retomar videoaula'
                        : 'Começar videoaula',
                    onTap: () =>
                        onOpenVideos('${recent.$1.name}::${recent.$2}'),
                  ),
                  const SizedBox(height: 10),
                  _ContinueTile(
                    iconPath: physicsSubjects
                        .firstWhere(
                          (subject) =>
                              subject.name == currentActivity.subjectName,
                        )
                        .iconAsset,
                    title: currentActivity.subjectName,
                    subtitle: currentActivity.summary,
                    actionLabel: allActivitiesCompleted
                        ? 'Revisar desafio'
                        : 'Praticar agora',
                    onTap: () => onOpenActivities(currentActivity.subjectName),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContinueTile extends StatelessWidget {
  const _ContinueTile({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final String iconPath;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: context.appPanelColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.blue.withValues(alpha: 0.28)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Image.asset(iconPath, height: 46, width: 46),
        title: Text(title, style: TextStyle(color: context.appPrimaryText)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.appMutedText),
            ),
            const SizedBox(height: 3),
            Text(
              actionLabel,
              style: TextStyle(
                color: context.appAccentColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward, color: context.appAccentColor),
        onTap: onTap,
      ),
    );
  }
}
