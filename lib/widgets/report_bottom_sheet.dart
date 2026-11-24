import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:uniconnect_platform/models/post_model.dart';
import 'package:uniconnect_platform/models/report_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/report_firebase_services.dart';

class ReportBottomSheet extends StatefulWidget {
  final PostModel post;

  const ReportBottomSheet({super.key, required this.post});

  static Future<void> show(BuildContext context, PostModel post) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ReportBottomSheet(post: post);
      },
    );

    if (!context.mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report submitted successfully. Thank you!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  State<ReportBottomSheet> createState() => _ReportBottomSheetState();
}

class _ReportBottomSheetState extends State<ReportBottomSheet> {
  final ReportFirebaseServices _reportServices = ReportFirebaseServices();

  final String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;

  String? _selectedReason;

  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _reportReasons = [
    {
      'title': 'Spam',
      'subtitle': 'Misleading or repetitive content',
      'icon': Icons.report_gmailerrorred_outlined,
    },
    {
      'title': 'Sexual Content',
      'subtitle': 'Inappropriate sexual content',
      'icon': Icons.visibility_off_outlined,
    },
    {
      'title': 'Hate Speech',
      'subtitle': 'Hateful or discriminatory content',
      'icon': Icons.block_outlined,
    },
    {
      'title': 'Harassment or Bullying',
      'subtitle': 'Targeting or bullying someone',
      'icon': Icons.person_off_outlined,
    },
    {
      'title': 'Violence or Dangerous Content',
      'subtitle': 'Promoting violence or dangerous acts',
      'icon': Icons.warning_amber_rounded,
    },
    {
      'title': 'False Information',
      'subtitle': 'Sharing misleading information',
      'icon': Icons.info_outline,
    },
    {
      'title': 'Scam or Fraud',
      'subtitle': 'Fraudulent or deceptive activity',
      'icon': Icons.money_off_outlined,
    },
    {
      'title': 'Other',
      'subtitle': 'Something else is wrong',
      'icon': Icons.more_horiz,
    },
  ];

  Future<void> _submitReport() async {
    if (_selectedReason == null || _isSubmitting) return;

    if (_currentUserId == null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to report a post.')),
      );
      return;
    }

    if (_currentUserId == widget.post.postAddUserId) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can't report your own post.")),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final now = DateTime.now();

      final formattedTime =
          '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}:'
          '${now.second.toString().padLeft(2, '0')}';

      final report = ReportModel(
        reportId: '',
        reportedPostId: widget.post.id,
        reportedPost: widget.post,
        reportedUserId: widget.post.postAddUserId,
        reportedByUserId: _currentUserId!,
        reportReason: _selectedReason!,
        reportedDate: null,
        reportedTime: formattedTime,
      );

      await _reportServices.saveReport(report);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            const SizedBox(height: 12),

            Container(
              height: 5,
              width: 45,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 22),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    height: 45,
                    width: 45,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.flag_outlined,
                      color: Colors.red,
                      size: 25,
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Report Post',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Why are you reporting this post?',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            const Divider(height: 1),

            // Reasons
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: _reportReasons.length,
                itemBuilder: (context, index) {
                  final reason = _reportReasons[index];

                  final String title = reason['title'];
                  final String subtitle = reason['subtitle'];

                  final bool isSelected = _selectedReason == title;

                  return GestureDetector(
                    onTap: _isSubmitting
                        ? null
                        : () {
                            setState(() {
                              _selectedReason = title;
                            });
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.red.withValues(alpha: 0.07)
                            : theme.cardColor,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: isSelected ? Colors.red : theme.dividerColor,
                          width: isSelected ? 1.5 : 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            reason['icon'],
                            size: 22,
                            color: isSelected
                                ? Colors.red
                                : theme.iconTheme.color,
                          ),

                          const SizedBox(width: 13),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: isSelected ? Colors.red : Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Submit button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _selectedReason == null || _isSubmitting
                      ? null
                      : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 23,
                          width: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Submit Report',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
