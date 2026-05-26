import 'package:flutter/material.dart';

import '../../../shared/widgets/cached_event_image.dart';
import '../event_models.dart';

class EventDetailBanner extends StatelessWidget {
  const EventDetailBanner({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: 280,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Hero(
          tag: 'event-banner-${event.eventId}',
          child: CachedEventImage(
            imageUrl: event.imageUrl,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
