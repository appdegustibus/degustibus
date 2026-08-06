import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/create_event_page.dart';
import '../screens/event_page.dart';
import '../screens/guest_response_page.dart';
import '../screens/home_page.dart';
import '../screens/my_events_page.dart';

final GoRouter appRouter = GoRouter(
  errorBuilder: (context, state) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagina non trovata'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.link_off_outlined,
                  size: 72,
                  color:
                      Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Questo collegamento non è valido.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Controlla il link oppure torna '
                  'alla pagina iniziale.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(
                        color: Colors.black54,
                      ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child:
                      const Text('Torna alla Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) =>
          const HomePage(),
    ),
    GoRoute(
      path: '/events',
      name: 'my-events',
      builder: (context, state) =>
          const MyEventsPage(),
    ),
    GoRoute(
      path: '/create',
      name: 'create-event',
      builder: (context, state) =>
          const CreateEventPage(),
    ),
    GoRoute(
      path: '/event/:eventCode',
      name: 'event-dashboard',
      builder: (context, state) {
        final eventCode = state
                .pathParameters['eventCode']
                ?.trim()
                .toUpperCase() ??
            '';

        return EventPage(
          eventCode: eventCode,
        );
      },
    ),

    GoRoute(
      path: '/e/:eventCode',
      name: 'guest-response',
      builder: (context, state) {
        final eventCode = state
                .pathParameters['eventCode']
                ?.trim()
                .toUpperCase() ??
            '';

        return GuestResponsePage(
          eventCode: eventCode,
        );
      },
    ),
  ],
);