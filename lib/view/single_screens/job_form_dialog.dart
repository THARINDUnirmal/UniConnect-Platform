import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:uniconnect_platform/models/job_model.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/cloudinary/cloudinary_service.dart';
import 'package:uniconnect_platform/services/firebase/firestore/job_firebase_services.dart';

class JobFormDialog extends StatefulWidget {
  final JobModel? job;

  const JobFormDialog({super.key, this.job});

  @override
  State<JobFormDialog> createState() => _JobFormDialogState();
}

class _JobFormDialogState extends State<JobFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController companyController;
  late final TextEditingController locationController;
  late final TextEditingController salaryController;
  late final TextEditingController descriptionController;
  late final TextEditingController applyUrlController;

  String selectedType = 'Full-time';

  XFile? selectedImage;
  String existingImage = '';

  bool isLoading = false;

  bool get isEditing => widget.job != null;

  final List<String> types = [
    'Full-time',
    'Part-time',
    'Internship',
    'Contract',
    'Freelance',
  ];

  @override
  void initState() {
    super.initState();

    final job = widget.job;

    nameController = TextEditingController(text: job?.jobName ?? '');
    companyController = TextEditingController(text: job?.companyName ?? '');
    locationController = TextEditingController(text: job?.jobLocation ?? '');
    salaryController = TextEditingController(text: job?.jobSalary ?? '');
    descriptionController = TextEditingController(
      text: job?.jobDescription ?? '',
    );
    applyUrlController = TextEditingController(text: job?.jobApplyUrl ?? '');

    selectedType = job?.jobType ?? 'Full-time';
    existingImage = job?.jobImageUrl ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    companyController.dispose();
    locationController.dispose();
    salaryController.dispose();
    descriptionController.dispose();
    applyUrlController.dispose();
    super.dispose();
  }

  // Pick image from gallery
  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );

    if (image != null && mounted) {
      setState(() => selectedImage = image);
    }
  }

  // Submit job (Create / Update)
  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!JobFirebaseServices.isLoggedIn) {
      showMessage('Please login to post a job.');
      return;
    }

    setState(() => isLoading = true);

    try {
      String imageUrl = existingImage;

      // Upload selected image to Cloudinary
      if (selectedImage != null) {
        final result = await CloudinaryService.uploadImage(selectedImage!);

        imageUrl = result['imageUrl']?.toString() ?? '';

        if (imageUrl.isEmpty) {
          throw Exception('Image upload failed.');
        }
      }

      final user = FirebaseAuth.instance.currentUser;

      if (user == null || user.isAnonymous) {
        throw Exception('Please login to post a job.');
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists || userDoc.data() == null) {
        throw Exception('Your user profile could not be found.');
      }

      final userData = UserModel.fromJson({
        ...userDoc.data()!,
        'userId': user.uid,
      });

      final job = JobModel(
        id: widget.job?.id ?? '',
        jobName: nameController.text.trim(),
        jobDescription: descriptionController.text.trim(),
        companyName: companyController.text.trim(),
        jobLocation: locationController.text.trim(),
        jobSalary: salaryController.text.trim(),
        jobType: selectedType,
        jobApplyUrl: applyUrlController.text.trim(),
        jobAddUserData: isEditing ? widget.job!.jobAddUserData : userData,
        jobAddedUserId: widget.job?.jobAddedUserId ?? user.uid,
        jobAddedDate: widget.job?.jobAddedDate ?? DateTime.now(),
        jobAddedTime: widget.job?.jobAddedTime ?? '',
        jobImageUrl: imageUrl,
        jobSavedCount: widget.job?.jobSavedCount ?? 0,
      );

      if (isEditing) {
        await JobFirebaseServices.updateJob(job);
      } else {
        await JobFirebaseServices.addJob(job);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  InputDecoration decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF38965C)),
      filled: true,
      fillColor: const Color(0xFFF5F8F5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget field(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: decoration(label, icon),
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return "$label is required";
              }
              return null;
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SizedBox(
        width: 520,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEditing ? 'Edit Job' : 'Post a Job',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF164D35),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Share an opportunity with the UniConnect community.',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 20),

                  // Job image picker & preview
                  GestureDetector(
                    onTap: isLoading ? null : pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 170,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3EC),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: selectedImage != null
                          ? FutureBuilder(
                              future: selectedImage!.readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  );
                                }

                                if (snapshot.hasError) {
                                  return imagePlaceholder();
                                }

                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              },
                            )
                          : existingImage.isNotEmpty
                          ? Image.network(
                              existingImage,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (_, __, ___) => imagePlaceholder(),
                            )
                          : imagePlaceholder(),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Center(
                    child: Text(
                      'Optional • Add a job cover image',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),

                  const SizedBox(height: 20),

                  field(nameController, 'Job Title', Icons.work_outline),

                  field(companyController, 'Company Name', Icons.business),

                  field(
                    locationController,
                    'Location',
                    Icons.location_on_outlined,
                  ),

                  field(salaryController, 'Salary', Icons.payments_outlined),

                  // Job Type
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: decoration(
                        'Job Type',
                        Icons.category_outlined,
                      ),
                      items: types.map((type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: isLoading
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() {
                                  selectedType = value;
                                });
                              }
                            },
                    ),
                  ),

                  // Job Description
                  field(
                    descriptionController,
                    'Job Description',
                    Icons.description_outlined,
                    maxLines: 5,
                  ),

                  // Application URL
                  field(
                    applyUrlController,
                    'Application URL',
                    Icons.link,
                    keyboardType: TextInputType.url,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Application URL is required';
                      }

                      final uri = Uri.tryParse(value.trim());

                      if (uri == null ||
                          !uri.hasScheme ||
                          !(uri.scheme == 'https' || uri.scheme == 'http') ||
                          uri.host.isEmpty) {
                        return 'Enter a valid URL (https://...)';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 8),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF164D35),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(isEditing ? 'Save Changes' : 'Publish Job'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget imagePlaceholder() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 38),
          SizedBox(height: 8),
          Text('Tap to choose an image'),
        ],
      ),
    );
  }
}
