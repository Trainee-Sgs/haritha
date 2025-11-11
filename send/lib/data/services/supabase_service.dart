import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Uploads an audio file to Supabase Storage
  /// Returns the public URL of the uploaded file
  Future<String> uploadAudio(File file, String chatId) async {
    try {
      // Create a folder structure for better organization
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.m4a';
      final filePath = 'voices/$chatId/$fileName';

      // Upload to the bucket (e.g. 'voice_messages')
      await _supabase.storage.from('voice_messages').upload(filePath, file);

      // Get the public URL
      final publicUrl =
          _supabase.storage.from('voice_messages').getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      print('❌ Error uploading audio: $e');
      throw Exception('Audio upload failed');
    }
  }
}
