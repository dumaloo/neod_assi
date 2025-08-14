import 'dart:convert';

List<RangeSectionModel> rangeSectionModelFromJson(String str) =>
    List<RangeSectionModel>.from(
        json.decode(str).map((x) => RangeSectionModel.fromJson(x)));

String rangeSectionModelToJson(List<RangeSectionModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class RangeSectionModel {
  final String range;
  final String meaning;
  final String color;

  RangeSectionModel({
    required this.range,
    required this.meaning,
    required this.color,
  });

  RangeSectionModel copyWith({
    String? range,
    String? meaning,
    String? color,
  }) =>
      RangeSectionModel(
        range: range ?? this.range,
        meaning: meaning ?? this.meaning,
        color: color ?? this.color,
      );

  factory RangeSectionModel.fromJson(Map<String, dynamic> json) =>
      RangeSectionModel(
        range: json["range"],
        meaning: json["meaning"],
        color: json["color"],
      );

  Map<String, dynamic> toJson() => {
        "range": range,
        "meaning": meaning,
        "color": color,
      };
}
