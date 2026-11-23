import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:uniconnect_platform/models/job_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/job_firebase_services.dart';
import 'package:uniconnect_platform/view/single_screens/job_form_dialog.dart';
import 'package:uniconnect_platform/view/single_screens/saved_applied_jobs_screen.dart';
import 'package:uniconnect_platform/view/single_screens/single_job_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final searchController = TextEditingController();

  String selectedFilter = 'All';

  final filters = [
    'All',
    'Full-time',
    'Part-time',
    'Internship',
    'Contract',
    'Freelance',
  ];

  bool get isLoggedIn {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && !user.isAnonymous;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> openJobForm({JobModel? job}) async {
    if (!isLoggedIn) {
      showMessage('Login to post a job.');
      return;
    }

    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => JobFormDialog(job: job),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Find Jobs',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Color(0xFF164D35),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Saved & Applied Jobs',
            onPressed: () {
              if (!isLoggedIn) {
                showMessage('Login to view saved and applied jobs.');
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SavedAppliedJobsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.bookmark_outline, color: Color(0xFF38965C)),
          ),
          IconButton(
            tooltip: 'Post a Job',
            onPressed: () => openJobForm(),
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF38965C),
              size: 29,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<JobModel>>(
          stream: JobFirebaseServices.getJobsStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text('Unable to load jobs: ${snapshot.error}'),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF38965C)),
              );
            }

            final allJobs = snapshot.data ?? [];

            final query = searchController.text.toLowerCase().trim();

            final jobs = allJobs.where((job) {
              final matchesSearch =
                  job.jobName.toLowerCase().contains(query) ||
                  job.companyName.toLowerCase().contains(query) ||
                  job.jobLocation.toLowerCase().contains(query) ||
                  job.jobDescription.toLowerCase().contains(query);

              final matchesFilter =
                  selectedFilter == 'All' || job.jobType == selectedFilter;

              return matchesSearch && matchesFilter;
            }).toList();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Welcome banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF164D35), Color(0xFF2E8151)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your next opportunity starts here!',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Discover opportunities. Build your future.',
                              style: TextStyle(
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.work_outline,
                        size: 48,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Search
                TextField(
                  controller: searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search jobs, companies, locations...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF38965C),
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Explore Jobs',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF164D35),
                      ),
                    ),
                    Text(
                      '${jobs.length} jobs',
                      style: const TextStyle(color: Color(0xFF38965C)),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Filters
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filters.map((filter) {
                      final selected = filter == selectedFilter;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: const Color(0xFF164D35),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF164D35),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() => selectedFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                if (jobs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(35),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 55,
                          color: Color(0xFF38965C),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No jobs found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Try another search or filter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                else
                  ...jobs.map((job) => _jobCard(job)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _jobCard(JobModel job) {
    final isOwner = JobFirebaseServices.isJobOwner(job);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE5EDE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: SizedBox(
                  height: 54,
                  width: 54,
                  child: job.jobImageUrl.isNotEmpty
                      ? Image.network(
                          job.jobImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _jobIcon(),
                        )
                      : _jobIcon(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.jobName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF164D35),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              if (isOwner)
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      openJobForm(job: job);
                    }

                    if (value == 'delete') {
                      await _deleteJob(job);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit Job')),
                    PopupMenuItem(value: 'delete', child: Text('Delete Job')),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 14),

          _info(Icons.location_on_outlined, job.jobLocation),
          const SizedBox(height: 7),
          _info(Icons.payments_outlined, job.jobSalary),

          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5EA),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  job.jobType,
                  style: const TextStyle(
                    color: Color(0xFF164D35),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${job.jobSavedCount} saves',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SingleJobScreen(job: job)),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF164D35),
                side: const BorderSide(color: Color(0xFF38965C)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'View Details',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteJob(JobModel job) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete job?'),
        content: Text('Are you sure you want to delete "${job.jobName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await JobFirebaseServices.deleteJob(job.id);
      if (mounted) showMessage('Job deleted successfully.');
    } catch (e) {
      if (mounted) showMessage(e.toString());
    }
  }

  Widget _info(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 17, color: const Color(0xFF38965C)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text.isEmpty ? 'Not specified' : text,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
      ],
    );
  }

  Widget _jobIcon() {
    return Container(
      color: const Color(0xFFE7F5EA),
      child: const Icon(
        Icons.business_center_outlined,
        color: Color(0xFF38965C),
        size: 27,
      ),
    );
  }
}
