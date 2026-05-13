import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../cubit/scan_cubit.dart';
import '../cubit/scan_state.dart';
import '../../../../injection_container.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      if (mounted) {
        context.read<ScanCubit>().scanImage(File(image.path));
      }
    }
  }

  Future<void> _pickPDF(BuildContext context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      if (mounted) {
        context.read<ScanCubit>().scanImage(File(result.files.single.path!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ScanCubit>(),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Scan Question Paper'),
          ),
          body: BlocConsumer<ScanCubit, ScanState>(
            listener: (context, state) {
              state.maybeWhen(
                success: (questions) {
                  // Show list of questions extracted
                },
                error: (message) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );
                },
                orElse: () {},
              );
            },
            builder: (context, state) {
              return state.maybeWhen(
                loading: () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Analyzing Question Paper...'),
                    ],
                  ),
                ),
                success: (questions) => _buildQuestionList(context, questions),
                orElse: () => _buildInitialView(context),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildInitialView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.document_scanner, size: 100, color: Colors.deepPurple.withOpacity(0.5)),
          const SizedBox(height: 24),
          const Text(
            'Select an option to scan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLargeButton(
                context,
                'Camera',
                Icons.camera_alt,
                () => _pickImage(context, ImageSource.camera),
              ),
              const SizedBox(width: 20),
              _buildLargeButton(
                context,
                'Gallery',
                Icons.photo_library,
                () => _pickImage(context, ImageSource.gallery),
              ),
              const SizedBox(width: 20),
              _buildLargeButton(
                context,
                'PDF',
                Icons.picture_as_pdf,
                () => _pickPDF(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLargeButton(BuildContext context, String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildQuestionList(BuildContext context, List<dynamic> questions) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: questions.length,
      itemBuilder: (context, index) {
        final question = questions[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.deepPurple,
              child: Text(
                question.questionNumber ?? (index + 1).toString(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              question.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: const Text('Tap to get AI answer'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              context.push('/answer-details', extra: {
                'questionText': question.text,
                'questionId': question.id,
              });
            },
          ),
        );
      },
    );
  }
}
