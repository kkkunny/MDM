import 'package:flutter/material.dart';
import 'package:mdm/configs/theme.dart';

/// 文件类型对应的图标与主色
class FileStyle {
  final IconData icon;
  final Color color;

  const FileStyle(this.icon, this.color);
}

class IconHelper {
  static FileStyle getFileStyle(String fileName) {
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
    return switch (ext) {
      'iso' || 'img' => const FileStyle(Icons.album_rounded, kPrimary),
      'mp4' || 'mkv' || 'avi' || 'mov' || 'wmv' || 'flv' =>
        const FileStyle(Icons.play_arrow_rounded, Color(0xFFF06A6A)),
      'zip' || 'rar' || '7z' || 'tar' || 'gz' =>
        const FileStyle(Icons.folder_zip_rounded, Color(0xFFA855F7)),
      'exe' || 'dmg' || 'pkg' || 'msi' => const FileStyle(Icons.install_desktop_rounded, kPrimary),
      'pdf' => const FileStyle(Icons.picture_as_pdf_rounded, Color(0xFFEF4444)),
      'mp3' || 'wav' || 'flac' || 'ape' =>
        const FileStyle(Icons.music_note_rounded, Color(0xFF8B5CF6)),
      'jpg' || 'jpeg' || 'png' || 'gif' || 'webp' =>
        const FileStyle(Icons.image_rounded, Color(0xFF22B8CF)),
      'torrent' => const FileStyle(Icons.travel_explore_rounded, kSuccess),
      _ => const FileStyle(Icons.insert_drive_file_rounded, kPrimary),
    };
  }

  static IconData getFileIcon(String fileName) => getFileStyle(fileName).icon;

  /// 上传/做种任务使用统一构图，颜色随文件类型
  static FileStyle getUploadStyle(String fileName) =>
      FileStyle(Icons.upload_rounded, getFileStyle(fileName).color);
}
