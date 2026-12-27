
// lib/features/library/data/models/folder_model.dart
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';

class FolderModel extends FolderEntity {
  const FolderModel({
    required super.id,
    required super.name,
    required super.documentCount,
  });

  factory FolderModel.fromJson(Map<String, dynamic> json) => FolderModel(
    id: json['id'] as String,
    name: json['name'] as String,
    documentCount: json['document_count'] as int? ?? 0,
  );
}
