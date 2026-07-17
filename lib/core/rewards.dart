import 'package:flutter/material.dart';

class BadgeDefinition {
  const BadgeDefinition({
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String key;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
}

const badgeDefinitions = <BadgeDefinition>[
  BadgeDefinition(
    key: 'first_game',
    name: 'Premier pas',
    description: 'Terminer une première partie',
    icon: Icons.flag_rounded,
    color: Color(0xFF3A86FF),
  ),
  BadgeDefinition(
    key: 'correct_10',
    name: 'Apprenti',
    description: '10 bonnes réponses',
    icon: Icons.school_rounded,
    color: Color(0xFF00A896),
  ),
  BadgeDefinition(
    key: 'correct_50',
    name: 'Connaisseur',
    description: '50 bonnes réponses',
    icon: Icons.psychology_rounded,
    color: Color(0xFF6A4C93),
  ),
  BadgeDefinition(
    key: 'correct_100',
    name: 'Expert CIMA',
    description: '100 bonnes réponses',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFFFF9F1C),
  ),
  BadgeDefinition(
    key: 'correct_500',
    name: 'Maître du Code',
    description: '500 bonnes réponses',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFEF476F),
  ),
  BadgeDefinition(
    key: 'streak_3',
    name: 'Régulier',
    description: 'Série de 3 jours',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFFF7B00),
  ),
  BadgeDefinition(
    key: 'streak_7',
    name: 'Inarrêtable',
    description: 'Série de 7 jours',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFE63946),
  ),
  BadgeDefinition(
    key: 'perfect',
    name: 'Sans-faute',
    description: 'Une partie parfaite',
    icon: Icons.stars_rounded,
    color: Color(0xFFFFC300),
  ),
  BadgeDefinition(
    key: 'jackpot_5',
    name: 'Challenger',
    description: 'Atteindre le palier 5',
    icon: Icons.trending_up_rounded,
    color: Color(0xFF9C27B0),
  ),
  BadgeDefinition(
    key: 'millionaire',
    name: 'Millionnaire',
    description: 'Remporter le Jackpot',
    icon: Icons.emoji_events_rounded,
    color: Color(0xFFFFB703),
  ),
];

BadgeDefinition badgeByKey(String key) =>
    badgeDefinitions.firstWhere((badge) => badge.key == key);
