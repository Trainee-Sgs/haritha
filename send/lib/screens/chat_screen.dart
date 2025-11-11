import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  final String chatId; // Unique chat room ID
  final String receiverName;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.receiverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final supabase = Supabase.instance.client;
  final recorder = AudioRecorder();
  final player = AudioPlayer();

  bool isRecording = false;
  String? recordPath;

  String get currentUserId => FirebaseAuth.instance.currentUser!.uid;

  // 🎙️ Start Recording with Permission
  Future<String> startRecording() async {
    final hasPermission = await recorder.hasPermission();
    if (!hasPermission) {
      throw 'Microphone permission denied';
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.m4a';

    await recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    return path;
  }

  // 🛑 Stop Recording
  Future<String?> stopRecording() async {
    return await recorder.stop();
  }

  // ☁️ Upload Audio to Supabase Storage
  Future<String> uploadToSupabase(String filePath) async {
    final file = File(filePath);
    final fileName =
        '${widget.chatId}_${DateTime.now().millisecondsSinceEpoch}.m4a';

    try {
      final response = await supabase.storage
          .from('voice_messages')
          .upload(fileName, file);

      if (response.isEmpty) throw 'Upload failed';

      return supabase.storage
          .from('voice_messages')
          .getPublicUrl(fileName);
    } catch (e) {
      debugPrint('Upload error: $e');
      rethrow;
    }
  }

  // 💬 Save Message Info in Supabase DB
  Future<void> sendVoiceMessage(String audioUrl) async {
    try {
      await supabase.from('messages').insert({
        'chat_id': widget.chatId,
        'sender_id': currentUserId,
        'type': 'voice',
        'url': audioUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error sending message: $e');
    }
  }

  // 🔊 Message Bubble UI
  Widget messageBubble(Map<String, dynamic> msg) {
    final isMe = msg['sender_id'] == currentUserId;

    if (msg['type'] == 'voice') {
      return Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isMe ? Colors.blue[300] : Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: const Icon(Icons.play_arrow),
            onPressed: () async {
              await player.setUrl(msg['url']);
              await player.play();
            },
          ),
        ),
      );
    }

    return const SizedBox();
  }

  // 🧩 Main UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.receiverName),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // 🔁 Realtime Supabase Stream for Messages
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('messages')
                  .stream(primaryKey: ['id'])
                  .eq('chat_id', widget.chatId)
                  .order('created_at'),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (_, i) => messageBubble(messages[i]),
                );
              },
            ),
          ),

          // 🎤 Mic Button
          Container(
            padding: const EdgeInsets.all(12),
            child: IconButton(
              icon: Icon(
                isRecording ? Icons.stop : Icons.mic,
                size: 34,
                color: isRecording ? Colors.black : Colors.red,
              ),
              onPressed: () async {
                try {
                  if (isRecording) {
                    final path = await stopRecording();
                    if (path != null) {
                      final url = await uploadToSupabase(path);
                      await sendVoiceMessage(url);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Voice message sent!')),
                      );
                    }
                  } else {
                    recordPath = await startRecording();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                } finally {
                  setState(() => isRecording = !isRecording);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
