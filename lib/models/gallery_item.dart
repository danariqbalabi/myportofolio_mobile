import 'package:json_annotation/json_annotation.dart';

part 'gallery_item.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class GalleryItem {
  const GalleryItem({
    this.id,
    required this.title,
    required this.year,
    required this.image,
    this.caption = '',
    this.category = '',
    this.location = '',
    this.featured = false,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  @JsonKey(includeToJson: false)
  final int? id;
  final String title;
  final int year;
  final String image;
  @JsonKey(defaultValue: '')
  final String caption;
  @JsonKey(defaultValue: '')
  final String category;
  @JsonKey(defaultValue: '')
  final String location;
  @JsonKey(defaultValue: false)
  final bool featured;
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String starredByNames;

  factory GalleryItem.fromJson(Map<String, dynamic> json) =>
      _$GalleryItemFromJson(json);

  Map<String, dynamic> toJson() => _$GalleryItemToJson(this);
}
