import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/event.dart';
import '../models/guest.dart';
import '../services/event_service.dart';
import '../services/guest_service.dart';

class EventPage extends StatelessWidget {
  final String eventCode;

  const EventPage({
    super.key,
    required this.eventCode,
  });

  Future<void> _shareInvitation(
    BuildContext context,
    Event event,
  ) async {
    final localizations = MaterialLocalizations.of(context);

    final eventDate = localizations.formatFullDate(
      event.dateTime,
    );

    final eventTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.dateTime),
      alwaysUse24HourFormat: true,
    );

    final invitationLink =
        'https://degustibus-883d3.web.app/e/${event.code}';

    final message = '''
🍽️ Sei invitato!

${event.organizer} ti invita a:

${event.name}

📅 $eventDate
🕒 $eventTime
📍 ${event.location}

Conferma la tua partecipazione e indica eventuali esigenze alimentari:

$invitationLink

Codice evento: ${event.code}
''';

    final renderBox = context.findRenderObject() as RenderBox?;

    await SharePlus.instance.share(
      ShareParams(
        text: message,
        subject: 'Invito a ${event.name}',
        sharePositionOrigin: renderBox == null
            ? null
            : renderBox.localToGlobal(Offset.zero) &
                renderBox.size,
      ),
    );
  }

  void _showComingSoon(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Event?>(
      stream: EventService.instance.watchEvent(eventCode),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _EventErrorPage(
            message:
                'Si è verificato un errore durante il caricamento dell’evento.',
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final event = snapshot.data;

        if (event == null) {
          return const _EventErrorPage(
            message:
                'L’evento richiesto non esiste oppure è stato eliminato.',
          );
        }

        return _EventDashboard(
          event: event,
          onShare: (buttonContext) {
            _shareInvitation(buttonContext, event);
          },
          onComingSoon: (message) {
            _showComingSoon(context, message);
          },
        );
      },
    );
  }
}

class _EventDashboard extends StatelessWidget {
  final Event event;
  final ValueChanged<BuildContext> onShare;
  final ValueChanged<String> onComingSoon;

  const _EventDashboard({
    required this.event,
    required this.onShare,
    required this.onComingSoon,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);

    final eventDate = localizations.formatFullDate(
      event.dateTime,
    );

    final eventTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.dateTime),
      alwaysUse24HourFormat: true,
    );

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettagli evento'),
        actions: [
          IconButton(
            tooltip: 'Altre opzioni',
            onPressed: () {
              onComingSoon(
                'Le altre opzioni saranno disponibili prossimamente.',
              );
            },
            icon: const Icon(Icons.more_horiz),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<Guest>>(
          stream: GuestService.instance.watchGuests(
            event.code,
          ),
          builder: (context, guestSnapshot) {
            if (guestSnapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Non è stato possibile caricare gli invitati.\n'
                    '${guestSnapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final guests = guestSnapshot.data ?? const <Guest>[];

            final attendingGuests = guests
                .where(
                  (guest) =>
                      guest.attendance == AttendanceStatus.yes,
                )
                .length;

            final maybeGuests = guests
                .where(
                  (guest) =>
                      guest.attendance == AttendanceStatus.maybe,
                )
                .length;

            final absentGuests = guests
                .where(
                  (guest) =>
                      guest.attendance == AttendanceStatus.no,
                )
                .length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                24,
                12,
                24,
                32,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color:
                        colorScheme.primaryContainer.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color:
                              Colors.white.withValues(alpha: 0.8),
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.restaurant_menu,
                          color: colorScheme.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        event.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _StatusBadge(
                            icon: Icons.circle,
                            label: 'In preparazione',
                            backgroundColor: Colors.white
                                .withValues(alpha: 0.8),
                            foregroundColor:
                                colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              event.code,
                              textAlign: TextAlign.end,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight:
                                        FontWeight.bold,
                                    letterSpacing: 1.2,
                                    color:
                                        colorScheme.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _DashboardCard(
                  title: 'Informazioni',
                  child: Column(
                    children: [
                      _InformationRow(
                        icon:
                            Icons.calendar_month_outlined,
                        label: 'Data',
                        value: eventDate,
                      ),
                      const Divider(height: 28),
                      _InformationRow(
                        icon: Icons.schedule_outlined,
                        label: 'Ora',
                        value: eventTime,
                      ),
                      const Divider(height: 28),
                      _InformationRow(
                        icon:
                            Icons.location_on_outlined,
                        label: 'Luogo',
                        value: event.location,
                      ),
                      const Divider(height: 28),
                      _InformationRow(
                        icon: Icons.person_outline,
                        label: 'Organizzatore',
                        value: event.organizer,
                      ),
                    ],
                  ),
                ),
                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _DashboardCard(
                    title: 'Descrizione',
                    child: Text(
                      event.description,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(
                            height: 1.5,
                          ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                _DashboardCard(
                  title: 'Riepilogo invitati',
                  trailing: _CountBadge(
                    value: guests.length,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatisticBox(
                              icon:
                                  Icons.check_circle_outline,
                              label: 'Partecipano',
                              value: attendingGuests,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatisticBox(
                              icon: Icons.help_outline,
                              label: 'Forse',
                              value: maybeGuests,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatisticBox(
                              icon: Icons.cancel_outlined,
                              label: 'Assenti',
                              value: absentGuests,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _DashboardCard(
                  title: 'Risposte ricevute',
                  trailing: _CountBadge(
                    value: guests.length,
                  ),
                  child: guestSnapshot.connectionState ==
                          ConnectionState.waiting
                      ? const Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : guests.isEmpty
                          ? const _EmptyGuestList()
                          : Column(
                              children: [
                                for (var index = 0;
                                    index < guests.length;
                                    index++) ...[
                                  _GuestTile(
                                    guest: guests[index],
                                  ),
                                  if (index <
                                      guests.length - 1)
                                    const Divider(height: 28),
                                ],
                              ],
                            ),
                ),
                const SizedBox(height: 24),
                Builder(
                  builder: (buttonContext) {
                    return SizedBox(
                      height: 58,
                      child: FilledButton.icon(
                        onPressed: () =>
                            onShare(buttonContext),
                        icon: const Icon(
                          Icons.ios_share_outlined,
                        ),
                        label: const Text(
                          'Condividi invito',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      onComingSoon(
                        'La modifica dell’evento sarà disponibile prossimamente.',
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Modifica evento'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    onComingSoon(
                      'L’eliminazione dell’evento sarà disponibile prossimamente.',
                    );
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Elimina evento'),
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GuestTile extends StatelessWidget {
  final Guest guest;

  const _GuestTile({
    required this.guest,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    IconData attendanceIcon;
    String attendanceLabel;

    switch (guest.attendance) {
      case AttendanceStatus.yes:
        attendanceIcon = Icons.check_circle_outline;
        attendanceLabel = 'Partecipa';
        break;
      case AttendanceStatus.maybe:
        attendanceIcon = Icons.help_outline;
        attendanceLabel = 'Forse';
        break;
      case AttendanceStatus.no:
        attendanceIcon = Icons.cancel_outlined;
        attendanceLabel = 'Non partecipa';
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor:
                  colorScheme.primaryContainer,
              foregroundColor: colorScheme.primary,
              child: Text(
                _initials(guest),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    guest.fullName.isEmpty
                        ? 'Invitato senza nome'
                        : guest.fullName,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        attendanceIcon,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        attendanceLabel,
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (guest.email.isNotEmpty ||
            guest.phone.isNotEmpty) ...[
          const SizedBox(height: 14),
          if (guest.email.isNotEmpty)
            _GuestInformationLine(
              icon: Icons.email_outlined,
              label: guest.email,
            ),
          if (guest.phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            _GuestInformationLine(
              icon: Icons.phone_outlined,
              label: guest.phone,
            ),
          ],
        ],
        if (guest.allergies.isNotEmpty) ...[
          const SizedBox(height: 16),
          _RequirementSection(
            icon: Icons.warning_amber_outlined,
            title: 'Allergie',
            values: guest.allergies,
          ),
        ],
        if (guest.intolerances.isNotEmpty) ...[
          const SizedBox(height: 14),
          _RequirementSection(
            icon: Icons.no_food_outlined,
            title: 'Intolleranze',
            values: guest.intolerances,
          ),
        ],
        if (guest.preferences.isNotEmpty) ...[
          const SizedBox(height: 14),
          _RequirementSection(
            icon: Icons.eco_outlined,
            title: 'Preferenze',
            values: guest.preferences,
          ),
        ],
        if (guest.notes.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          _RequirementSection(
            icon: Icons.notes_outlined,
            title: 'Note',
            values: [
              guest.notes.trim(),
            ],
          ),
        ],
      ],
    );
  }

  String _initials(Guest guest) {
    final firstInitial = guest.firstName.trim().isEmpty
        ? ''
        : guest.firstName.trim()[0].toUpperCase();

    final lastInitial = guest.lastName.trim().isEmpty
        ? ''
        : guest.lastName.trim()[0].toUpperCase();

    final initials = '$firstInitial$lastInitial';

    return initials.isEmpty ? '?' : initials;
  }
}

class _RequirementSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> values;

  const _RequirementSection({
    required this.icon,
    required this.title,
    required this.values,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  values.join(', '),
                  style: const TextStyle(
                    height: 1.4,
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

class _GuestInformationLine extends StatelessWidget {
  final IconData icon;
  final String label;

  const _GuestInformationLine({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: Colors.black54,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatisticBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;

  const _StatisticBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color:
            colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            value.toString(),
            style:
                Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int value;

  const _CountBadge({
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(
        minWidth: 42,
        minHeight: 42,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        value.toString(),
        style: TextStyle(
          color: colorScheme.primary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyGuestList extends StatelessWidget {
  const _EmptyGuestList();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color:
                colorScheme.primaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            Icons.people_outline,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Text(
            'Nessuna risposta ricevuta.\n'
            'Condividi l’invito per iniziare.',
            style: TextStyle(
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _EventErrorPage extends StatelessWidget {
  final String message;

  const _EventErrorPage({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evento'),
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
                  Icons.event_busy_outlined,
                  size: 72,
                  color:
                      Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Evento non disponibile',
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
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(
                        color: Colors.black54,
                        height: 1.4,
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

class _DashboardCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _DashboardCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _InformationRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InformationRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color:
                colorScheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: colorScheme.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                      color: Colors.black54,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _StatusBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 9,
            color: foregroundColor,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}