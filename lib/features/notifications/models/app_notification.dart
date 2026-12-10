import 'package:equatable/equatable.dart';

/// Persisted notification record stored in `notifications`.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    this.userId = 1,
    required this.category,
    required this.tag,
    this.tagAr = '',
    required this.title,
    this.titleAr = '',
    required this.body,
    this.bodyAr = '',
    required this.timeLabel,
    this.timeLabelAr = '',
    this.isRead = false,
    this.createdAt = '',
  });

  final int id;
  final int userId;
  final String category;
  final String tag;
  final String tagAr;
  final String title;
  final String titleAr;
  final String body;
  final String bodyAr;
  final String timeLabel;
  final String timeLabelAr;
  final bool isRead;
  final String createdAt;

  String displayTag({required bool isArabic}) =>
      (isArabic && tagAr.isNotEmpty) ? tagAr : tag;

  String displayTitle({required bool isArabic}) =>
      (isArabic && titleAr.isNotEmpty) ? titleAr : title;

  String displayBody({required bool isArabic}) =>
      (isArabic && bodyAr.isNotEmpty) ? bodyAr : body;

  String displayTime({required bool isArabic}) =>
      (isArabic && timeLabelAr.isNotEmpty) ? timeLabelAr : timeLabel;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      category: category,
      tag: tag,
      tagAr: tagAr,
      title: title,
      titleAr: titleAr,
      body: body,
      bodyAr: bodyAr,
      timeLabel: timeLabel,
      timeLabelAr: timeLabelAr,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory AppNotification.fromMap(Map<String, Object?> map) {
    return AppNotification(
      id: (map['id'] as int?) ?? 0,
      userId: (map['user_id'] as int?) ?? 1,
      category: (map['category'] as String?) ?? 'outfits',
      tag: (map['tag'] as String?) ?? '',
      tagAr: (map['tag_ar'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      titleAr: (map['title_ar'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      bodyAr: (map['body_ar'] as String?) ?? '',
      timeLabel: (map['time_label'] as String?) ?? '',
      timeLabelAr: (map['time_label_ar'] as String?) ?? '',
      isRead: ((map['is_read'] as int?) ?? 0) == 1,
      createdAt: (map['created_at'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        category,
        tag,
        tagAr,
        title,
        titleAr,
        body,
        bodyAr,
        timeLabel,
        timeLabelAr,
        isRead,
        createdAt,
      ];
}
