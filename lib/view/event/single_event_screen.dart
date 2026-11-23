import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uniconnect_platform/models/event_model.dart';
import 'package:uniconnect_platform/services/firebase/firestore/event_firebase_services.dart';
import 'package:uniconnect_platform/view/single_screens/add_event_dialog.dart';

class SingleEventScreen extends StatefulWidget {
  final EventModel event;

  const SingleEventScreen({super.key, required this.event});

  @override
  State<SingleEventScreen> createState() => _SingleEventScreenState();
}

class _SingleEventScreenState extends State<SingleEventScreen> {
  final EventService _eventService = EventService();

  static const Color green = Color(0xFF176B50);
  static const Color background = Color(0xFFF5F7F6);

  late EventModel event;

  @override
  void initState() {
    super.initState();
    event = widget.event;
  }

  String get formattedDate {
    return '${event.eventDate.day.toString().padLeft(2, '0')} '
        '${_monthName(event.eventDate.month)} ${event.eventDate.year}';
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  String _formattedTime(DateTime dateTime) {
    return TimeOfDay.fromDateTime(dateTime).format(context);
  }

  bool get isOwner => _eventService.isOwner(event);

  Future<void> _shareEvent() async {
    final text =
        '''
${event.eventTitle}

${event.eventDescription}

Date: $formattedDate
Time: ${_formattedTime(event.eventStartTime)} - ${_formattedTime(event.eventEndTime)}
Venue: ${event.eventVenue}
Organizer: ${event.eventOrganizer}
''';

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Event details copied to clipboard!')),
    );
  }

  Future<void> _editEvent() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEventDialog(event: event),
    );

    if (!mounted) return;

    // Reload the event from Firestore after editing.
    final updatedEvent = await _eventService.getEventById(event.eventId);

    if (updatedEvent != null && mounted) {
      setState(() => event = updatedEvent);
    }
  }

  Future<void> _deleteEvent() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete event?'),
        content: const Text(
          'This event will be permanently deleted. '
          'Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    try {
      await _eventService.deleteEvent(event.eventId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event deleted successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 800;
    final canEdit = _eventService.canEdit(event);
    final canDelete = _eventService.canDelete(event);

    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        slivers: [
          // ------------------------------------------------
          // HERO IMAGE
          // ------------------------------------------------
          SliverAppBar(
            expandedHeight: isDesktop ? 420 : 320,
            pinned: true,
            backgroundColor: green,
            elevation: 0,
            leading: _roundButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),
            actions: [
              _roundButton(icon: Icons.share_outlined, onTap: _shareEvent),
              if (canEdit || canDelete)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'edit' && canEdit) _editEvent();
                    if (value == 'delete' && canDelete) _deleteEvent();
                  },
                  itemBuilder: (context) => [
                    if (canEdit)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit event'),
                      ),
                    if (canDelete)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete event',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _heroImage(),
                  // Gradient overlay
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black54,
                          Colors.transparent,
                          Colors.black87,
                        ],
                        stops: [0.0, 0.35, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 26,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroBadge(),
                        const SizedBox(height: 12),
                        Text(
                          event.eventTitle,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isDesktop ? 36 : 28,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white70,
                              size: 17,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                event.eventVenue,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ------------------------------------------------
          // BODY
          // ------------------------------------------------
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 32 : 18,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick info
                      _quickInfoSection(isDesktop),

                      const SizedBox(height: 28),

                      // Description
                      _sectionTitle('About this event'),
                      const SizedBox(height: 12),
                      Text(
                        event.eventDescription.trim().isEmpty
                            ? 'No event description available.'
                            : event.eventDescription,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade700,
                          height: 1.8,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Venue
                      _sectionTitle('Location'),
                      const SizedBox(height: 12),
                      _venueCard(),

                      const SizedBox(height: 28),

                      // Organizer
                      _sectionTitle('Event organizer'),
                      const SizedBox(height: 12),
                      _organizerCard(),

                      // Guests
                      if (event.eventSpecialGuest.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        _sectionTitle('Special guests'),
                        const SizedBox(height: 12),
                        _guestSection(),
                      ],

                      const SizedBox(height: 28),

                      // Creator
                      _creatorCard(),

                      const SizedBox(height: 32),

                      // Bottom action
                      if (isOwner) _ownerActions(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroImage() {
    if (event.eventImageUrl.trim().isEmpty) {
      return Container(
        color: const Color(0xFF174F3D),
        child: const Center(
          child: Icon(Icons.event_rounded, color: Colors.white24, size: 100),
        ),
      );
    }

    return Image.network(
      event.eventImageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFF174F3D),
        child: const Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.white54,
            size: 70,
          ),
        ),
      ),
    );
  }

  Widget _roundButton({required IconData icon, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Material(
        color: Colors.black.withOpacity(0.30),
        shape: const CircleBorder(),
        child: IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  Widget _heroBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        formattedDate,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _quickInfoSection(bool desktop) {
    final items = [
      _infoTile(
        icon: Icons.calendar_month_rounded,
        title: 'Date',
        value: formattedDate,
      ),
      _infoTile(
        icon: Icons.access_time_rounded,
        title: 'Starts',
        value: _formattedTime(event.eventStartTime),
      ),
      _infoTile(
        icon: Icons.timelapse_rounded,
        title: 'Ends',
        value: _formattedTime(event.eventEndTime),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: desktop
          ? Row(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  Expanded(child: items[i]),
                  if (i != items.length - 1)
                    Container(
                      height: 50,
                      width: 1,
                      color: Colors.grey.shade200,
                    ),
                ],
              ],
            )
          : Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  items[i],
                  if (i != items.length - 1)
                    Divider(height: 20, color: Colors.grey.shade200),
                ],
              ],
            ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: green.withOpacity(.09),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.4,
      ),
    );
  }

  Widget _venueCard() {
    return _detailCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(Icons.location_on_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.eventVenue,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Event location',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _organizerCard() {
    return _detailCard(
      child: Row(
        children: [
          _iconBox(Icons.campaign_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.eventOrganizer.isEmpty
                      ? 'Event organizer'
                      : event.eventOrganizer,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Organizing this event',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _guestSection() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: event.eventSpecialGuest.map((guest) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: green.withOpacity(.12)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, size: 17, color: green),
              const SizedBox(width: 8),
              Text(guest, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _creatorCard() {
    return _detailCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: green.withOpacity(.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_rounded, color: green, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.createdByName.isEmpty
                      ? 'UniConnect member'
                      : event.createdByName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Added this event',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          if (isOwner)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: green.withOpacity(.08),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                'Your event',
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _ownerActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _editEvent,
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit event'),
            style: OutlinedButton.styleFrom(
              foregroundColor: green,
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(color: green),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: _deleteEvent,
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Delete event'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              foregroundColor: Colors.red.shade700,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      height: 46,
      width: 46,
      decoration: BoxDecoration(
        color: green.withOpacity(.09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: green),
    );
  }

  Widget _detailCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(17),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
      ),
      child: child,
    );
  }
}
