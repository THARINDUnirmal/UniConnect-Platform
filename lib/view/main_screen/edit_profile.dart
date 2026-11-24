import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/services/cloudinary/cloudinary_service.dart';

class EditProfile extends StatefulWidget {
  final UserModel userData;

  const EditProfile({super.key, required this.userData});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final Color primaryColor = const Color(0xFF0B8F55);
  final Color backgroundColor = const Color(0xFFF7F9F8);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController bioController;
  late final TextEditingController universityController;
  late final TextEditingController linkedinController;
  late final TextEditingController githubController;

  final ImagePicker _imagePicker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  late String selectedFaculty;

  bool isSaving = false;

  // Available university faculties
  final List<String> faculties = [
    'Computing',
    'Engineering',
    'Business',
    'Management',
    'Science',
    'Medicine',
    'Health Sciences',
    'Humanities',
    'Social Sciences',
    'Arts',
    'Law',
    'Education',
    'Architecture',
    'Agriculture',
    'Technology',
    'Information Technology',
    'Computer Science',
    'Engineering Technology',
    'Applied Sciences',
    'Physical Sciences',
    'Biological Sciences',
    'Mathematics',
    'Economics',
    'Finance',
    'Accounting',
    'Marketing',
    'Human Resource Management',
    'Hospitality and Tourism',
    'Nursing',
    'Pharmacy',
    'Dental Sciences',
    'Veterinary Science',
    'Communication and Media Studies',
    'Languages',
    'Psychology',
    'International Relations',
    'Political Science',
    'Environmental Sciences',
    'Architecture and Design',
    'Quantity Surveying',
    'Built Environment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.userData.name);

    bioController = TextEditingController(text: widget.userData.bio);

    universityController = TextEditingController(
      text: widget.userData.university,
    );

    linkedinController = TextEditingController(
      text: widget.userData.linkedinUrl,
    );

    githubController = TextEditingController(text: widget.userData.githubUrl);

    selectedFaculty = widget.userData.faculty.isEmpty
        ? 'Computing'
        : widget.userData.faculty;

    // Keep an existing faculty value even if it is not in the list.
    if (!faculties.contains(selectedFaculty)) {
      faculties.insert(0, selectedFaculty);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    universityController.dispose();
    linkedinController.dispose();
    githubController.dispose();

    super.dispose();
  }

  // OPEN CAMERA / GALLERY BOTTOM SHEET
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Choose Profile Photo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: Icon(Icons.camera_alt_outlined, color: primaryColor),
                  title: const Text('Camera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: primaryColor,
                  ),
                  title: const Text('Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // PICK IMAGE
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image == null) return;

      // Read and retain image bytes immediately after picking.
      // Uploading later must not depend on Android's temporary cache path.
      final bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      if (!mounted) return;

      setState(() {
        selectedImage = image;
        selectedImageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Image selection failed: $e')));
    }
  }

  // NORMALIZE SOCIAL URL
  String _normalizeUrl(String value) {
    final url = value.trim();

    if (url.isEmpty) return '';

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return 'https://$url';
    }

    return url;
  }

  // SAVE PROFILE

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please login again.')));
      return;
    }

    setState(() => isSaving = true);

    try {
      // Get Firestore User ID
      final String userId = widget.userData.userId;

      debugPrint('Auth UID: ${currentUser.uid}');
      debugPrint('Firestore User ID: $userId');

      // Validate User ID
      if (userId.isEmpty || userId != currentUser.uid) {
        throw Exception('User ID mismatch. Please login again.');
      }

      String photoUrl = widget.userData.photoUrl;

      // Upload selected image using the bytes saved at selection time.
      // Do not re-read the temporary picker file after waiting.
      if (selectedImage != null) {
        if (selectedImageBytes == null || selectedImageBytes!.isEmpty) {
          throw Exception('Selected profile image data is unavailable.');
        }

        final uploadResult = await CloudinaryService.uploadBytes(
          bytes: selectedImageBytes!,
          fileName: selectedImage!.name,
        );

        photoUrl = uploadResult['imageUrl'].toString();
      }

      // Prepare updated user data
      final Map<String, dynamic> updatedData = {
        'name': nameController.text.trim(),
        'bio': bioController.text.trim(),
        'university': universityController.text.trim(),
        'faculty': selectedFaculty,
        'photoUrl': photoUrl,
        'linkedinUrl': _normalizeUrl(linkedinController.text),
        'githubUrl': _normalizeUrl(githubController.text),
      };

      debugPrint('Updating user data: $updatedData');

      // Update Firestore
      await UserFirebaseServices().updateUser(userId, updatedData);

      debugPrint('Profile updated successfully!');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Color(0xFF0B8F55),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Profile update failed: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Profile update failed: $e')));
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: Color(0xFF202A25),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),

                // PROFILE PHOTO
                Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: primaryColor.withOpacity(0.25),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 53,
                              backgroundColor: const Color(0xFFE5F3EC),
                              backgroundImage: selectedImageBytes != null
                                  ? MemoryImage(selectedImageBytes!)
                                  : (widget.userData.photoUrl.isNotEmpty
                                        ? NetworkImage(widget.userData.photoUrl)
                                        : null),
                              child:
                                  selectedImageBytes == null &&
                                      widget.userData.photoUrl.isEmpty
                                  ? Icon(
                                      Icons.person_rounded,
                                      size: 65,
                                      color: primaryColor,
                                    )
                                  : null,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: backgroundColor,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Update your profile photo',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      TextButton(
                        onPressed: isSaving ? null : _showImagePickerOptions,
                        style: TextButton.styleFrom(
                          foregroundColor: primaryColor,
                        ),
                        child: const Text(
                          'Change Photo',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                _sectionTitle(
                  'Personal Information',
                  Icons.person_outline_rounded,
                ),

                const SizedBox(height: 16),

                _buildLabel('Full Name'),
                _buildTextField(
                  controller: nameController,
                  hint: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                _buildLabel('Bio'),
                _buildTextField(
                  controller: bioController,
                  hint: 'Tell us something about yourself',
                  icon: Icons.edit_note_rounded,
                  maxLines: 4,
                ),

                const SizedBox(height: 25),

                // ACADEMIC INFORMATION
                _sectionTitle('Academic Information', Icons.school_outlined),

                const SizedBox(height: 16),

                // UNIVERSITY TEXT FIELD
                _buildLabel('University'),
                _buildTextField(
                  controller: universityController,
                  hint: 'Enter your university name',
                  icon: Icons.account_balance_rounded,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your university';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // FACULTY DROPDOWN
                _buildLabel('Faculty'),
                _buildDropdown(
                  value: selectedFaculty,
                  icon: Icons.menu_book_rounded,
                  items: faculties,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedFaculty = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 25),

                // SOCIAL LINKS
                _sectionTitle('Social Links', Icons.link_rounded),

                const SizedBox(height: 16),

                _buildLabel('LinkedIn URL'),
                _buildTextField(
                  controller: linkedinController,
                  hint: 'https://linkedin.com/in/your-profile',
                  icon: Icons.work_outline_rounded,
                  keyboardType: TextInputType.url,
                ),

                const SizedBox(height: 18),

                _buildLabel('GitHub URL'),
                _buildTextField(
                  controller: githubController,
                  hint: 'https://github.com/your-username',
                  icon: Icons.code_rounded,
                  keyboardType: TextInputType.url,
                ),

                const SizedBox(height: 25),

                // ADDITIONAL DETAILS
                _sectionTitle(
                  'Additional Details',
                  Icons.add_circle_outline_rounded,
                ),

                const SizedBox(height: 12),

                _buildDetailTile(
                  icon: Icons.work_outline_rounded,
                  title: 'Experiences',
                  subtitle: 'Add your work & project experiences',
                  onTap: () {},
                ),

                const SizedBox(height: 10),

                _buildDetailTile(
                  icon: Icons.business_center_outlined,
                  title: 'Jobs',
                  subtitle: 'Manage your job information',
                  onTap: () {},
                ),

                const SizedBox(height: 30),

                // SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isSaving
                        ? const SizedBox(
                            height: 23,
                            width: 23,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                Center(
                  child: Text(
                    'Keep your profile up to date ✨',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // SECTION TITLE
  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.09),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: primaryColor, size: 19),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF202A25),
          ),
        ),
      ],
    );
  }

  // FIELD LABEL
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF424B46),
        ),
      ),
    );
  }

  // TEXT FIELD
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: Color(0xFF26332C)),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Padding(
          padding: EdgeInsets.only(top: maxLines > 1 ? 12 : 0),
          child: Icon(icon, color: Colors.grey.shade500, size: 20),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }

  // FACULTY DROPDOWN
  Widget _buildDropdown({
    required String value,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: Colors.grey.shade600,
      ),
      style: const TextStyle(fontSize: 13, color: Color(0xFF26332C)),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.grey.shade500, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // ADDITIONAL DETAIL TILE
  Widget _buildDetailTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: primaryColor, size: 21),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF26332C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
