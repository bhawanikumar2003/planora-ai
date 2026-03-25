class AiCompanionProfile {
  const AiCompanionProfile({
    required this.assistantName,
    required this.tone,
    required this.style,
    required this.primaryGoal,
    required this.likesShortReplies,
    required this.feedbackScore,
  });

  final String assistantName;
  final String tone;
  final String style;
  final String primaryGoal;
  final bool likesShortReplies;
  final int feedbackScore;

  factory AiCompanionProfile.initial() {
    return const AiCompanionProfile(
      assistantName: 'Planora AI',
      tone: 'human',
      style: 'balanced',
      primaryGoal: 'event_help',
      likesShortReplies: false,
      feedbackScore: 0,
    );
  }

  AiCompanionProfile copyWith({
    String? assistantName,
    String? tone,
    String? style,
    String? primaryGoal,
    bool? likesShortReplies,
    int? feedbackScore,
  }) {
    return AiCompanionProfile(
      assistantName: assistantName ?? this.assistantName,
      tone: tone ?? this.tone,
      style: style ?? this.style,
      primaryGoal: primaryGoal ?? this.primaryGoal,
      likesShortReplies: likesShortReplies ?? this.likesShortReplies,
      feedbackScore: feedbackScore ?? this.feedbackScore,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'assistantName': assistantName,
      'tone': tone,
      'style': style,
      'primaryGoal': primaryGoal,
      'likesShortReplies': likesShortReplies,
      'feedbackScore': feedbackScore,
    };
  }

  factory AiCompanionProfile.fromMap(Map<String, dynamic> map) {
    return AiCompanionProfile(
      assistantName: (map['assistantName'] ?? 'Planora AI').toString(),
      tone: (map['tone'] ?? 'human').toString(),
      style: (map['style'] ?? 'balanced').toString(),
      primaryGoal: (map['primaryGoal'] ?? 'event_help').toString(),
      likesShortReplies: (map['likesShortReplies'] ?? false) as bool,
      feedbackScore: ((map['feedbackScore'] ?? 0) as num).toInt(),
    );
  }
}
