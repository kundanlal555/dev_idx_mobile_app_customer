class MediaModel {
  final int? id;
  final String fileName;
  final String fileUrl;

  MediaModel({required this.id, required this.fileName, required this.fileUrl});

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(
      id: json['id'],
      fileName: json['file_name'] ?? 'N/A',
      fileUrl: json['file_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_name": fileName,
    "file_url": fileUrl,
  };
}
