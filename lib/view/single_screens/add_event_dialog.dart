import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:uniconnect_platform/models/event_model.dart';
import 'package:uniconnect_platform/services/cloudinary/cloudinary_service.dart';
import 'package:uniconnect_platform/services/firebase/firestore/event_firebase_services.dart';

class AddEventDialog extends StatefulWidget {
  final EventModel? event;

  const AddEventDialog({super.key, this.event});

  @override
  State<AddEventDialog> createState() => _AddEventDialogState();
}

class _AddEventDialogState extends State<AddEventDialog> {
  final _formKey = GlobalKey<FormState>();
  final EventService _service = EventService();
  final ImagePicker _imagePicker = ImagePicker();

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _venue = TextEditingController();
  final _organizer = TextEditingController();
  final _guests = TextEditingController();

  // Selected gallery image
  XFile? _selectedImage;

  // Keep existing event image URL when editing
  String? _existingImageUrl;

  DateTime? _date;
  TimeOfDay? _start;
  TimeOfDay? _end;

  bool _saving = false;

  static const Color green = Color(0xFF176B50);

  bool get isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();

    final event = widget.event;

    if (event != null) {
      _title.text = event.eventTitle;
      _description.text = event.eventDescription;
      _venue.text = event.eventVenue;
      _organizer.text = event.eventOrganizer;

      _existingImageUrl = event.eventImageUrl;

      _guests.text = event.eventSpecialGuest.join(', ');

      _date = event.eventDate;
      _start = TimeOfDay.fromDateTime(event.eventStartTime);
      _end = TimeOfDay.fromDateTime(event.eventEndTime);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _venue.dispose();
    _organizer.dispose();
    _guests.dispose();
    super.dispose();
  }

  //PICK IMAGE
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      if (!mounted) return;

      setState(() {
        _selectedImage = image;
      });
    } catch (e) {
      _message('Failed to pick image.');
    }
  }

  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  //DATE PICKER
  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: isEditing ? DateTime(2020) : DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (selected != null && mounted) {
      setState(() => _date = selected);
    }
  }

  //TIME PICKERS
  Future<void> _pickStart() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _start ?? TimeOfDay.now(),
    );

    if (selected != null && mounted) {
      setState(() => _start = selected);
    }
  }

  Future<void> _pickEnd() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _end ?? _start ?? TimeOfDay.now(),
    );

    if (selected != null && mounted) {
      setState(() => _end = selected);
    }
  }

  DateTime _combine(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String _dateText(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  //SAVE EVENT
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_date == null || _start == null || _end == null) {
      _message('Please select event date, start time and end time.');
      return;
    }

    final startDateTime = _combine(_date!, _start!);
    final endDateTime = _combine(_date!, _end!);

    if (!endDateTime.isAfter(startDateTime)) {
      _message('End time must be after start time.');
      return;
    }

    setState(() => _saving = true);

    try {
      final guests = _guests.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (isEditing) {
        final oldEvent = widget.event!;

        final updated = oldEvent.copyWith(
          eventTitle: _title.text.trim(),
          eventDescription: _description.text.trim(),
          eventImageUrl: _existingImageUrl ?? '',
          eventVenue: _venue.text.trim(),
          eventOrganizer: _organizer.text.trim(),
          eventDate: _date!,
          eventStartTime: startDateTime,
          eventEndTime: endDateTime,
          eventSpecialGuest: guests,
        );

        await _service.updateEvent(updated);
      } else {
        String imageUrl = "";

        if (_selectedImage != null) {
          Map<String, dynamic> imageUrlMap =
              await CloudinaryService.uploadImage(_selectedImage!);
          setState(() {
            imageUrl = imageUrlMap['imageUrl'];
          });
        }

        final newEvent = EventModel(
          eventId: '',
          eventTitle: _title.text.trim(),
          eventDescription: _description.text.trim(),
          eventImageUrl: imageUrl,
          eventVenue: _venue.text.trim(),
          eventDate: _date!,
          eventStartTime: startDateTime,
          eventEndTime: endDateTime,
          eventOrganizer: _organizer.text.trim(),
          eventSpecialGuest: guests,
          eventCreatedAt: DateTime.now(),
          createdByUid: '',
          createdByName: '',
        );

        await _service.createEvent(newEvent);
      }

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Event updated successfully!'
                : 'Event created successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  //TEXT FIELD
  Widget _field({
    required String label,
    required TextEditingController controller,
    String? hint,
    int lines = 1,
    bool required = true,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        keyboardType: keyboard,
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return "$label is required";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFF7F9F8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: green, width: 1.5),
          ),
        ),
      ),
    );
  }

  // DATE / TIME PICKER UI
  Widget _picker({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9F8),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: green),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
      ),
    );
  }

  //PICK IMAGE UI
  Widget _imagePickerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Event image',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),

        // Pick image button
        InkWell(
          onTap: _saving ? null : _pickImage,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 17),
            decoration: BoxDecoration(
              color: green.withOpacity(.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: green.withOpacity(.3), width: 1.2),
            ),
            child: Column(
              children: [
                Icon(
                  _selectedImage == null
                      ? Icons.add_photo_alternate_rounded
                      : Icons.change_circle_rounded,
                  size: 32,
                  color: green,
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedImage == null
                      ? 'Pick Image from Gallery'
                      : 'Change Selected Image',
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap here to choose an image',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Image preview
        _imagePreview(),
      ],
    );
  }

  //IMAGE PREVIEW
  Widget _imagePreview() {
    // Newly selected image
    if (_selectedImage != null) {
      return FutureBuilder(
        future: _selectedImage!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE5EFEA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: green),
              ),
            );
          }

          if (snapshot.hasData) {
            return _previewContainer(
              Image.memory(
                snapshot.data!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              showRemove: true,
            );
          }

          return _emptyImagePreview();
        },
      );
    }

    // Existing image when editing
    if (_existingImageUrl != null && _existingImageUrl!.isNotEmpty) {
      return _previewContainer(
        Image.network(
          _existingImageUrl!,
          height: 180,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _emptyImagePreview(),
        ),
        showRemove: false,
      );
    }

    // No image selected
    return _emptyImagePreview();
  }

  Widget _previewContainer(Widget image, {required bool showRemove}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(width: double.infinity, height: 180, child: image),
        ),

        if (showRemove)
          Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              onPressed: _removeSelectedImage,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Remove image',
            ),
          ),

        Positioned(
          bottom: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.image_rounded, size: 14, color: Colors.white),
                SizedBox(width: 5),
                Text(
                  'Image preview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyImagePreview() {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE5EFEA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 42, color: green),
          SizedBox(height: 8),
          Text(
            'No image selected',
            style: TextStyle(color: green, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 550, maxHeight: 750),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: green.withOpacity(.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.event_rounded, color: green),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEditing ? 'Edit event' : 'Create new event',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _field(label: 'Event title', controller: _title),
                        _field(
                          label: 'Description',
                          controller: _description,
                          lines: 3,
                        ),
                        _field(label: 'Venue', controller: _venue),
                        _field(label: 'Organizer', controller: _organizer),

                        // Gallery picker and preview
                        _imagePickerSection(),

                        const SizedBox(height: 16),

                        _picker(
                          label: 'Event date',
                          value: _date == null
                              ? 'Choose event date'
                              : _dateText(_date!),
                          icon: Icons.calendar_month_rounded,
                          onTap: _pickDate,
                        ),

                        _picker(
                          label: 'Start time',
                          value: _start?.format(context) ?? 'Choose start time',
                          icon: Icons.access_time_rounded,
                          onTap: _pickStart,
                        ),

                        _picker(
                          label: 'End time',
                          value: _end?.format(context) ?? 'Choose end time',
                          icon: Icons.timelapse_rounded,
                          onTap: _pickEnd,
                        ),

                        _field(
                          label: 'Special guests (optional)',
                          controller: _guests,
                          required: false,
                          hint: 'Separate names using commas',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isEditing ? 'Save changes' : 'Create event',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
