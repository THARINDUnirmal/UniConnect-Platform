import 'package:flutter/material.dart';

import 'package:uniconnect_platform/models/job_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/job_firebase_services.dart';
import 'package:uniconnect_platform/view/single_screens/single_job_screen.dart';

class SavedAppliedJobsScreen extends StatefulWidget {
  const SavedAppliedJobsScreen({super.key});

  @override
  State<SavedAppliedJobsScreen> createState() => _SavedAppliedJobsScreenState();
}

class _SavedAppliedJobsScreenState extends State<SavedAppliedJobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF164D35),
        elevation: 0,
        title: const Text(
          'My Job Activity',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: tabController,
          labelColor: const Color(0xFF164D35),
          indicatorColor: const Color(0xFF38965C),
          tabs: const [
            Tab(icon: Icon(Icons.bookmark_outline), text: 'Saved'),
            Tab(icon: Icon(Icons.send_outlined), text: 'Applied'),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: [
          _jobStream(JobFirebaseServices.getSavedJobsStream()),
          _jobStream(JobFirebaseServices.getAppliedJobsStream()),
        ],
      ),
    );
  }

  Widget _jobStream(Stream<List<JobModel>> stream) {
    return StreamBuilder<List<JobModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Something went wrong: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF38965C)),
          );
        }

        final jobs = snapshot.data ?? [];

        if (jobs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.work_outline, size: 60, color: Color(0xFF38965C)),
                SizedBox(height: 12),
                Text(
                  'No jobs here yet',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF164D35),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Jobs you save or apply for appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            final job = jobs[index];
            return _jobCard(job);
          },
        );
      },
    );
  }

  Widget _jobCard(JobModel job) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SingleJobScreen(job: job)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5EDE6)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 65,
                height: 65,
                child: job.jobImageUrl.isNotEmpty
                    ? Image.network(
                        job.jobImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      )
                    : _placeholder(),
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
                      color: Color(0xFF164D35),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    job.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${job.jobLocation} • ${job.jobType}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF38965C),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 15, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFEAF3EC),
      child: const Icon(Icons.work_outline, color: Color(0xFF38965C)),
    );
  }
}
