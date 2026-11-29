import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// id, title, description, category, thumbnail, started_at, ended_at,
/// plus field read-only (category_display, thumbnail_url, is_ongoing,
/// star_count, is_starred, starred_by_names).
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.category,
    this.thumbnail,
    this.startedAt,
    this.endedAt,
    this.id,
    this.categoryDisplay = '',
    this.thumbnailUrl = '',
    this.isOngoing = false,
    this.starCount = 0,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// UUID dibuat oleh Django, jadi tidak ikut dikirim saat POST.
  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;

  /// Salah satu dari: internship, research, volunteer, part-time, full-time, freelance.

  final String category;

  /// URL gambar opsional. Dikirim null kalau tidak di isi.
  final String? thumbnail;

  /// Django DateTimeField (JSON key: started_at / ended_at), boleh null.
  final DateTime? startedAt;
  final DateTime? endedAt;

  // untuk yang sifatnya readonly

  /// Label kategori yang mudah dibaca, misalnya "Full-Time".
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;

  /// URL gambar yang sudah diolah server (link Google Drive -> thumbnail).
  @JsonKey(includeToJson: false, defaultValue: '')
  final String thumbnailUrl;

  /// True jika experience belum selesai (ended_at kosong / di masa depan).
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
