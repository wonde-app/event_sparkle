import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../routes/route_constants.dart';
import '../event_models.dart';

class EventDetailActionsBar extends StatelessWidget {
  const EventDetailActionsBar({
    super.key,
    required this.event,
    required this.alreadyBooked,
    required this.isSoldOut,
    required this.isSaved,
    required this.isSaving,
    required this.isSignedIn,
    required this.bookEnabled,
    required this.onSave,
    required this.onShare,
  });

  final EventModel event;
  final bool alreadyBooked;
  final bool isSoldOut;
  final bool isSaved;
  final bool isSaving;
  final bool isSignedIn;
  final bool bookEnabled;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        color: Theme.of(context).colorScheme.surface,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 210,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 1, end: bookEnabled ? 1 : 0.98),
                duration: const Duration(milliseconds: 200),
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
                child: FilledButton.icon(
                  onPressed: bookEnabled
                      ? () => context.push(AppRoutePaths.booking, extra: event)
                      : null,
                  icon: const Icon(Icons.confirmation_num_rounded),
                  label: Text(
                    alreadyBooked
                        ? 'Already booked'
                        : isSoldOut
                            ? 'Sold out'
                            : 'Book now',
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 180,
              child: OutlinedButton.icon(
                onPressed: isSignedIn
                    ? onSave
                    : () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Sign in to save events.'),
                          ),
                        ),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    key: ValueKey(isSaved),
                    color: isSaved
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                label: Text(isSaved ? 'Saved' : 'Save event'),
              ),
            ),
            SizedBox(
              width: 180,
              child: OutlinedButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share event'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
