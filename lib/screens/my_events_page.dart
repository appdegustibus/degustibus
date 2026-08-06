import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/event.dart';
import '../services/event_service.dart';

class MyEventsPage extends StatelessWidget {
  const MyEventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('I miei eventi'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create'),
        icon: const Icon(Icons.add),
        label: const Text('Nuovo evento'),
      ),
      body: SafeArea(
        child: StreamBuilder<List<Event>>(
          stream: EventService.instance.watchEvents(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _ErrorState(
                message:
                    'Non è stato possibile caricare gli eventi.\n${snapshot.error}',
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final events = snapshot.data ?? const <Event>[];

            if (events.isEmpty) {
              return const _EmptyEventsState();
            }

            final now = DateTime.now();

            final futureEvents = events
                .where((event) => !event.dateTime.isBefore(now))
                .toList()
              ..sort(
                (first, second) =>
                    first.dateTime.compareTo(second.dateTime),
              );

            final pastEvents = events
                .where((event) => event.dateTime.isBefore(now))
                .toList()
              ..sort(
                (first, second) =>
                    second.dateTime.compareTo(first.dateTime),
              );

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                24,
                16,
                24,
                100,
              ),
              children: [
                _PageHeader(
                  totalEvents: events.length,
                  futureEvents: futureEvents.length,
                ),
                if (futureEvents.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  const _SectionTitle(
                    title: 'Prossimi eventi',
                    icon: Icons.upcoming_outlined,
                  ),
                  const SizedBox(height: 12),
                  for (final event in futureEvents) ...[
                    _EventCard(
                      event: event,
                      isPast: false,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                if (pastEvents.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  const _SectionTitle(
                    title: 'Eventi passati',
                    icon: Icons.history_outlined,
                  ),
                  const SizedBox(height: 12),
                  for (final event in pastEvents) ...[
                    _EventCard(
                      event: event,
                      isPast: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final int totalEvents;
  final int futureEvents;

  const _PageHeader({
    required this.totalEvents,
    required this.futureEvents,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(
          alpha: 0.55,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.event_note_outlined,
              color: colorScheme.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'I tuoi eventi',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$totalEvents totali · $futureEvents in programma',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(
                        color: Colors.black54,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 22,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  final Event event;
  final bool isPast;

  const _EventCard({
    required this.event,
    required this.isPast,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    final date = localizations.formatFullDate(event.dateTime);

    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.dateTime),
      alwaysUse24HourFormat: true,
    );

    return Card(
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: InkWell(
        onTap: () => context.push(
          '/event/${event.code}',
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isPast
                      ? Colors.black.withValues(alpha: 0.05)
                      : colorScheme.primaryContainer.withValues(
                          alpha: 0.65,
                        ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isPast
                      ? Icons.event_available_outlined
                      : Icons.restaurant_menu,
                  color: isPast
                      ? Colors.black45
                      : colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color:
                                isPast ? Colors.black54 : null,
                          ),
                    ),
                    const SizedBox(height: 10),
                    _EventInformationLine(
                      icon: Icons.calendar_month_outlined,
                      value: date,
                    ),
                    const SizedBox(height: 7),
                    _EventInformationLine(
                      icon: Icons.schedule_outlined,
                      value: time,
                    ),
                    const SizedBox(height: 7),
                    _EventInformationLine(
                      icon: Icons.location_on_outlined,
                      value: event.location,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isPast
                                ? Colors.black.withValues(
                                    alpha: 0.05,
                                  )
                                : colorScheme.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(30),
                          ),
                          child: Text(
                            isPast ? 'Concluso' : 'In programma',
                            style: TextStyle(
                              color: isPast
                                  ? Colors.black54
                                  : colorScheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          event.code,
                          style: TextStyle(
                            color: isPast
                                ? Colors.black38
                                : colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventInformationLine extends StatelessWidget {
  final IconData icon;
  final String value;

  const _EventInformationLine({
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.black45,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyEventsState extends StatelessWidget {
  const _EmptyEventsState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.event_note_outlined,
                  size: 56,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Nessun evento',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Crea il tuo primo evento e condividi '
                'l’invito con i partecipanti.',
                textAlign: TextAlign.center,
                style:
                    Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.black54,
                          height: 1.5,
                        ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: () => context.push('/create'),
                  icon: const Icon(Icons.add),
                  label: const Text('Crea un evento'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}