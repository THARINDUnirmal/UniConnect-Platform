import 'package:uniconnect_platform/view/single_screens/add_event_dialog.dart';
import 'package:flutter/material.dart';
import 'package:uniconnect_platform/services/firebase/firestore/event_firebase_services.dart';
import 'package:uniconnect_platform/models/event_model.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final EventService _eventService = EventService();
  final Color darkGreen = const Color(0xff176B50);
  DateTime? _filterDate;

  Future<void> _selectFilterDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (selected != null) {
      setState(() {
        _filterDate = selected;
      });
    }
  }

  void _openAddEventDialog() {
    showDialog(context: context, builder: (context) => const AddEventDialog());
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime time) {
    return TimeOfDay.fromDateTime(time).format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff5fdfa),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Event',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Discover Events',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                OutlinedButton.icon(
                  onPressed: _selectFilterDate,
                  icon: Icon(Icons.calendar_month, color: darkGreen),
                  label: Text(
                    _filterDate == null ? 'Filter' : _formatDate(_filterDate!),
                    style: TextStyle(color: darkGreen),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<List<EventModel>>(
              stream: _eventService.getUpcomingEvents(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Somthing went wrong'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: darkGreen),
                  );
                }

                final now = DateTime.now();
                final events = snapshot.data ?? [];
                final filteredEvents = events.where((event) {
                  final eventStart = event.eventStartTime;
                  final isUpcoming = eventStart.isAfter(now);
                  final matchesDate =
                      _filterDate == null ||
                      (event.eventDate.year == _filterDate!.year &&
                          event.eventDate.month == _filterDate!.month &&
                          event.eventDate.day == _filterDate!.day);

                  return isUpcoming && matchesDate;
                }).toList();

                filteredEvents.sort((a, b) {
                  return a.eventStartTime.compareTo(b.eventStartTime);
                });

                if (filteredEvents.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 65, color: Colors.white),

                        SizedBox(height: 12),
                        Text(
                          'No upcoming events',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  itemCount: filteredEvents.length,
                  itemBuilder: (context, index) {
                    final event = filteredEvents[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (event.eventImageUrl != null &&
                              event.eventImageUrl!.isNotEmpty)
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),

                              child: Image.network(
                                event.eventImageUrl!,
                                height: 160,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 130,
                                    color: Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      size: 40,
                                    ),
                                  );
                                },
                              ),
                            ),

                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.eventTitle,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                Text(
                                  event.eventDescription,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: darkGreen,
                                    ),

                                    const SizedBox(width: 7),
                                    Text(
                                      _formatDate(event.eventDate),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 7),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 16,
                                      color: darkGreen,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      '${_formatTime(event.eventStartTime)} - ${_formatTime(event.eventEndTime)}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 7),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 16,
                                      color: darkGreen,
                                    ),

                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        event.eventVenue,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddEventDialog,
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
    );
  }
}
