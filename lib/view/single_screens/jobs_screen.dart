import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String salary;
  final String type;
  final String description;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.salary,
    required this.type,
    required this.description,
  });
}

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  // Sample jobs for the UI.
  // Later, load these from your team's backend or Firebase.
  final List<Job> jobs = [
    Job(
      id: '1',
      title: 'Software Engineering Intern',
      company: 'Tech Solutions',
      location: 'Colombo',
      salary: 'Rs. 35,000 / month',
      type: 'Internship',
      description:
          'Work with the development team to build and test '
          'software applications. Basic programming knowledge is preferred.',
    ),
    Job(
      id: '2',
      title: 'UI/UX Design Intern',
      company: 'Creative Labs',
      location: 'Remote',
      salary: 'Rs. 30,000 / month',
      type: 'Internship',
      description:
          'Help design user-friendly mobile and web interfaces. '
          'Knowledge of Figma is an advantage.',
    ),
    Job(
      id: '3',
      title: 'Junior Flutter Developer',
      company: 'Digital Works',
      location: 'Kandy',
      salary: 'Negotiable',
      type: 'Full-time',
      description:
          'Develop and maintain mobile applications using Flutter '
          'and Dart. Teamwork and a willingness to learn are important.',
    ),
  ];

  List<Job> get filteredJobs {
    final query = searchController.text.toLowerCase().trim();

    return jobs.where((job) {
      final matchesSearch =
          job.title.toLowerCase().contains(query) ||
          job.company.toLowerCase().contains(query) ||
          job.location.toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' || job.type == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleJobs = filteredJobs;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: const Text(
          'Find Jobs',
          style: TextStyle(
            color: AppColors.appDarkGreenColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Add a job',
            onPressed: _showAddJobDialog,
            icon: const Icon(
              Icons.add_circle_outline,
              color: AppColors.appLightGreenColor,
              size: 29,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Welcome section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.appDarkGreenColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Your next opportunity starts here!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Discover opportunities and grow your career.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _showAddJobDialog,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Post a Job'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.appLightGreenColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.work_outline_rounded,
                          color: Colors.white,
                          size: 55,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Search bar
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search jobs, companies, locations...',
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.appLightGreenColor,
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Jobs heading
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Explore Jobs',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.appDarkGreenColor,
                        ),
                      ),
                      Text(
                        '${visibleJobs.length} jobs',
                        style: TextStyle(
                          color: AppColors.appTextGreenColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Job type filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Internship', 'Full-time', 'Part-time']
                          .map((filter) {
                            final isSelected = selectedFilter == filter;

                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: isSelected,
                                showCheckmark: false,
                                selectedColor: AppColors.appDarkGreenColor,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.appDarkGreenColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.appDarkGreenColor
                                      : const Color(0xFFDCE7DE),
                                ),
                                onSelected: (_) {
                                  setState(() {
                                    selectedFilter = filter;
                                  });
                                },
                              ),
                            );
                          })
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Job cards
                  if (visibleJobs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 50,
                            color: AppColors.appLightGreenColor,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No jobs found',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.appDarkGreenColor,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Try another search or add a new job.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    ...visibleJobs.map((job) => _buildJobCard(job)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobCard(Job job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EDE6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x08000000),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5EA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.business_center_outlined,
                  color: AppColors.appLightGreenColor,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.appDarkGreenColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      job.company,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5EA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  job.type,
                  style: const TextStyle(
                    color: AppColors.appDarkGreenColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _buildJobInfo(Icons.location_on_outlined, job.location),
          const SizedBox(height: 8),
          _buildJobInfo(Icons.payments_outlined, job.salary),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showJobDetails(job),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.appDarkGreenColor,
                side: const BorderSide(color: AppColors.appLightGreenColor),
                padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildJobInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.appLightGreenColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ),
      ],
    );
  }

  void _showJobDetails(Job job) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    job.title,
                    style: const TextStyle(
                      color: AppColors.appDarkGreenColor,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    job.company,
                    style: const TextStyle(
                      color: AppColors.appLightGreenColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildJobInfo(Icons.location_on_outlined, job.location),
                  const SizedBox(height: 12),
                  _buildJobInfo(Icons.payments_outlined, job.salary),
                  const SizedBox(height: 12),
                  _buildJobInfo(Icons.work_outline, job.type),
                  const SizedBox(height: 24),
                  const Text(
                    'Job Description',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.appDarkGreenColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    job.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Application feature will be added later.',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.appDarkGreenColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text('Apply Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddJobDialog() {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final companyController = TextEditingController();
    final locationController = TextEditingController();
    final salaryController = TextEditingController();
    final descriptionController = TextEditingController();

    String jobType = 'Internship';

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Post a New Job',
                style: TextStyle(
                  color: AppColors.appDarkGreenColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildFormField(
                          controller: titleController,
                          label: 'Job Title',
                          icon: Icons.work_outline,
                        ),
                        _buildFormField(
                          controller: companyController,
                          label: 'Company Name',
                          icon: Icons.business_outlined,
                        ),
                        _buildFormField(
                          controller: locationController,
                          label: 'Location',
                          icon: Icons.location_on_outlined,
                        ),
                        _buildFormField(
                          controller: salaryController,
                          label: 'Salary',
                          icon: Icons.payments_outlined,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: jobType,
                          decoration: _formDecoration(
                            'Job Type',
                            Icons.category_outlined,
                          ),
                          items: ['Internship', 'Full-time', 'Part-time']
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                jobType = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descriptionController,
                          maxLines: 4,
                          decoration: _formDecoration(
                            'Job Description',
                            Icons.description_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a description';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;

                    setState(() {
                      jobs.insert(
                        0,
                        Job(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          title: titleController.text.trim(),
                          company: companyController.text.trim(),
                          location: locationController.text.trim(),
                          salary: salaryController.text.trim(),
                          type: jobType,
                          description: descriptionController.text.trim(),
                        ),
                      );

                      selectedFilter = 'All';
                      searchController.clear();
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Job added to the list successfully!'),
                        backgroundColor: AppColors.appDarkGreenColor,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.appDarkGreenColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Add Job'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      titleController.dispose();
      companyController.dispose();
      locationController.dispose();
      salaryController.dispose();
      descriptionController.dispose();
    });
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: _formDecoration(label, icon),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  InputDecoration _formDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.appLightGreenColor),
      filled: true,
      fillColor: const Color(0xFFF5F8F5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE7DE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE7DE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.appLightGreenColor,
          width: 1.5,
        ),
      ),
    );
  }
}
