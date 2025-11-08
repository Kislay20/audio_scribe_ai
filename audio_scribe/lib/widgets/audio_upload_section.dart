import 'dart:io';
import 'package:flutter/material.dart';

class AudioUploadSection extends StatelessWidget {
  final File? selectedFile;
  final VoidCallback onPickAudio;
  final VoidCallback onUploadAudio;
  final bool isLoading;

  const AudioUploadSection({
    super.key,
    required this.selectedFile,
    required this.onPickAudio,
    required this.onUploadAudio,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          children: [
            Icon(Icons.audiotrack_rounded, color: Colors.indigo, size: 60),
            const SizedBox(height: 12),
            Text(
              selectedFile == null
                  ? "No audio selected"
                  : "Selected: ${selectedFile!.path.split('/').last}",
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : onPickAudio,
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Choose File', textAlign: TextAlign.center),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isLoading || selectedFile == null ? null : onUploadAudio,
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text('Process', textAlign: TextAlign.center),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            )

          ],
        ),
      ),
    );
  }
}
