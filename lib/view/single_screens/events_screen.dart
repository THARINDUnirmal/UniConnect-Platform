import 'package:flutter/material.dart';
import 'package:uniconnect_platform/models/event_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/event_firebase_services.dart';
import 'package:uniconnect_platform/view/events/single_event_screen.dart';
import 'package:uniconnect_platform/view/single_screens/add_event_dialog.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final EventService _eventService = EventService();
  final TextEditingController _searchController = TextEditingController();

  DateTime? _filterDate;
  String _searchQuery = '';

  static const Color green = Color(0xFF176B50);
  static const Color darkGreen = Color(0xFF104C3B);
  static const Color background = Color(0xFFF4F7F5);
  static const Color lightGreen = Color(0xFFE6F2EC);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(DateTime time) {
    return TimeOfDay.fromDateTime(time).format(context);
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: green,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: darkGreen,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _filterDate = selected);
    }
  }

  void _openAddDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AddEventDialog(),
    );
  }

  void _openEditDialog(EventModel event) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEventDialog(event: event),
    );
  }

  Future<void> _deleteEvent(EventModel event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Delete event?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Do you want to delete "${event.eventTitle}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await _eventService.deleteEvent(event.eventId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<EventModel> _filterEvents(List<EventModel> events) {
    final query = _searchQuery.trim().toLowerCase();

    final result = events.where((event) {
      final matchesName = event.eventTitle.toLowerCase().contains(query);

      final matchesDate =
          _filterDate == null ||
          (event.eventDate.year == _filterDate!.year &&
              event.eventDate.month == _filterDate!.month &&
              event.eventDate.day == _filterDate!.day);

      return matchesName && matchesDate;
    }).toList();

    result.sort((a, b) => a.eventStartTime.compareTo(b.eventStartTime));

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: darkGreen),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Events',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 15,
                          color: green,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'UNICONNECT COMMUNITY',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Discover something\nexciting. ✨',
                    style: TextStyle(
                      color: darkGreen,
                      fontSize: 29,
                      height: 1.12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    'Explore events, meet people and make memories '
                    'with your community.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SEARCH FIELD
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: green.withOpacity(0.04),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      style: const TextStyle(fontSize: 14, color: darkGreen),
                      decoration: InputDecoration(
                        hintText: 'Search events...',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: green,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 19),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide(color: Colors.grey.shade100),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: green,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 13),

                  // DATE FILTER
                  Row(
                    children: [
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(13),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: _filterDate != null ? green : Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: _filterDate != null
                                  ? green
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_month_rounded,
                                size: 18,
                                color: _filterDate != null
                                    ? Colors.white
                                    : green,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _filterDate == null
                                    ? 'Filter by date'
                                    : _formatDate(_filterDate!),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _filterDate != null
                                      ? Colors.white
                                      : darkGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_filterDate != null) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            setState(() => _filterDate = null);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 17,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // EVENT LIST
            Expanded(
              child: StreamBuilder<List<EventModel>>(
                stream: _eventService.getUpcomingEvents(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Failed to load events:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: green),
                    );
                  }

                  final events = _filterEvents(snapshot.data ?? []);

                  if (events.isEmpty) {
                    return _emptyState();
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;

                      final crossAxisCount = width >= 1100
                          ? 3
                          : width >= 700
                          ? 2
                          : 1;

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 4, 18, 110),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 17,
                          mainAxisExtent: 390,
                        ),
                        itemCount: events.length,
                        itemBuilder: (context, index) {
                          final event = events[index];

                          return InkWell(
                            borderRadius: BorderRadius.circular(23),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SingleEventScreen(event: event),
                                ),
                              );
                            },
                            child: _eventCard(event),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // CREATE EVENT BUTTON
      floatingActionButton: _eventService.canCreate
          ? FloatingActionButton.extended(
              onPressed: _openAddDialog,
              backgroundColor: green,
              foregroundColor: Colors.white,
              elevation: 5,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Create Event',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
    );
  }

  // EVENT CARD
  Widget _eventCard(EventModel event) {
    final canEdit = _eventService.canEdit(event);
    final canDelete = _eventService.canDelete(event);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(0.055),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // EVENT IMAGE
          SizedBox(
            height: 165,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                event.eventImageUrl.trim().isNotEmpty
                    ? Image.network(
                        event.eventImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),

                // Image overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.18),
                        Colors.transparent,
                        Colors.black.withOpacity(0.42),
                      ],
                    ),
                  ),
                ),

                // Date badge
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: green,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(event.eventDate),
                          style: const TextStyle(
                            color: darkGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Edit/Delete menu
                if (canEdit || canDelete)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: darkGreen,
                        ),
                        tooltip: 'Event options',
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onSelected: (value) {
                          if (value == 'edit') {
                            _openEditDialog(event);
                          }
                          if (value == 'delete') {
                            _deleteEvent(event);
                          }
                        },
                        itemBuilder: (context) => [
                          if (canEdit)
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 19),
                                  SizedBox(width: 10),
                                  Text('Edit event'),
                                ],
                              ),
                            ),
                          if (canDelete)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red,
                                    size: 19,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Delete event',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // EVENT DETAILS
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.eventTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: darkGreen,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    event.eventDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),

                  const Spacer(),

                  // Event time
                  _infoRow(
                    Icons.access_time_rounded,
                    '${_formatTime(event.eventStartTime)} - '
                    '${_formatTime(event.eventEndTime)}',
                  ),

                  const SizedBox(height: 9),

                  // Venue
                  _infoRow(Icons.location_on_outlined, event.eventVenue),

                  const SizedBox(height: 9),

                  // Organizer
                  _infoRow(
                    Icons.person_outline_rounded,
                    'Added by ${event.createdByName.isNotEmpty ? event.createdByName : event.eventOrganizer}',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EVENT INFO ROW
  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          height: 28,
          width: 28,
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: green, size: 15),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // IMAGE PLACEHOLDER
  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFE5EFEA),
      alignment: Alignment.center,
      child: const Icon(Icons.event_rounded, size: 50, color: green),
    );
  }

  // EMPTY STATE
  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 95,
              width: 95,
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                size: 43,
                color: green,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No events found',
              style: TextStyle(
                color: darkGreen,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Try another search or date filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
