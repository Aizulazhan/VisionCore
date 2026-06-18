class SectionModel {
  final int sectionId;
  final String sectionName;
  final String lectureSchedule;
  final String? labSchedule;
  final String venue;

  SectionModel({
    required this.sectionId,
    required this.sectionName,
    required this.lectureSchedule,
    this.labSchedule,
    required this.venue,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      sectionId: int.parse(json['section_id'].toString()),
      sectionName: json['section_name'],
      lectureSchedule: json['lecture_schedule'],
      labSchedule: json['lab_schedule'],
      venue: json['venue'],
    );
  }
}