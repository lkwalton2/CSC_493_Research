
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const VoiceGuardApp());
}

class VoiceGuardApp extends StatelessWidget {
  const VoiceGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VoiceGuard',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1224),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF657DEB),
          brightness: Brightness.dark,
        ),
      ),
      home: const VoiceGuardHome(),
    );
  }
}

class VoiceGuardHome extends StatefulWidget {
  const VoiceGuardHome({super.key});

  @override
  State<VoiceGuardHome> createState() => _VoiceGuardHomeState();
}

class _VoiceGuardHomeState extends State<VoiceGuardHome> {
  // Lambda API
  final String apiUrl = 'http://152.13.116.141:8001/detect';

  PlatformFile? selectedFile;
  

  bool isAnalyzing = false;

  Map<String, dynamic>? detectionResult;

  static const Color navy = Color(0xFF0B1224);
  static const Color cardColor = Color(0xFF172342);
  static const Color blue = Color(0xFF657DEB);
  static const Color lightBlue = Color(0xFFAFC5FF);
  static const Color mutedText = Color(0xFF91A4CC);

  // SELECT AUDIO FILE
  Future<void> pickAudioFile() async {
  try {
    final files = await FilePicker.pickFiles(
      type: FileType.audio,
    );

    if (files.isEmpty) return;

    final file = files.first;

if (!mounted) return;

setState(() {
  selectedFile = file;
  detectionResult = null;
});
  } catch (e) {
    showMessage('Could not select audio file: $e');
  }
}

  // FORMAT FILE SIZE
  String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }

  // CONVERT SCORE TO DOUBLE
  double getScore(dynamic score) {
    final value = double.tryParse(score.toString()) ?? 0.0;
    return value.clamp(0.0, 1.0).toDouble();
  }

  // SEND AUDIO TO LAMBDA
  Future<void> analyzeAudio() async {
    if (selectedFile == null) return;

    setState(() {
      isAnalyzing = true;
      detectionResult = null;
    });

    try {
      final audioBytes = await selectedFile!.readAsBytes();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(apiUrl),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          audioBytes,
          filename: selectedFile!.name,
        ),
      );

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (!mounted) return;

        setState(() {
          detectionResult = Map<String, dynamic>.from(result);
        });
      } else {
        showMessage('Server error: ${response.statusCode}');
      }
    } catch (e) {
      showMessage('Analysis failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          isAnalyzing = false;
        });
      }
    }
  }

  // DISPLAY MESSAGES
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF26385E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeader(),
              const SizedBox(height: 25),
              buildHero(),
              const SizedBox(height: 25),
              buildUploadSection(),
              const SizedBox(height: 22),
              if (detectionResult != null) buildResults(),
              const SizedBox(height: 25),
              buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget buildHeader() {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF536FEA),
                Color(0xFF9675F5),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.graphic_eq_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'VOICEGUARD',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'AI AUDIO INTELLIGENCE',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 9,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF173D39),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF287B68),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.circle,
                color: Color(0xFF58C9A5),
                size: 8,
              ),
              SizedBox(width: 6),
              Text(
                'ONLINE',
                style: TextStyle(
                  color: Color(0xFF75DDBB),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // HERO SECTION
  Widget buildHero() {
    const heights = [
      16.0, 27.0, 38.0, 20.0, 45.0,
      30.0, 55.0, 24.0, 40.0, 60.0,
      32.0, 48.0, 25.0, 56.0, 35.0,
      18.0, 42.0, 29.0, 52.0, 23.0,
      39.0, 18.0, 34.0, 25.0, 15.0,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1B2C55),
            Color(0xFF172342),
            Color(0xFF27234F),
          ],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFF34466F),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VOICE AUTHENTICITY',
            style: TextStyle(
              color: lightBlue,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Hear beyond\nthe voice.',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              height: 1.15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Analyze audio recordings and identify '
            'potentially AI-generated speech.',
            style: TextStyle(
              color: Color(0xFFA8B7D5),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 25),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(heights.length, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: heights[index],
                  width: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFA58AFF),
                        Color(0xFF657DEB),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // AUDIO UPLOAD SECTION
  Widget buildUploadSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF2D3C61),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.audio_file_rounded,
                color: lightBlue,
                size: 22,
              ),
              SizedBox(width: 10),
              Text(
                'Audio analysis',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          InkWell(
            onTap: isAnalyzing ? null : pickAudioFile,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFF223253),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selectedFile != null
                      ? blue
                      : const Color(0xFF3B4C70),
                ),
              ),
              child: selectedFile == null
                  ? const Column(
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          size: 38,
                          color: lightBlue,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Select an audio recording',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Tap here to browse your files',
                          style: TextStyle(
                            color: mutedText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF354A79),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.music_note_rounded,
                            color: lightBlue,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedFile!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Audio file selected',
                                style: const TextStyle(
                                  color: mutedText,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF58C9A5),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 17),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: selectedFile == null || isAnalyzing
                  ? null
                  : analyzeAudio,
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                disabledBackgroundColor: const Color(0xFF354466),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: isAnalyzing
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 19,
                          width: 19,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Analyzing recording...'),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.graphic_eq_rounded),
                        SizedBox(width: 10),
                        Text(
                          'Analyze recording',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Powered by DF-Arena AI detection',
              style: TextStyle(
                color: mutedText,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DETECTION RESULTS
  Widget buildResults() {
    final prediction =
        detectionResult!['prediction'].toString().toLowerCase();

    final isSpoof = prediction == 'spoof';

    final spoofScore = getScore(
      detectionResult!['spoof_score'],
    );

    final bonafideScore = getScore(
      detectionResult!['bonafide_score'],
    );

    final resultColor = isSpoof
        ? const Color(0xFFF16D83)
        : const Color(0xFF58C9A5);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF2D3C61),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detection report',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: resultColor.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isSpoof ? 'SPOOF DETECTED' : 'BONAFIDE',
                  style: TextStyle(
                    color: resultColor,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Icon(
            isSpoof
                ? Icons.warning_amber_rounded
                : Icons.verified_rounded,
            color: resultColor,
            size: 45,
          ),
          const SizedBox(height: 12),
          Text(
            isSpoof ? 'AI-generated voice' : 'Human voice',
            style: TextStyle(
              color: resultColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Model prediction scores',
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 23),
          buildScoreBar(
            label: 'AI-generated',
            score: spoofScore,
            color: const Color(0xFFF16D83),
          ),
          const SizedBox(height: 20),
          buildScoreBar(
            label: 'Human speech',
            score: bonafideScore,
            color: const Color(0xFF58C9A5),
          ),
          const SizedBox(height: 20),
          const Divider(
            color: Color(0xFF354466),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.insert_drive_file_outlined,
                color: mutedText,
                size: 17,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  detectionResult!['filename']?.toString() ??
                      selectedFile?.name ??
                      'Audio recording',
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Note: Model predictions are estimates, not proof '
            'of whether a voice is AI-generated or human.',
            style: TextStyle(
              color: mutedText,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // SCORE PROGRESS BAR
  Widget buildScoreBar({
    required String label,
    required double score,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFD7E0F4),
                fontSize: 13,
              ),
            ),
            Text(
              '${(score * 100).toStringAsFixed(2)}%',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: score,
            minHeight: 9,
            backgroundColor: const Color(0xFF354466),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  // FOOTER
  Widget buildFooter() {
    return Column(
      children: [
        const Divider(
          color: Color(0xFF253454),
        ),
        const SizedBox(height: 15),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shield_outlined,
              color: mutedText,
              size: 16,
            ),
            SizedBox(width: 7),
            Text(
              'VOICEGUARD',
              style: TextStyle(
                color: mutedText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        const Text(
          'AI Voice Detection Research Project',
          style: TextStyle(
            color: mutedText,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
