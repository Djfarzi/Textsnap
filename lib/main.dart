
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() {
  runApp(const TextSnapApp());
}

class TextSnapApp extends StatelessWidget {
  const TextSnapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TEXTSNAP',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101827),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker picker = ImagePicker();
  final TextRecognizer recognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  String extractedText = '';
  bool isLoading = false;

  Future<void> scanImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(source: source);

      if (image == null) return;

      setState(() {
        isLoading = true;
        extractedText = '';
      });

      final inputImage = InputImage.fromFilePath(image.path);
      final result = await recognizer.processImage(inputImage);

      if (!mounted) return;

      setState(() {
        extractedText = result.text.isEmpty
            ? 'No text found. Try another picture.'
            : result.text;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        extractedText = 'Scanning failed. Please try again.';
      });
    }
  }

  Future<void> copyText() async {
    if (extractedText.isEmpty) return;

    await Clipboard.setData(
      ClipboardData(text: extractedText),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Text copied!')),
    );
  }

  @override
  void dispose() {
    recognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'TEXTSNAP',
          style: TextStyle(
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 25),
              const Icon(
                Icons.document_scanner,
                size: 85,
                color: Colors.cyanAccent,
              ),
              const SizedBox(height: 18),
              const Text(
                'See it. Scan it. Copy it.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Turn pictures into editable text.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 35),
              ElevatedButton.icon(
                onPressed: isLoading
                    ? null
                    : () => scanImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose Image'),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: isLoading
                    ? null
                    : () => scanImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
              ),
              const SizedBox(height: 30),
              if (isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: Colors.cyanAccent,
                  ),
                ),
              if (extractedText.isNotEmpty) ...[
                const Text(
                  'EXTRACTED TEXT',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: TextEditingController(
                    text: extractedText,
                  ),
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Your scanned text appears here',
                  ),
                  onChanged: (value) {
                    extractedText = value;
                  },
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: copyText,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Text'),
                ),
              ],
              const SizedBox(height: 30),
              const Text(
                'TEXTSNAP • FREE FOREVER',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
