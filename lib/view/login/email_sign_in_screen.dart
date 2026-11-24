import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:uniconnect_platform/models/user_model.dart';
import 'package:uniconnect_platform/services/firebase/auth/auth_services.dart';
import 'package:uniconnect_platform/services/firebase/firestore/user_firebase_services.dart';
import 'package:uniconnect_platform/view/login/auth_wrapper.dart';
import 'package:uniconnect_platform/widgets/svg_icon_widget.dart';

class EmailSignInScreen extends StatefulWidget {
  const EmailSignInScreen({super.key});

  @override
  State<EmailSignInScreen> createState() => _EmailSignInScreenState();
}

class _EmailSignInScreenState extends State<EmailSignInScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isLogin = true;
  bool _obscurePassword = true;

  bool _isLoading = false;
  bool _googleLoading = false;
  bool _anonymousLoading = false;

  bool get _isAnyLoading => _isLoading || _googleLoading || _anonymousLoading;

  static const Color primaryGreen = Color(0xFF1F7551);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color lightGreen = Color(0xFFE9F5EF);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // SNACKBAR
  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade700 : primaryGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // FIREBASE EXCEPTION HANDLING
  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'user-not-found':
        return 'No account found with this email address.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';

      case 'email-already-in-use':
        return 'This email is already registered. Please sign in.';

      case 'weak-password':
        return 'Your password is too weak. Please choose a stronger password.';

      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';

      case 'operation-not-allowed':
        return 'This sign-in method is currently unavailable.';

      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';

      case 'credential-already-in-use':
        return 'This account is already associated with another user.';

      case 'requires-recent-login':
        return 'Please sign in again to complete this operation.';

      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  // SAVE USER DATA
  Future<void> saveUserData({required UserModel userData}) async {
    await UserFirebaseServices().saveUser(userData);
  }

  // NAVIGATION
  void _navigateToHome() {
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthWrapper()),
      (route) => false,
    );
  }

  // EMAIL LOGIN
  Future<void> _emailLogin() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      await AuthServices().emailSignIn(
        context: context,
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // Confirm authentication succeeded.
      if (FirebaseAuth.instance.currentUser != null) {
        _navigateToHome();
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(_getFirebaseErrorMessage(e));
    } catch (e, stackTrace) {
      debugPrint('Email Login Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Something went wrong while signing in. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // EMAIL REGISTRATION
  Future<void> _registerEmail() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      await AuthServices().createUserUsingEmail(
        context: context,
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      final User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('User account creation failed.');
      }

      final UserModel userData = UserModel(
        userId: user.uid,
        name: _nameController.text.trim(),
        university: '',
        faculty: '',
        photoUrl: "https://th.bing.com/th/id/OIP.vmoycMUOmbcs0Vw-1iIdVAHaHa?w=176&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
        bio: '',
        followersCount: 0,
        followingCount: 0,
        postCount: 0,
        savedPost: [],
        backgroundImageUrl: '',
        userEmail: user.email ?? '',
        savedJobs: [],
        userFriends: [],
        isUserVerified: false,
        accountCreateDate: DateTime.now(),
      );

      await saveUserData(userData: userData);

      if (!mounted) return;

      _showMessage(
        'Your account has been created successfully!',
        isError: false,
      );

      _navigateToHome();
    } on FirebaseAuthException catch (e) {
      _showMessage(_getFirebaseErrorMessage(e));
    } catch (e, stackTrace) {
      debugPrint('Registration Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Unable to create your account. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // GOOGLE SIGN IN
  Future<void> _googleSignIn() async {
    FocusScope.of(context).unfocus();

    setState(() => _googleLoading = true);

    try {
      await AuthServices().googleSignInMethord(context);

      if (!mounted) return;

      final User? user = FirebaseAuth.instance.currentUser;

      // Google sign-in may be cancelled.
      if (user == null) return;

      // Check whether this user already has a Firestore profile.
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // Create a profile only for a new user.
      // Do not overwrite existing profile information.
      if (!userDoc.exists) {
        final UserModel userData = UserModel(
          userId: user.uid,
          name: user.displayName ?? 'No Name',
          university: '',
          faculty: '',
          photoUrl: user.photoURL ?? '',
          bio: '',
          followersCount: 0,
          followingCount: 0,
          postCount: 0,
          savedPost: [],
          backgroundImageUrl: '',
          userEmail: user.email ?? '',
          savedJobs: [],
          userFriends: [],
          isUserVerified: false,
          accountCreateDate: DateTime.now(),
        );

        await saveUserData(userData: userData);
      }

      if (!mounted) return;

      _navigateToHome();
    } on FirebaseAuthException catch (e) {
      _showMessage(_getFirebaseErrorMessage(e));
    } catch (e, stackTrace) {
      debugPrint('Google Login Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Google sign-in failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _googleLoading = false);
      }
    }
  }

  // ANONYMOUS LOGIN
  Future<void> _anonymousSignIn() async {
    FocusScope.of(context).unfocus();

    setState(() => _anonymousLoading = true);

    try {
      await AuthServices().anonymousUserCreate(context: context);

      if (!mounted) return;

      if (FirebaseAuth.instance.currentUser != null) {
        _navigateToHome();
      }
    } on FirebaseAuthException catch (e) {
      _showMessage(_getFirebaseErrorMessage(e));
    } catch (e, stackTrace) {
      debugPrint('Anonymous Login Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      _showMessage('Anonymous sign-in failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _anonymousLoading = false);
      }
    }
  }

  // FORGOT PASSWORD
  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || !RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(email)) {
      _showMessage('Please enter your email address first.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      _showMessage(
        'Password reset email sent. Please check your inbox.',
        isError: false,
      );
    } on FirebaseAuthException catch (e) {
      _showMessage(_getFirebaseErrorMessage(e));
    } catch (e) {
      debugPrint('Password Reset Error: $e');
      _showMessage('Unable to send reset email. Please try again.');
    }
  }

  // VALIDATION
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address.';
    }

    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }

    if (_isLogin) return null;

    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include at least one uppercase letter.';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Include at least one lowercase letter.';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include at least one number.';
    }

    return null;
  }

  // TEXT FIELD
  Widget _buildTextField({
    required String title,
    required String hint,
    required TextEditingController controller,
    required IconData prefixIcon,
    required String? Function(String?) validator,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF34443B),
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: const TextStyle(fontSize: 15, color: Color(0xFF172D22)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(prefixIcon, color: primaryGreen, size: 21),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: const Color(0xFFF6F9F7),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: primaryGreen, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // MAIN BUTTON
  Widget _buildMainButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isAnyLoading
            ? null
            : () {
                if (_isLogin) {
                  _emailLogin();
                } else {
                  _registerEmail();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          disabledBackgroundColor: primaryGreen.withOpacity(0.6),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 23,
                width: 23,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLogin ? 'Sign In' : 'Create Account',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }

  // SOCIAL LOGIN BUTTONS
  Widget _buildSocialButton({
    required Widget child,
    required VoidCallback onTap,
    required bool isLoading,
  }) {
    return Expanded(
      child: InkWell(
        onTap: _isAnyLoading ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 55,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    height: 23,
                    width: 23,
                    child: CircularProgressIndicator(
                      color: primaryGreen,
                      strokeWidth: 2.5,
                    ),
                  )
                : child,
          ),
        ),
      ),
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkGreen,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF23865D), Color(0xFF064E3B), Color(0xFF032F23)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      // HEADER
                      Padding(
                        padding: const EdgeInsets.fromLTRB(15, 15, 22, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: _isAnyLoading
                                  ? null
                                  : () {
                                      if (Navigator.canPop(context)) {
                                        Navigator.pop(context);
                                      }
                                    },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.arrow_back_ios_new,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 7),
                                    Text(
                                      'Back',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            Container(
                              height: 58,
                              width: 58,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(17),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.25),
                                ),
                              ),
                              child: const Icon(
                                Icons.school_rounded,
                                color: Colors.white,
                                size: 31,
                              ),
                            ),

                            const SizedBox(height: 20),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Text(
                                _isLogin
                                    ? 'Welcome Back to\nUniConnect'
                                    : 'Join the\nUniConnect Community',
                                key: ValueKey(_isLogin),
                                style: const TextStyle(
                                  fontSize: 25,
                                  height: 1.2,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.6,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              _isLogin
                                  ? 'Connect with your university community.'
                                  : 'Create an account and connect with students.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // FORM CONTAINER
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 550),
                        padding: const EdgeInsets.fromLTRB(24, 30, 24, 35),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLogin ? 'Sign In' : 'Create Account',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF172D22),
                              ),
                            ),

                            const SizedBox(height: 7),

                            Text(
                              _isLogin
                                  ? 'Enter your details to continue.'
                                  : 'Fill in your details to get started.',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 27),

                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  // FULL NAME

                                  if (!_isLogin) ...[
                                    _buildTextField(
                                      title: 'Full Name',
                                      hint: 'Enter your full name',
                                      controller: _nameController,
                                      prefixIcon: Icons.person_outline,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your name.';
                                        }

                                        if (value.trim().length < 2) {
                                          return 'Name must contain at least 2 characters.';
                                        }

                                        return null;
                                      },
                                    ),

                                    const SizedBox(height: 20),
                                  ],

                                  // EMAIL
                                  _buildTextField(
                                    title: 'Email Address',
                                    hint: 'Enter your email address',
                                    controller: _emailController,
                                    prefixIcon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: _validateEmail,
                                  ),

                                  const SizedBox(height: 20),

                                  // PASSWORD
                                  _buildTextField(
                                    title: 'Password',
                                    hint: 'Enter your password',
                                    controller: _passwordController,
                                    prefixIcon: Icons.lock_outline_rounded,
                                    obscureText: _obscurePassword,
                                    validator: _validatePassword,
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: Colors.grey.shade500,
                                        size: 21,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // FORGOT PASSWORD
                            if (_isLogin) ...[
                              const SizedBox(height: 15),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _isAnyLoading
                                      ? null
                                      : _forgotPassword,
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: primaryGreen,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),

                            // MAIN BUTTON
                            _buildMainButton(),

                            const SizedBox(height: 28),

                            // DIVIDER
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(color: Colors.grey.shade300),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                  ),
                                  child: Text(
                                    'OR CONTINUE WITH',
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: Colors.grey.shade300),
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // GOOGLE AND ANONYMOUS
                            Row(
                              children: [
                                _buildSocialButton(
                                  isLoading: _googleLoading,
                                  onTap: _googleSignIn,
                                  child: SvgIconWidget(
                                    imageUrl: 'assets/icons/google-icon.svg',
                                    isLoading: false,
                                  ),
                                ),

                                const SizedBox(width: 14),

                                _buildSocialButton(
                                  isLoading: _anonymousLoading,
                                  onTap: _anonymousSignIn,
                                  child: SvgIconWidget(
                                    imageUrl: 'assets/icons/anonymous icon.svg',
                                    isLoading: false,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 30),

                            // SWITCH LOGIN / REGISTER
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  Text(
                                    _isLogin
                                        ? "Don't have an account? "
                                        : 'Already have an account? ',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap: _isAnyLoading
                                        ? null
                                        : () {
                                            setState(() {
                                              _isLogin = !_isLogin;

                                              _emailController.clear();
                                              _passwordController.clear();
                                              _nameController.clear();

                                              _obscurePassword = true;

                                              _formKey.currentState?.reset();
                                            });
                                          },
                                    child: Text(
                                      _isLogin ? 'Sign Up' : 'Sign In',
                                      style: const TextStyle(
                                        color: primaryGreen,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // FOOTER
                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 15,
                                    color: Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Your university community starts here.',
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
