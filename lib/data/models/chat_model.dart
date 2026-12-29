import 'dart:convert';
import 'dart:typed_data';
import 'lawyer_model.dart';

class DocumentScanResult {
  final String fileName;
  final Uint8List originalBytes;
  final Uint8List processedBytes;
  final int originalWidth;
  final int originalHeight;
  final int processedWidth;
  final int processedHeight;
  final double brightness;
  final double contrast;
  final double sharpness;
  final double textCoverage;
final String qualityLabel;
  final String detectedCategory;
  final List<String> pcdSteps;
  final String summary;
  final String text;
  /// Transparansi OCR dari backend (status, confidence, language, attempts).
  final Map<String, dynamic>? ocr;

const DocumentScanResult({
    required this.fileName,
    required this.originalBytes,
    required this.processedBytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.processedWidth,
    required this.processedHeight,
    required this.brightness,
    required this.contrast,
    required this.sharpness,
    required this.textCoverage,
    required this.qualityLabel,
    required this.detectedCategory,
    required this.pcdSteps,
    required this.summary,
    required this.text,
    this.ocr,
  });

  /// Bangun dari respons `POST /api/documents/scan` (backend PCD/OCR).
  factory DocumentScanResult.fromJson(Map<String, dynamic> j) {
    Uint8List? decode(String? b64) {
      if (b64 == null || b64.isEmpty) return null;
      try {
        return base64Decode(b64);
      } catch (_) {
        return null;
      }
    }

    final preview = decode(j['previewBase64'] as String?);
    final binary = decode(j['binaryBase64'] as String?);
    final steps = (j['pcdSteps'] as List? ?? const [])
        .map((e) => '$e')
        .toList(growable: false);
    return DocumentScanResult(
      fileName: '${j['fileName'] ?? 'dokumen'}',
      originalBytes: preview ?? binary ?? Uint8List(0),
      processedBytes: binary ?? preview ?? Uint8List(0),
      originalWidth: (j['originalWidth'] as num?)?.toInt() ?? 0,
      originalHeight: (j['originalHeight'] as num?)?.toInt() ?? 0,
      processedWidth: (j['width'] as num?)?.toInt() ?? 0,
      processedHeight: (j['height'] as num?)?.toInt() ?? 0,
      brightness: (j['brightness'] as num?)?.toDouble() ?? 0,
      contrast: (j['contrast'] as num?)?.toDouble() ?? 0,
      sharpness: (j['sharpness'] as num?)?.toDouble() ?? 0,
      textCoverage: (j['textCoverage'] as num?)?.toDouble() ?? 0,
      qualityLabel: '${j['qualityLabel'] ?? ''}',
      detectedCategory: '${j['detectedCategory'] ?? 'Dokumen pendukung kasus'}',
      pcdSteps: steps,
      summary: '${j['summary'] ?? ''}',
      text: '${j['text'] ?? ''}',
      ocr: j['ocr'] is Map ? Map<String, dynamic>.from(j['ocr'] as Map) : null,
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final bool hasLawyers;
  final DateTime createdAt;
  final DocumentScanResult? scan;
  final List<LawyerModel> lawyers;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.hasLawyers = false,
    DateTime? createdAt,
    this.scan,
    this.lawyers = const <LawyerModel>[],
  }) : createdAt = createdAt ?? DateTime.now();
}

class SavedChat {
  final String id;
  final String title;
  final String preview;
  final DateTime savedAt;

  const SavedChat({
    required this.id,
    required this.title,
    required this.preview,
    required this.savedAt,
  });

  factory SavedChat.fromJson(Map<String, dynamic> j) => SavedChat(
        id: '${j['id']}',
        title: '${j['title'] ?? 'Percakapan'}',
        preview: '${j['preview'] ?? j['updatedAt'] ?? ''}',
        savedAt: DateTime.tryParse('${j['savedAt'] ?? j['updatedAt'] ?? j['createdAt']}') ?? DateTime.now(),
      );
}

class NotificationModel {
  final String id;
  final String title;
  final String subtitle;
  final String time;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) {
    final created = DateTime.tryParse('${j['createdAt'] ?? ''}');
    String rel = '${j['time'] ?? ''}';
    if (rel.isEmpty && created != null) {
      final d = DateTime.now().difference(created);
      if (d.inMinutes < 60) {
        rel = '${d.inMinutes}m lalu';
      } else if (d.inHours < 24) {
        rel = '${d.inHours}j lalu';
      } else {
        rel = '${created.day}/${created.month}/${created.year}';
      }
    }
    return NotificationModel(
      id: '${j['id']}',
      title: '${j['title'] ?? ''}',
      subtitle: '${j['subtitle'] ?? j['body'] ?? ''}',
      time: rel,
      isRead: j['isRead'] == true || j['read'] == true,
    );
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(id: id, title: title, subtitle: subtitle, time: time, isRead: isRead ?? this.isRead);
}
