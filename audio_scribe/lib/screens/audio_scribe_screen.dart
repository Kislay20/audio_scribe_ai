import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/result_card.dart';
import '../widgets/audio_upload_section.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class AudioScribeScreen extends StatefulWidget {
  const AudioScribeScreen({super.key});

  @override
  State<AudioScribeScreen> createState() => _AudioScribeScreenState();
}

class _AudioScribeScreenState extends State<AudioScribeScreen> {
  File? selectedFile;
  bool isLoading = false;
  String? transcript;
  String? summary;

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      setState(() => selectedFile = File(result.files.single.path!));
    }
  }

  Future<void> _uploadAudio() async {
    if (selectedFile == null) return;

    setState(() {
      isLoading = true;
      transcript = null;
      summary = null;
    });

    final uri = Uri.parse('https://0f2e778a1270.ngrok-free.app/process-audio');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('audio', selectedFile!.path));

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          transcript = data['transcript'];
          summary = data['summary'];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.reasonPhrase}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎙️ Audio Scribe'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              AudioUploadSection(
                selectedFile: selectedFile,
                onPickAudio: _pickAudio,
                onUploadAudio: _uploadAudio,
                isLoading: isLoading,
              ),
              const SizedBox(height: 30),

              if (isLoading)
                Column(
                  children: [
                    const SpinKitWave(color: Colors.indigo, size: 40),
                    const SizedBox(height: 10),
                    AnimatedTextKit(
                      animatedTexts: [
                        TypewriterAnimatedText(
                          'Processing your audio...',
                          textStyle: const TextStyle(fontSize: 16),
                          speed: const Duration(milliseconds: 60),
                        ),
                      ],
                      totalRepeatCount: 1,
                    ),
                  ],
                ),

              if (!isLoading && transcript != null && summary != null) ...[
                ResultCard(
                  title: '🗣️ Transcript',
                  content: transcript!,
                  color: Colors.indigo.shade50,
                ),
                const SizedBox(height: 20),
                ResultCard(
                  title: '🧠 Summary',
                  content: summary!,
                  color: Colors.green.shade50,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
