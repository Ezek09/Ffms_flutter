import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../api_services/api_service.dart';
import '../models/assignment_model.dart';

class WorkerReportScreen extends StatefulWidget {
  final int workerId;
  final String token;

  const WorkerReportScreen({
    super.key,
    required this.workerId,
    required this.token,
  });

  @override
  State<WorkerReportScreen> createState() => _WorkerReportScreenState();
}

class _WorkerReportScreenState extends State<WorkerReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _reasonController = TextEditingController();
  File? _image;
  bool _isSubmitting = false;

  List<AssignmentModel> _assignedPonds = [];
  AssignmentModel? _selectedPond;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchAssignedPonds();
  }

  Future<void> _fetchAssignedPonds() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final ponds = await apiService.getAssignedPonds(
        widget.workerId,
        widget.token,
      );
      setState(() {
        _assignedPonds = ponds;
        if (ponds.isNotEmpty) _selectedPond = ponds.first;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to fetch ponds: $e')));
    }
  }

  // ---------------- Pick Image ----------------
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
    }
  }

  // ---------------- Submit Report ----------------
  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPond == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a pond')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      Map<String, dynamic> payload = {
        "worker_id": widget.workerId,
        "pond_id": _selectedPond!.pond.id,
        "reason": _reasonController.text.trim(),
      };

      final success = await apiService.submitReport(
        payload,
        widget.token,
        imageFile: _image,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted successfully!')),
        );
        _reasonController.clear();
        setState(() {
          _image = null;
          _selectedPond = _assignedPonds.isNotEmpty
              ? _assignedPonds.first
              : null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit report')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Report'),
        backgroundColor: const Color(0xFF007BFF),
      ),
      body: _assignedPonds.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // ---------------- Pond Dropdown ----------------
                    DropdownButtonFormField<AssignmentModel>(
                      initialValue: _selectedPond,
                      decoration: const InputDecoration(
                        labelText: 'Select Pond',
                        border: OutlineInputBorder(),
                      ),
                      items: _assignedPonds
                          .map(
                            (pond) => DropdownMenuItem(
                              value: pond,
                              child: Text(pond.pond.name),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _selectedPond = val);
                      },
                      validator: (value) =>
                          value == null ? 'Please select a pond' : null,
                    ),
                    const SizedBox(height: 16),

                    // ---------------- Reason Input ----------------
                    TextFormField(
                      controller: _reasonController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Reason / Description',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Enter a reason'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // ---------------- Image Picker ----------------
                    Row(
                      children: [
                        _image != null
                            ? Image.file(
                                _image!,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey[300],
                                child: const Icon(Icons.image, size: 40),
                              ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload Image'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ---------------- Submit Button ----------------
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitReport,
                        child: _isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Submit Report'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
