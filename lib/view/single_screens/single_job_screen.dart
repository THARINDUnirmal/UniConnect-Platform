import 'package:flutter/material.dart';
import 'package:uniconnect_platform/view/single_screens/job_form_dialog.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:uniconnect_platform/models/job_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/job_firebase_services.dart';

class SingleJobScreen extends StatefulWidget {
  final JobModel job;

  const SingleJobScreen({super.key, required this.job});

  @override
  State<SingleJobScreen> createState() => _SingleJobScreenState();
}

class _SingleJobScreenState extends State<SingleJobScreen> {
  bool isApplying = false;

  bool get loggedIn {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && !user.isAnonymous;
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> applyJob() async {
    if (!loggedIn) {
      message('Please login to apply for this job.');
      return;
    }

    if (isApplying) return;

    setState(() => isApplying = true);

    try {
      await JobFirebaseServices.applyForJob(widget.job.id);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JobApplicationWebView(
            url: widget.job.jobApplyUrl,
            jobName: widget.job.jobName,
          ),
        ),
      );
    } catch (e) {
      if (mounted) message(e.toString());
    } finally {
      if (mounted) setState(() => isApplying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final isOwner = JobFirebaseServices.isJobOwner(job);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        title: const Text('Job Details'),
        actions: [
          if (isOwner) ...[
            IconButton(
              tooltip: 'Edit Job',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final updated = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => JobFormDialog(job: job),
                );

                if (updated == true && mounted) {
                  Navigator.pop(context);
                }
              },
            ),

            IconButton(
              tooltip: 'Delete Job',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => JobFirebaseServices.deleteJob(job.id),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (job.jobImageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  job.jobImageUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5F3E9),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      job.jobType,
                      style: const TextStyle(
                        color: Color(0xFF237A49),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    job.jobName,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF164D35),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    job.companyName,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF38965C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  _info(Icons.location_on_outlined, job.jobLocation),
                  _info(Icons.payments_outlined, job.jobSalary),
                  _info(
                    Icons.calendar_today_outlined,
                    job.jobAddedDate.toString().split(' ').first,
                  ),

                  const Divider(height: 30),

                  const Text(
                    'Job Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF164D35),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    job.jobDescription,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.7,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Job poster information
                  const Text(
                    'Posted by',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundImage: job.jobAddUserData.photoUrl.isNotEmpty
                            ? NetworkImage(job.jobAddUserData.photoUrl)
                            : null,
                        child: job.jobAddUserData.photoUrl.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          job.jobAddUserData.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: loggedIn && !isApplying
                          ? applyJob
                          : () {
                              message('Please login to apply for this job.');
                            },
                      icon: const Icon(Icons.open_in_browser),
                      label: Text(isApplying ? 'Opening...' : 'Apply Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF164D35),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF38965C)),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

// In-app application browser
class JobApplicationWebView extends StatefulWidget {
  final String url;
  final String jobName;

  const JobApplicationWebView({
    super.key,
    required this.url,
    required this.jobName,
  });

  @override
  State<JobApplicationWebView> createState() => _JobApplicationWebViewState();
}

class _JobApplicationWebViewState extends State<JobApplicationWebView> {
  late final WebViewController controller;
  int progress = 0;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) setState(() => progress = value);
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.jobName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          if (progress < 100) LinearProgressIndicator(value: progress / 100),
          Expanded(child: WebViewWidget(controller: controller)),
        ],
      ),
    );
  }
}
