import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  TextEditingController _captionController = TextEditingController();

  Future<void> pickImage(ImageSource source, BuildContext context) async {
    try {
      final ImagePicker pickImager = ImagePicker();
      final picked = await pickImager.pickImage(source: source);
      if (picked == null) return;

      setState(() {
        image = XFile(picked.path);
      });
    } catch (error) {
      print("Image picker error: $error");
    }
  }

  //bottomsheet methord
  Future<void> pickImageSheet() async {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(15),
          width: double.infinity,
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                "Add a Photo",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                textAlign: TextAlign.center,
                "Choose a photo from your gallery or capture a new one using your camera",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  color: Colors.black45,
                ),
              ),
              SizedBox(height: 20),
              GestureDetector(
                onTap: () async {
                  await pickImage(ImageSource.gallery, context);
                  Navigator.pop(context);
                },
                child: sheetButton(
                  context: context,
                  text: "Gallery",
                  iconUrl: "assets/icons/images.svg",
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await pickImage(ImageSource.camera, context);
                  Navigator.pop(context);
                },
                child: sheetButton(
                  context: context,
                  text: "Camera",
                  iconUrl: "assets/icons/camera.svg",
                  buttonColor: Colors.white,
                  iconColor: Colors.black,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  //visibility select sheet
  void visibilitySheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(15),
              width: double.infinity,
              height: 350,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Icon(Icons.close),
                      ),
                    ],
                  ),
                  Text(
                    "Who Can See Your Post?",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    textAlign: TextAlign.center,
                    "Choose who can view your post and control your audience",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: Colors.black45,
                    ),
                  ),
                  SizedBox(height: 20),

                  sheetButton(
                    context: context,
                    text: "Public ",
                    iconUrl: "assets/icons/Public.svg",
                    buttonColor: visibility == "Public"
                        ? Colors.black
                        : Colors.white,
                    iconColor: visibility == "Public"
                        ? Colors.white
                        : Colors.black,
                    onTap: () {
                      setModalState(() {
                        visibility = "Public";
                      });
                    },
                  ),

                  sheetButton(
                    context: context,
                    text: "Friends",
                    iconUrl: "assets/icons/Friends.svg",
                    buttonColor: visibility == "Friends"
                        ? Colors.black
                        : Colors.white,
                    iconColor: visibility == "Friends"
                        ? Colors.white
                        : Colors.black,
                    onTap: () {
                      setModalState(() {
                        visibility = "Friends";
                      });
                    },
                  ),

                  sheetButton(
                    context: context,
                    text: "Only Me",
                    iconUrl: "assets/icons/Only Me.svg",
                    buttonColor: visibility == "Only Me"
                        ? Colors.black
                        : Colors.white,
                    iconColor: visibility == "Only Me"
                        ? Colors.white
                        : Colors.black,
                    onTap: () {
                      setModalState(() {
                        visibility = "Only Me";
                      });
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isPost ? "Create Post" : "Create Reel",
          style: GoogleFonts.lobster(fontSize: 22, color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isPost ? "Create Post" : "Create Reel",
                  style: GoogleFonts.lobster(fontSize: 25),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  width: 150,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            isPost = true;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 900),
                          width: isPost ? 80 : 50,
                          height: 30,
                          decoration: BoxDecoration(
                            color: isPost ? Colors.white : Colors.blue,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Center(
                            child: Text(
                              "Post",
                              style: TextStyle(
                                fontSize: isPost ? 16 : 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            isPost = false;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 900),
                          width: isPost ? 50 : 80,
                          height: 30,
                          decoration: BoxDecoration(
                            color: isPost ? Colors.blue : Colors.white,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Center(
                            child: Text(
                              "Reels",
                              style: TextStyle(
                                fontSize: isPost ? 12 : 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Add to your post',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () async {
                    await pickImageSheet();
                  },
                  child: _buildMediaButton(
                    Icons.image_outlined,
                    'Photo',
                    Colors.green,
                  ),
                ),
                InkWell(
                  onTap: () {
                    visibilitySheet();
                  },
                  child: _buildMediaButton(
                    Icons.visibility_outlined,
                    'Visibility',
                    Colors.green,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    PopUpMessages().showErrorSnackBar(
                      context,
                      "This feature is currently unavailable!",
                    );
                  },
                  child: _buildMediaButton(
                    Icons.movie_outlined,
                    'Reel',
                    Colors.green,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            image == null
                ? SizedBox()
                : Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(20),
                      child: Stack(
                        children: [
                          Image(
                            image: FileImage(File(image!.path)),
                            width: 300,
                            fit: BoxFit.cover,
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                image = null;
                              });
                            },
                            icon: Icon(Icons.close, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _captionController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "What's on your mind?",
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8.0,
              children: [
                _buildTagChip('#University'),
                _buildTagChip('#Friends'),
                _buildTagChip('#Life'),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.location_on_outlined, color: Colors.grey),
                  SizedBox(width: 12),
                  Text(
                    'Sri Lanka',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: () async {
                  User currentUser = AuthServices().curruntUserData;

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

                  if (currentUser.displayName == null ||
                      currentUser.photoURL == null) {
                    PopUpMessages().showErrorSnackBar(
                      context,
                      "Please complete your profile before posting",
                    );
                    return;
                  }

                  setState(() {
                    isUploading = true;
                  });

                  try {
                    final now = DateTime.now();
                    Map<String, dynamic> imageUrl =
                        await CloudinaryService.uploadImage(image!);

                    PostModel post = PostModel(
                      id: "1",
                      postCaption: _captionController.text.trim(),
                      postAddUserId: currentUser.uid,
                      postAddUserName: currentUser.displayName!,
                      postAddUserPhotoUrl: currentUser.photoURL!,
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
                  } catch (e) {
                    if (!mounted) return;

                    PopUpMessages().showErrorSnackBar(
                      context,
                      "Failed to add post. Please try again.",
                    );
                  } finally {
                    if (mounted) {
                      setState(() {
                        isUploading = false;
                      });
                    }
                  }
                },
                child: isUploading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            "Uploading . . .",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Post',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaButton(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildTagChip(String label) {
    return Chip(
      label: Text(label),
      backgroundColor: Colors.grey.shade100,
      labelStyle: const TextStyle(color: Colors.black87, fontSize: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }
}

//sheet Buttons
Widget sheetButton({
  required BuildContext context,
  required String text,
  required String iconUrl,
  Color? buttonColor,
  Color? iconColor,
  VoidCallback? onTap,
}) {
  return Container(
    margin: EdgeInsets.only(bottom: 10),
    width: MediaQuery.of(context).size.width * 0.8,
    height: 50,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(100),
      color: buttonColor ?? Color(0xff2b2626),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            iconUrl,
            width: 20,
            color: iconColor ?? Colors.white,
            fit: BoxFit.cover,
          ),
          SizedBox(width: 15),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: iconColor ?? Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
