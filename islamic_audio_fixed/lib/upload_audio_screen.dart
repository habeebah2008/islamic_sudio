import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'audio_player_screen.dart';

class UploadAudioScreen extends StatefulWidget {
  const UploadAudioScreen({super.key});

  @override
  State<UploadAudioScreen> createState() => _UploadAudioScreenState();
}

class _UploadAudioScreenState extends State<UploadAudioScreen> {
  File? audioFile;
  bool uploading = false;
  final titleController = TextEditingController();

  Future pickAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null) {
      setState(() {
        audioFile = File(result.files.single.path!);
      });
    }
  }

  Future uploadAudio() async {
    if (audioFile == null || titleController.text.isEmpty) return;

    setState(() => uploading = true);

    final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final ref = FirebaseStorage.instance.ref('audios/$fileName.mp3');

    await ref.putFile(audioFile!);
    final url = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('audios').add({
      'title': titleController.text,
      'url': url,
      'approved': true, // set false if admin moderation
      'createdAt': Timestamp.now(),
    });

    setState(() {
      uploading = false;
      audioFile = null;
      titleController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Audio uploaded successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Islamic Audio')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Audio Title',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: pickAudio,
              child: const Text('Pick Audio'),
            ),
            if (audioFile != null)
              const Text('Audio selected'),
            const SizedBox(height: 20),
            uploading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: uploadAudio,
                    child: const Text('Upload'),
                  ),
            const SizedBox(height: 30),
            Expanded(child: AudioList()),
          ],
        ),
      ),
    );
  }
}
