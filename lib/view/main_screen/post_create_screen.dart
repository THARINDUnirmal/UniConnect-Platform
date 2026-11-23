import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/cloudinary/cloudinary_service.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/post_firebase_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/utils/messages/pop_up_messages.dart';
import 'package:uniconnect_platform/view/main_screen/main_screen.dart';

class PostCreateScreen extends StatefulWidget {
  const PostCreateScreen({super.key});

  @override
  State<PostCreateScreen> createState() => _PostCreateScreenState();
}

class _PostCreateScreenState extends State<PostCreateScreen> {
  bool isPost = true;
  XFile? image;
  bool isUploading = false;
  String visibility = "Public";

  final TextEditingController _captionController = TextEditingController();

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFEAF5EC);
  static const Color backgroundColor = Color(0xFFF7F9F7);

  final List<String> quickHashtags = ['#University', '#Friends', '#Life'];

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // QUICK HASHTAGS
  void _addHashtag(String hashtag) {
    final currentText = _captionController.text;

    // Prevent duplicate hashtags
    final alreadyAdded = currentText
        .split(RegExp(r'\s+'))
        .any((word) => word.toLowerCase() == hashtag.toLowerCase());

    if (alreadyAdded) {
      PopUpMessages().showErrorSnackBar(context, "$hashtag already added!");
      return;
    }

    final trimmedText = currentText.trimRight();

    // Add a space only if caption already contains text
    final updatedText = trimmedText.isEmpty ? hashtag : "$trimmedText $hashtag";

    _captionController.value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: updatedText.length),
    );

    setState(() {});
  }

  bool _hasHashtag(String hashtag) {
    return _captionController.text
        .split(RegExp(r'\s+'))
        .any((word) => word.toLowerCase() == hashtag.toLowerCase());
  }

  // IMAGE PICKER

  Future<void> pickImage(ImageSource source, BuildContext context) async {
    try {
      final ImagePicker picker = ImagePicker();

      final picked = await picker.pickImage(source: source, imageQuality: 90);

      if (picked == null) return;

      // Read selected image immediately
      final bytes = await picked.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      // Preserve original image extension
      final extension = picked.name.contains('.')
          ? picked.name.split('.').last.toLowerCase()
          : 'jpg';

      // Create a separate temporary directory
      final directory = await Directory.systemTemp.createTemp(
        'uniconnect_image_',
      );

      // Create a new image file
      final newFile = File(
        '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.$extension',
      );

      // Save a copy of the selected image
      await newFile.writeAsBytes(bytes, flush: true);

      if (!mounted) return;

      setState(() {
        image = XFile(newFile.path);
      });
    } catch (e) {
      debugPrint('Image picker error: $e');

      if (!mounted) return;

      PopUpMessages().showErrorSnackBar(
        context,
        'Failed to select image. Please try again.',
      );
    }
  }

  Future<void> pickImageSheet() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: lightGreen,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_rounded,
                        color: primaryGreen,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Add a photo",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Choose how you want to share",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                _pickerOption(
                  icon: Icons.photo_library_rounded,
                  title: "Choose from gallery",
                  subtitle: "Select a photo from your device",
                  color: const Color(0xFF4789E8),
                  onTap: () async {
                    await pickImage(ImageSource.gallery, context);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 12),
                _pickerOption(
                  icon: Icons.camera_alt_rounded,
                  title: "Take a photo",
                  subtitle: "Capture something right now",
                  color: primaryGreen,
                  onTap: () async {
                    await pickImage(ImageSource.camera, context);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pickerOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAF8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 25),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // VISIBILITY SHEET
  void visibilitySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sheetHandle(),
                    const SizedBox(height: 22),
                    const Icon(
                      Icons.shield_outlined,
                      color: primaryGreen,
                      size: 35,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Who can see your post?",
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Choose the audience for your post.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 25),
                    _visibilityOption(
                      setModalState: setModalState,
                      title: "Public",
                      subtitle: "Anyone can see your post",
                      icon: Icons.public_rounded,
                    ),
                    _visibilityOption(
                      setModalState: setModalState,
                      title: "Friends",
                      subtitle: "Only your friends can see it",
                      icon: Icons.people_alt_rounded,
                    ),
                    _visibilityOption(
                      setModalState: setModalState,
                      title: "Only Me",
                      subtitle: "Only you can see this post",
                      icon: Icons.lock_outline_rounded,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "Done",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _visibilityOption({
    required StateSetter setModalState,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    bool selected = visibility == title;

    return GestureDetector(
      onTap: () {
        setModalState(() {
          visibility = title;
        });
        setState(() {});
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? lightGreen : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? primaryGreen : Colors.grey.shade200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: selected ? primaryGreen : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : Colors.grey.shade700,
              ),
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
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? primaryGreen : Colors.grey.shade400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetHandle() {
    return Container(
      width: 42,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: false,
        title: Text(
          "Create",
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.edit_rounded, color: primaryGreen, size: 17),
                SizedBox(width: 5),
                Text(
                  "New post",
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModeSelector(),
                  const SizedBox(height: 24),
                  _buildUserHeader(),
                  const SizedBox(height: 22),
                  _buildImageSection(),
                  const SizedBox(height: 22),
                  _buildCaptionSection(),
                  const SizedBox(height: 18),
                  _buildHashtagSection(),
                  const SizedBox(height: 22),
                  _buildDetailsSection(),
                  const SizedBox(height: 28),
                  _buildPublishButton(),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      "Share something meaningful with your community",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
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

  // POST / REEL SELECTOR
  Widget _buildModeSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          _modeButton(
            title: "Post",
            icon: Icons.grid_on_rounded,
            selected: isPost,
            onTap: () => setState(() => isPost = true),
          ),
          _modeButton(
            title: "Reels",
            icon: Icons.play_circle_outline_rounded,
            selected: !isPost,
            onTap: () => setState(() => isPost = false),
          ),
        ],
      ),
    );
  }

  Widget _modeButton({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: selected ? primaryGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? Colors.white : Colors.grey.shade600,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.grey.shade700,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // USER HEADER
  Widget _buildUserHeader() {
    User currentUser = AuthServices().curruntUserData;

    return Row(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: lightGreen,
          backgroundImage: currentUser.photoURL != null
              ? NetworkImage(currentUser.photoURL!)
              : null,
          child: currentUser.photoURL == null
              ? const Icon(Icons.person, color: primaryGreen)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentUser.displayName ?? "UniConnect User",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.people_alt_outlined,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    "Sharing with $visibility",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 14, color: primaryGreen),
              SizedBox(width: 5),
              Text(
                "Community",
                style: TextStyle(
                  fontSize: 11,
                  color: primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // IMAGE SECTION
  Widget _buildImageSection() {
    return GestureDetector(
      onTap: image == null ? pickImageSheet : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 230),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: image == null ? Colors.grey.shade300 : Colors.transparent,
          ),
        ),
        child: image == null ? _buildEmptyImage() : _buildImagePreview(),
      ),
    );
  }

  Widget _buildEmptyImage() {
    return Container(
      padding: const EdgeInsets.all(25),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(23),
            ),
            child: const Icon(
              Icons.add_photo_alternate_rounded,
              size: 36,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            "Add a photo to your post",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 7),
          Text(
            "Tap here to select from gallery or camera",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 18),
                SizedBox(width: 5),
                Text(
                  "Select Photo",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Image.file(
            File(image!.path),
            width: double.infinity,
            height: 320,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                children: [
                  Icon(Icons.image_rounded, color: Colors.white, size: 15),
                  SizedBox(width: 5),
                  Text(
                    "Preview",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () => setState(() => image = null),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 12,
            child: GestureDetector(
              onTap: pickImageSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.edit_rounded, size: 15, color: primaryGreen),
                    SizedBox(width: 5),
                    Text(
                      "Change photo",
                      style: TextStyle(
                        color: primaryGreen,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CAPTION
  Widget _buildCaptionSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.edit_note_rounded,
                color: primaryGreen,
                size: 21,
              ),
              const SizedBox(width: 8),
              const Text(
                "Write a caption",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _captionController,
            maxLines: 5,
            minLines: 3,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: "What's on your mind? Share something...",
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              filled: true,
              fillColor: const Color(0xFFF8FAF8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: primaryGreen),
              ),
              contentPadding: const EdgeInsets.all(15),
              counterStyle: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // QUICK HASHTAGS (FUNCTIONAL)
  Widget _buildHashtagSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.tag_rounded, color: primaryGreen, size: 18),
            const SizedBox(width: 6),
            Text(
              "Quick hashtags",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quickHashtags.map((tag) {
            return _buildTagChip(tag);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTagChip(String label) {
    final selected = _hasHashtag(label);

    return InkWell(
      onTap: () => _addHashtag(label),
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? primaryGreen : lightGreen,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? primaryGreen : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.check_rounded : Icons.add_rounded,
              size: 14,
              color: selected ? Colors.white : primaryGreen,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : primaryGreen,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // POST DETAILS
  Widget _buildDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Post settings",
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _settingTile(
                icon: Icons.visibility_outlined,
                title: "Post visibility",
                subtitle: visibility,
                trailing: Icons.keyboard_arrow_right_rounded,
                onTap: visibilitySheet,
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _settingTile(
                icon: Icons.location_on_outlined,
                title: "Location",
                subtitle: "Sri Lanka",
                trailing: Icons.keyboard_arrow_right_rounded,
                onTap: () {
                  PopUpMessages().showErrorSnackBar(
                    context,
                    "This feature is currently unavailable!",
                  );
                },
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _settingTile(
                icon: Icons.movie_outlined,
                title: "Create a reel",
                subtitle: "Video sharing coming soon",
                trailing: Icons.keyboard_arrow_right_rounded,
                onTap: () {
                  PopUpMessages().showErrorSnackBar(
                    context,
                    "This feature is currently unavailable!",
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required IconData trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: primaryGreen, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(trailing, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  // PUBLISH BUTTON
  Widget _buildPublishButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: primaryGreen.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: isUploading ? null : _createPost,
        child: isUploading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    "Uploading your post...",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.send_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    "Share Post",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // FIREBASE / CLOUDINARY POST CREATION
  Future<void> _createPost() async {
    User currentUser = AuthServices().curruntUserData;

    UserModel? userData = await UserFirebaseServices().getUser(
      userId: currentUser.uid,
    );

    if (currentUser.isAnonymous) {
      PopUpMessages().showErrorSnackBar(
        context,
        "Please create a real account to continue",
      );
      return;
    }

    if (image == null || image!.path.isEmpty) {
      PopUpMessages().showErrorSnackBar(
        context,
        "Please add a photo to continue",
      );
      return;
    }

    if (isUploading) {
      PopUpMessages().showErrorSnackBar(
        context,
        "Please wait until your previous photo has finished uploading",
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      final now = DateTime.now();

      Map<String, dynamic> imageUrl = await CloudinaryService.uploadImage(
        image!,
      );

      PostModel post = PostModel(
        id: "1",
        postCaption: _captionController.text.trim(),
        postAddUserId: currentUser.uid,
        postAddUserName: userData!.name,
        postAddUserPhotoUrl: userData.photoUrl,
        postAddedDate: now,
        postAddedTime: now.timeZoneName,
        postImageUrl: imageUrl['imageUrl'],
        postLikeCount: 0,
        postVisibility: visibility,
        postpublicId: imageUrl['publicId'],
      );

      await PostFirebaseServices().savePost(post);

      if (!mounted) return;

      PopUpMessages().showSuccessSnackBar(context, "Post Added!");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
      );
    } catch (e, stackTrace) {
      debugPrint("❌ Post creation error: $e");
      debugPrint("📌 Stack trace: $stackTrace");

      if (!mounted) return;

      PopUpMessages().showErrorSnackBar(context, "Failed to add post: $e");
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }
}
