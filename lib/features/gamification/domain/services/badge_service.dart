class AchievementBadge {
  final String id;
  final String title;
  final String description;
  final String iconEmoji;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconEmoji,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  AchievementBadge copyWith({bool? isUnlocked, DateTime? unlockedAt}) {
    return AchievementBadge(
      id: id,
      title: title,
      description: description,
      iconEmoji: iconEmoji,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}

/// 100% Offline Milestone Badges Service.
class BadgeService {
  final List<AchievementBadge> _allBadges = [
    AchievementBadge(
      id: 'privacy_guardian',
      title: 'Privacy Guardian',
      description: 'Audited physical Hive storage & verified 0% network leaks.',
      iconEmoji: '🛡️',
      isUnlocked: true,
      unlockedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    AchievementBadge(
      id: 'morning_architect',
      title: 'Morning Focus Architect',
      description: 'Completed a deep architecture module during the Morning Focus Window.',
      iconEmoji: '🌅',
      isUnlocked: true,
      unlockedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AchievementBadge(
      id: 'sprint_finisher',
      title: 'Sprint Finisher',
      description: 'Successfully submitted an urgent target under a 24-hour deadline.',
      iconEmoji: '⚡',
      isUnlocked: true,
      unlockedAt: DateTime.now(),
    ),
    const AchievementBadge(
      id: 'sm2_master',
      title: 'SM-2 Memory Master',
      description: 'Consolidated long-term recall using SuperMemo spaced repetition intervals.',
      iconEmoji: '🧠',
      isUnlocked: false,
    ),
    const AchievementBadge(
      id: 'ai_synthesizer',
      title: 'AI Synthesizer',
      description: 'Generated 3-minute micro-bites from custom raw notes using local NLP.',
      iconEmoji: '🤖',
      isUnlocked: false,
    ),
    const AchievementBadge(
      id: 'audio_scholar',
      title: 'Audio Scholar',
      description: 'Completed a hands-free study walk with the Smart Voice Reader.',
      iconEmoji: '🎧',
      isUnlocked: false,
    ),
    const AchievementBadge(
      id: 'streak_titan',
      title: '7-Day Streak Titan',
      description: 'Maintained uninterrupted study sessions for 7 consecutive days.',
      iconEmoji: '🔥',
      isUnlocked: false,
    ),
  ];

  List<AchievementBadge> getBadges() => List.unmodifiable(_allBadges);

  List<AchievementBadge> getAllBadges() => getBadges();

  int get unlockedCount => _allBadges.where((b) => b.isUnlocked).length;
}
