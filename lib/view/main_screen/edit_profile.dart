import 'package:flutter/material.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile'), centerTitle: true),
      body: SingleChildScrollView(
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
                  child: const Icon(Icons.person, size: 45, color: Colors.grey),
                ),
              ),

              const SizedBox(height: 8),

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
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),

              const SizedBox(height: 5),

              TextFormField(
                initialValue: 'Tharindu Nirmal',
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
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),

              const SizedBox(height: 5),

              TextFormField(
                initialValue: 'Passionate about coding\nEat 🍔 Sleep 😴 Coding 👨‍💻 repeat 📧',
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
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),

              const SizedBox(height: 5),

              DropdownButtonFormField<String>(
                value: 'NSBM Green University,Srilanka',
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
                    value: 'NSBM Green University,Srilanka',
                    child: Text(
                      'NSBM Green University,Srilanka',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                onChanged: (value) {},
              ),

              const SizedBox(height: 10),

              // Faculty
              const Text(
                'Faculty',
                style: TextStyle(fontSize: 12, color: Colors.black87),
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
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
                trailing: const Icon(Icons.chevron_right, size: 22),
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
                title: const Text('Jobs', style: TextStyle(fontSize: 13)),
                trailing: const Icon(Icons.chevron_right, size: 22),
                onTap: () {},
              ),

              const SizedBox(height: 35),

              // Save Changes
              Center(
                child: SizedBox(
                  width: 220,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff0B8F55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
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
