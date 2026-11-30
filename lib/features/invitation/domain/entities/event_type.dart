import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';

/// Event type model from API
class EventType extends Equatable {
  final int? id; // null for custom type
  final String name;
  final String nameAr;
  final String? iconUrl;
  final String? emoji;
  final List<Color>? gradientColors;

  /// Occasion group this type belongs to (null for client-made custom types).
  final int? groupId;

  /// Backend `is_custom` flag (a client-created type that has a real id).
  final bool isClientCustom;

  /// Backend slug (wedding, graduation, opening…); drives the title suggestion.
  final String? slug;

  /// Business-style types (workshops, conferences): an end time, and they may
  /// last several days.
  final bool hasEndTime;

  const EventType({
    this.id,
    required this.name,
    required this.nameAr,
    this.iconUrl,
    this.emoji,
    this.gradientColors,
    this.groupId,
    this.isClientCustom = false,
    this.slug,
    this.hasEndTime = false,
  });

  bool get isCustom => id == null;

  /// Check if this event type is a marriage/engagement type
  bool get isMarriageOrEngagement {
    final nameLower = name.toLowerCase();
    return nameLower.contains('wedding') ||
        nameLower.contains('marriage') ||
        nameLower.contains('engagement') ||
        nameAr.contains('زفاف') ||
        nameAr.contains('خطوبة');
  }

  /// Create custom event type
  factory EventType.custom(String name) {
    return EventType(
      id: null,
      name: name,
      nameAr: name,
      emoji: '➕',
      gradientColors: const [AppColors.purple600, AppColors.pink600],
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    nameAr,
    iconUrl,
    emoji,
    gradientColors,
    groupId,
    isClientCustom,
    slug,
    hasEndTime,
  ];
}
