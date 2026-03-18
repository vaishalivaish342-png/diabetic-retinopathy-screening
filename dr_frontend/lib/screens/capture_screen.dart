import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import 'patient_detail_screen.dart';

class CaptureScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const CaptureScreen({super.key, required this.patientId, required this.patientName});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool isScreening = false;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source, imageQuality: 85);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null) return;
    
    setState(() => isScreening = true);
    try {
      final result = await ApiService.uploadAndScreen(widget.patientId, _image!.path);
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PatientDetailScreen(
              patientId: widget.patientId,
              patientName: widget.patientName,
              result: result,
              localImagePath: _image!.path,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().contains('quality') 
              ? 'Poor image quality. Please retake the image.' 
              : 'Error connecting to server. $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
        setState(() => _image = null); // Force retake
      }
    } finally {
      if (mounted) setState(() => isScreening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Capture Retina - ${widget.patientName}')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_image != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_image!, height: 300, fit: BoxFit.cover),
                ),
                const SizedBox(height: 24),
                isScreening 
                  ? Column(
                      children: const [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('AI Analyzing Retina...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
                      ],
                    )
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.analytics),
                      label: const Text('Analyze Image', style: TextStyle(fontSize: 18)),
                      onPressed: _analyzeImage,
                    ),
                const SizedBox(height: 16),
                if (!isScreening)
                  TextButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retake Image'),
                    onPressed: () => setState(() => _image = null),
                  ),
              ] else ...[
                const Icon(Icons.remove_red_eye, size: 100, color: Colors.grey),
                const SizedBox(height: 24),
                const Text('Please capture the patient\'s retina', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Open Camera'),
                  onPressed: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Pick from Gallery'),
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
