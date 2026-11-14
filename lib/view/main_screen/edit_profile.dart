import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final UserFirebaseServices _userService = UserFirebaseServices();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  String? _selectedUniversity;
  bool _isLoading = true;
  bool _isSaving = false;
  @override
  void initState() {
    super.initState();
    loadUserData();
  }

Future<void> loadUserData() async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final userData = await _userService.getUser(userId: user.uid);

    if (!mounted) return;

    if (userData != null) {
      setState(() {
        _nameController.text = userData.name;
        _bioController.text = userData.bio;
        _selectedUniversity = userData.university;
      });
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading profile: $e')),
      );
    }
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }
    Future<void> _saveChanges() async {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your name')),
        );
        return;
      }

      if (_selectedUniversity == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your university')),
        );
        return;
      }
  final user = FirebaseAuth.instance.currentUser;

  if (user == null || _isSaving) return;

  setState(() {
    _isSaving = true;
  });

  try {
    await _userService.updateUser(user.uid, {
      'name': _nameController.text.trim(),
      'bio': _bioController.text.trim(),
      'university': _selectedUniversity,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
      ),
    );
    Navigator.pop(context);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error updating profile: $e')),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Edit Profile'),
      centerTitle: true,
    ),
    body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // Profile Picture
                  Center(
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.grey.shade200,
                      child: const Icon(
                        Icons.person,
                        size: 45,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                  // Change Photo
                  Center(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Change Photo',
                        style: TextStyle(color: Colors.green),
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Full Name
                  const Text(
                    'Full Name',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 5),

                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Bio
                  const Text(
                    'Bio',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 5),

                  TextFormField(
                    controller: _bioController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // University
                  const Text(
                    'University',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 5),

                  DropdownButtonFormField<String>(
                    value: _selectedUniversity,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                    ),
                    items: [
                      if (_selectedUniversity != null &&
                          _selectedUniversity !=
                              'NSBM Green University,Srilanka')
                        DropdownMenuItem(
                          value: _selectedUniversity!,
                          child: Text(
                            _selectedUniversity!,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      const DropdownMenuItem(
                        value: 'NSBM Green University,Srilanka',
                        child: Text(
                          'NSBM Green University,Srilanka',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedUniversity = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  // Faculty
                  const Text(
                    'Faculty',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 5),

                  DropdownButtonFormField<String>(
                    value: 'Faculty of computing',
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Faculty of computing',
                        child: Text(
                          'Faculty of computing',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    onChanged: (value) {},
                  ),

                  const SizedBox(height: 15),

                  // Add Details
                  const Text(
                    'Add Details',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Experiences
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.description_outlined,
                      size: 20,
                      color: Colors.grey,
                    ),
                    title: const Text(
                      'Experiences',
                      style: TextStyle(fontSize: 13),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      size: 22,
                    ),
                    onTap: () {},
                  ),

                  // Jobs
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.bar_chart,
                      size: 20,
                      color: Colors.grey,
                    ),
                    title: const Text(
                      'Jobs',
                      style: TextStyle(fontSize: 13),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      size: 22,
                    ),
                    onTap: () {},
                  ),

                  const SizedBox(height: 35),

                  // Save Changes
                  Center(
                    child: SizedBox(
                      width: 220,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff0B8F55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
  );
}
}