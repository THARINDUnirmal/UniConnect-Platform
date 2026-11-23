import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uniconnect_platform/models/job_model.dart';

class JobFirebaseServices {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _collection = 'jobs';

  // AUTHENTICATION
  static User get _currentUser {
    final user = _auth.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('Please login to continue.');
    }

    return user;
  }

  static String get currentUserId => _currentUser.uid;

  static bool get isLoggedIn =>
      _auth.currentUser != null && !_auth.currentUser!.isAnonymous;

  static CollectionReference<Map<String, dynamic>> get _jobs =>
      _firestore.collection(_collection);

  static DocumentReference<Map<String, dynamic>> _userJobRef(
    String uid,
    String collection,
    String jobId,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection(collection)
        .doc(jobId);
  }

  // ADD JOB
  static Future<String> addJob(JobModel job) async {
    final user = _currentUser;

    final doc = _jobs.doc();

    final jobData = job.toJson();

    jobData['id'] = doc.id;
    jobData['jobAddedUserId'] = user.uid;
    jobData['jobAddedDate'] = DateTime.now().toIso8601String();
    jobData['jobAddedTime'] = DateTime.now()
        .toString()
        .split(' ')[1]
        .substring(0, 8);
    jobData['jobSavedCount'] = 0;

    await doc.set(jobData);

    return doc.id;
  }

  // GET ALL JOBS
  static Stream<List<JobModel>> getJobsStream() {
    return _jobs.orderBy('jobAddedDate', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return JobModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();
    });
  }

  // GET SINGLE JOB
  static Future<JobModel?> getJobById(String jobId) async {
    final doc = await _jobs.doc(jobId).get();

    if (!doc.exists || doc.data() == null) return null;

    return JobModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  // UPDATE JOB
  static Future<void> updateJob(JobModel job) async {
    final user = _currentUser;

    final doc = await _jobs.doc(job.id).get();

    if (!doc.exists) {
      throw Exception('Job not found.');
    }

    if (doc.data()?['jobAddedUserId'] != user.uid) {
      throw Exception('You cannot edit this job.');
    }

    await _jobs.doc(job.id).update({
      'jobName': job.jobName,
      'jobDescription': job.jobDescription,
      'companyName': job.companyName,
      'jobLocation': job.jobLocation,
      'jobSalary': job.jobSalary,
      'jobType': job.jobType,
      'jobApplyUrl': job.jobApplyUrl,
      'jobImageUrl': job.jobImageUrl,
    });
  }

  // DELETE JOB
  static Future<void> deleteJob(String jobId) async {
    final user = _currentUser;

    final doc = await _jobs.doc(jobId).get();

    if (!doc.exists) {
      throw Exception('Job not found.');
    }

    if (doc.data()?['jobAddedUserId'] != user.uid) {
      throw Exception('You cannot delete this job.');
    }

    final batch = _firestore.batch();

    batch.delete(_jobs.doc(jobId));

    // Remove saved/applied records when the job is deleted.
    final users = await _firestore.collection('users').get();

    for (final userDoc in users.docs) {
      batch.delete(userDoc.reference.collection('savedJobs').doc(jobId));

      batch.delete(userDoc.reference.collection('appliedJobs').doc(jobId));
    }

    await batch.commit();
  }

  // CHECK JOB OWNER
  static bool isJobOwner(JobModel job) {
    final user = _auth.currentUser;

    if (user == null || user.isAnonymous) return false;

    return job.jobAddedUserId == user.uid;
  }

  // SAVE / UNSAVE JOB
  static Future<void> toggleSaveJob(String jobId) async {
    final user = _currentUser;

    final savedRef = _userJobRef(user.uid, 'savedJobs', jobId);

    final jobRef = _jobs.doc(jobId);

    await _firestore.runTransaction((transaction) async {
      final savedDoc = await transaction.get(savedRef);
      final jobDoc = await transaction.get(jobRef);

      if (!jobDoc.exists) {
        throw Exception('Job no longer exists.');
      }

      final currentCount = (jobDoc.data()?['jobSavedCount'] ?? 0) as int;

      if (savedDoc.exists) {
        transaction.delete(savedRef);

        transaction.update(jobRef, {
          'jobSavedCount': currentCount > 0 ? currentCount - 1 : 0,
        });
      } else {
        transaction.set(savedRef, {
          'jobId': jobId,
          'savedAt': FieldValue.serverTimestamp(),
        });

        transaction.update(jobRef, {'jobSavedCount': currentCount + 1});
      }
    });
  }

  static Stream<bool> isJobSavedStream(String jobId) {
    final user = _auth.currentUser;

    if (user == null || user.isAnonymous) {
      return Stream.value(false);
    }

    return _userJobRef(
      user.uid,
      'savedJobs',
      jobId,
    ).snapshots().map((doc) => doc.exists);
  }

  // APPLY JOB
  static Future<void> applyForJob(String jobId) async {
    final user = _currentUser;

    final jobDoc = await _jobs.doc(jobId).get();

    if (!jobDoc.exists) {
      throw Exception('Job no longer exists.');
    }

    final applyRef = _userJobRef(user.uid, 'appliedJobs', jobId);

    await applyRef.set({
      'jobId': jobId,
      'appliedAt': FieldValue.serverTimestamp(),
    });
  }

  static Stream<bool> isJobAppliedStream(String jobId) {
    final user = _auth.currentUser;

    if (user == null || user.isAnonymous) {
      return Stream.value(false);
    }

    return _userJobRef(
      user.uid,
      'appliedJobs',
      jobId,
    ).snapshots().map((doc) => doc.exists);
  }

  // SAVED JOBS STREAM
  static Stream<List<JobModel>> getSavedJobsStream() {
    final user = _currentUser;

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('savedJobs')
        .snapshots()
        .asyncMap((snapshot) async {
          final jobs = <JobModel>[];

          for (final doc in snapshot.docs) {
            final job = await getJobById(doc.id);

            if (job != null) {
              jobs.add(job);
            }
          }

          return jobs;
        });
  }

  // APPLIED JOBS STREAM
  static Stream<List<JobModel>> getAppliedJobsStream() {
    final user = _currentUser;

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('appliedJobs')
        .snapshots()
        .asyncMap((snapshot) async {
          final jobs = <JobModel>[];

          for (final doc in snapshot.docs) {
            final job = await getJobById(doc.id);

            if (job != null) {
              jobs.add(job);
            }
          }

          return jobs;
        });
  }
}
