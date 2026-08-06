import 'package:flutter/material.dart';

import '../models/event.dart';
import '../models/guest.dart';
import '../services/event_service.dart';
import '../services/guest_service.dart';

class GuestResponsePage extends StatefulWidget {
  final String eventCode;

  const GuestResponsePage({
    super.key,
    required this.eventCode,
  });

  @override
  State<GuestResponsePage> createState() => _GuestResponsePageState();
}

class _GuestResponsePageState extends State<GuestResponsePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController =
      TextEditingController();
  final TextEditingController _lastNameController =
      TextEditingController();
  final TextEditingController _emailController =
      TextEditingController();
  final TextEditingController _phoneController =
      TextEditingController();
  final TextEditingController _otherAllergyController =
      TextEditingController();
  final TextEditingController _otherIntoleranceController =
      TextEditingController();
  final TextEditingController _otherPreferenceController =
      TextEditingController();
  final TextEditingController _notesController =
      TextEditingController();

  AttendanceStatus? _attendance;

  bool _hasFoodRequirements = false;
  bool _isSaving = false;
  bool _responseSent = false;

  String _savedFirstName = '';

  final Set<String> _selectedAllergies = <String>{};
  final Set<String> _selectedIntolerances = <String>{};
  final Set<String> _selectedPreferences = <String>{};

  static const List<String> _allergies = [
    'Glutine',
    'Crostacei',
    'Uova',
    'Pesce',
    'Arachidi',
    'Soia',
    'Latte',
    'Frutta a guscio',
    'Sedano',
    'Senape',
    'Sesamo',
    'Solfiti',
    'Lupini',
    'Molluschi',
  ];

  static const List<String> _intolerances = [
    'Lattosio',
    'Glutine',
    'Nichel',
  ];

  static const List<String> _preferences = [
    'Vegetariano',
    'Vegano',
    'Pescetariano',
    'Halal',
    'Kosher',
    'Senza carne di maiale',
    'Senza pesce',
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _otherAllergyController.dispose();
    _otherIntoleranceController.dispose();
    _otherPreferenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<String> _buildValues(
    Set<String> selectedValues,
    TextEditingController otherController,
  ) {
    final values = <String>[
      ...selectedValues,
    ];

    final otherValue = otherController.text.trim();

    if (otherValue.isNotEmpty) {
      values.add(otherValue);
    }

    values.sort();

    return values;
  }

  Future<void> _submitGuest(Event event) async {
    FocusScope.of(context).unfocus();

    final formIsValid = _formKey.currentState?.validate() ?? false;

    if (!formIsValid) {
      return;
    }

    if (_attendance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Indica se parteciperai all’evento.',
          ),
        ),
      );
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    final guest = Guest(
      id: '',
      firstName: firstName,
      lastName: lastName,
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      attendance: _attendance!,
      allergies: _attendance == AttendanceStatus.yes &&
              _hasFoodRequirements
          ? _buildValues(
              _selectedAllergies,
              _otherAllergyController,
            )
          : const [],
      intolerances: _attendance == AttendanceStatus.yes &&
              _hasFoodRequirements
          ? _buildValues(
              _selectedIntolerances,
              _otherIntoleranceController,
            )
          : const [],
      preferences: _attendance == AttendanceStatus.yes &&
              _hasFoodRequirements
          ? _buildValues(
              _selectedPreferences,
              _otherPreferenceController,
            )
          : const [],
      notes: _notesController.text.trim(),
    );

    setState(() {
      _isSaving = true;
    });

    try {
      await GuestService.instance.createGuest(
        eventCode: event.code,
        guest: guest,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _savedFirstName = firstName;
        _responseSent = true;
      });
    } on Exception catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossibile inviare la risposta: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _selectAttendance(AttendanceStatus status) {
    setState(() {
      _attendance = status;

      if (status != AttendanceStatus.yes) {
        _hasFoodRequirements = false;
        _selectedAllergies.clear();
        _selectedIntolerances.clear();
        _selectedPreferences.clear();
        _otherAllergyController.clear();
        _otherIntoleranceController.clear();
        _otherPreferenceController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Event?>(
      stream: EventService.instance.watchEvent(widget.eventCode),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _GuestErrorPage(
            title: 'Errore di caricamento',
            message:
                'Non è stato possibile caricare questo invito.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final event = snapshot.data;

        if (event == null) {
          return const _GuestErrorPage(
            title: 'Invito non disponibile',
            message:
                'Il collegamento non è valido oppure l’evento è stato eliminato.',
          );
        }

        if (_responseSent) {
          return _ThankYouPage(
            event: event,
            attendance: _attendance!,
            firstName: _savedFirstName,
          );
        }

        return _buildResponseForm(
          context,
          event,
        );
      },
    );
  }

  Widget _buildResponseForm(
    BuildContext context,
    Event event,
  ) {
    final localizations = MaterialLocalizations.of(context);

    final eventDate = localizations.formatFullDate(event.dateTime);

    final eventTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.dateTime),
      alwaysUse24HourFormat: true,
    );

    final colorScheme = Theme.of(context).colorScheme;

    final showFoodRequirementsQuestion =
        _attendance == AttendanceStatus.yes;

    final showFoodDetails =
        showFoodRequirementsQuestion && _hasFoodRequirements;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invito'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              24,
              12,
              24,
              40,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(
                    alpha: 0.55,
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.restaurant_menu,
                        color: colorScheme.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Sei invitato!',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.name,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                height: 1.15,
                              ),
                    ),
                    const SizedBox(height: 22),
                    _EventDetailRow(
                      icon: Icons.calendar_month_outlined,
                      text: eventDate,
                    ),
                    const SizedBox(height: 12),
                    _EventDetailRow(
                      icon: Icons.schedule_outlined,
                      text: eventTime,
                    ),
                    const SizedBox(height: 12),
                    _EventDetailRow(
                      icon: Icons.location_on_outlined,
                      text: event.location,
                    ),
                    const SizedBox(height: 12),
                    _EventDetailRow(
                      icon: Icons.person_outline,
                      text: 'Organizzato da ${event.organizer}',
                    ),
                    if (event.description.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 14),
                      Text(
                        event.description,
                        style:
                            Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.5,
                                ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _FormCard(
                title: 'I tuoi dati',
                subtitle:
                    'Nome e cognome sono obbligatori. Email e telefono sono facoltativi.',
                child: Column(
                  children: [
                    TextFormField(
                      controller: _firstNameController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [
                        AutofillHints.givenName,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        hintText: 'Es. Mario',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Inserisci il tuo nome';
                        }

                        if (value.trim().length < 2) {
                          return 'Inserisci un nome valido';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _lastNameController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [
                        AutofillHints.familyName,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Cognome',
                        hintText: 'Es. Rossi',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Inserisci il tuo cognome';
                        }

                        if (value.trim().length < 2) {
                          return 'Inserisci un cognome valido';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [
                        AutofillHints.email,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Email (facoltativa)',
                        hintText: 'nome@esempio.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (email.isEmpty) {
                          return null;
                        }

                        final emailPattern = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        );

                        if (!emailPattern.hasMatch(email)) {
                          return 'Inserisci un indirizzo email valido';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [
                        AutofillHints.telephoneNumber,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Telefono (facoltativo)',
                        hintText: 'Es. +39 333 1234567',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _FormCard(
                title: 'Parteciperai?',
                subtitle:
                    'Seleziona la risposta che descrive meglio la tua situazione.',
                child: Column(
                  children: [
                    _AttendanceOption(
                      value: AttendanceStatus.yes,
                      groupValue: _attendance,
                      icon: Icons.check_circle_outline,
                      title: 'Sì, parteciperò',
                      onChanged: _isSaving
                          ? null
                          : () {
                              _selectAttendance(
                                AttendanceStatus.yes,
                              );
                            },
                    ),
                    const SizedBox(height: 10),
                    _AttendanceOption(
                      value: AttendanceStatus.maybe,
                      groupValue: _attendance,
                      icon: Icons.help_outline,
                      title: 'Forse',
                      onChanged: _isSaving
                          ? null
                          : () {
                              _selectAttendance(
                                AttendanceStatus.maybe,
                              );
                            },
                    ),
                    const SizedBox(height: 10),
                    _AttendanceOption(
                      value: AttendanceStatus.no,
                      groupValue: _attendance,
                      icon: Icons.cancel_outlined,
                      title: 'No, non parteciperò',
                      onChanged: _isSaving
                          ? null
                          : () {
                              _selectAttendance(
                                AttendanceStatus.no,
                              );
                            },
                    ),
                  ],
                ),
              ),
              if (showFoodRequirementsQuestion) ...[
                const SizedBox(height: 18),
                _FormCard(
                  title:
                      'C’è qualcosa che l’organizzatore dovrebbe sapere?',
                  subtitle:
                      'Per esempio allergie, intolleranze o preferenze alimentari.',
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _hasFoodRequirements,
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _hasFoodRequirements = value;

                              if (!value) {
                                _selectedAllergies.clear();
                                _selectedIntolerances.clear();
                                _selectedPreferences.clear();
                                _otherAllergyController.clear();
                                _otherIntoleranceController.clear();
                                _otherPreferenceController.clear();
                              }
                            });
                          },
                    title: Text(
                      _hasFoodRequirements
                          ? 'Sì, ho esigenze alimentari'
                          : 'No, nessuna esigenza particolare',
                    ),
                  ),
                ),
              ],
              if (showFoodDetails) ...[
                const SizedBox(height: 18),
                _FormCard(
                  title: 'Allergie alimentari',
                  subtitle:
                      'Seleziona tutte le allergie che devono essere comunicate all’organizzatore.',
                  child: Column(
                    children: [
                      ..._allergies.map(
                        (allergy) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity:
                              ListTileControlAffinity.leading,
                          value: _selectedAllergies.contains(allergy),
                          title: Text(allergy),
                          onChanged: _isSaving
                              ? null
                              : (selected) {
                                  setState(() {
                                    if (selected ?? false) {
                                      _selectedAllergies.add(allergy);
                                    } else {
                                      _selectedAllergies.remove(allergy);
                                    }
                                  });
                                },
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _otherAllergyController,
                        enabled: !_isSaving,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Altra allergia',
                          hintText:
                              'Scrivi eventuali allergie non presenti nella lista',
                          prefixIcon:
                              Icon(Icons.warning_amber_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _FormCard(
                  title: 'Intolleranze',
                  subtitle:
                      'Seleziona le intolleranze alimentari.',
                  child: Column(
                    children: [
                      ..._intolerances.map(
                        (intolerance) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity:
                              ListTileControlAffinity.leading,
                          value: _selectedIntolerances.contains(
                            intolerance,
                          ),
                          title: Text(intolerance),
                          onChanged: _isSaving
                              ? null
                              : (selected) {
                                  setState(() {
                                    if (selected ?? false) {
                                      _selectedIntolerances.add(
                                        intolerance,
                                      );
                                    } else {
                                      _selectedIntolerances.remove(
                                        intolerance,
                                      );
                                    }
                                  });
                                },
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _otherIntoleranceController,
                        enabled: !_isSaving,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Altra intolleranza',
                          hintText:
                              'Scrivi eventuali intolleranze non presenti nella lista',
                          prefixIcon: Icon(Icons.no_food_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _FormCard(
                  title: 'Preferenze alimentari',
                  subtitle:
                      'Puoi selezionare più di un’opzione.',
                  child: Column(
                    children: [
                      ..._preferences.map(
                        (preference) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity:
                              ListTileControlAffinity.leading,
                          value: _selectedPreferences.contains(
                            preference,
                          ),
                          title: Text(preference),
                          onChanged: _isSaving
                              ? null
                              : (selected) {
                                  setState(() {
                                    if (selected ?? false) {
                                      _selectedPreferences.add(
                                        preference,
                                      );
                                    } else {
                                      _selectedPreferences.remove(
                                        preference,
                                      );
                                    }
                                  });
                                },
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _otherPreferenceController,
                        enabled: !_isSaving,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Altro',
                          hintText:
                              'Alimenti che preferisci non mangiare',
                          prefixIcon: Icon(Icons.edit_note_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              _FormCard(
                title: 'Note',
                subtitle: 'Campo facoltativo.',
                child: TextFormField(
                  controller: _notesController,
                  enabled: !_isSaving,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'Aggiungi eventuali informazioni utili...',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                height: 58,
                child: FilledButton(
                  onPressed:
                      _isSaving ? null : () => _submitGuest(event),
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send_outlined),
                            SizedBox(width: 10),
                            Text(
                              'Invia risposta',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Le informazioni saranno condivise esclusivamente '
                'con l’organizzatore dell’evento.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.black54,
                      height: 1.4,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThankYouPage extends StatelessWidget {
  final Event event;
  final AttendanceStatus attendance;
  final String firstName;

  const _ThankYouPage({
    required this.event,
    required this.attendance,
    required this.firstName,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);

    final eventDate = localizations.formatFullDate(event.dateTime);

    final eventTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(event.dateTime),
      alwaysUse24HourFormat: true,
    );

    String title;
    String message;
    IconData icon;

    switch (attendance) {
      case AttendanceStatus.yes:
        title = 'Grazie, $firstName!';
        message =
            'La tua partecipazione a “${event.name}” è stata confermata.\n\n'
            'Ci vediamo $eventDate alle $eventTime.';
        icon = Icons.check_circle_outline;
        break;

      case AttendanceStatus.maybe:
        title = 'Risposta registrata';
        message =
            'Grazie, $firstName. Hai indicato che forse parteciperai a '
            '“${event.name}”.';
        icon = Icons.help_outline;
        break;

      case AttendanceStatus.no:
        title = 'Risposta registrata';
        message =
            'Grazie, $firstName. L’organizzatore è stato informato '
            'che non parteciperai.';
        icon = Icons.mark_email_read_outlined;
        break;
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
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
                      icon,
                      size: 58,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style:
                        Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style:
                        Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.black54,
                              height: 1.5,
                            ),
                  ),
                  const SizedBox(height: 30),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.restaurant_menu,
                        color: colorScheme.primary,
                      ),
                      title: Text(event.name),
                      subtitle: Text(event.location),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestErrorPage extends StatelessWidget {
  final String title;
  final String message;

  const _GuestErrorPage({
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invito'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.link_off_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style:
                      Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style:
                      Theme.of(context).textTheme.bodyLarge?.copyWith(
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

class _FormCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _FormCard({
    required this.title,
    required this.child,
    this.subtitle,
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
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 7),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      height: 1.4,
                    ),
              ),
            ],
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _AttendanceOption extends StatelessWidget {
  final AttendanceStatus value;
  final AttendanceStatus? groupValue;
  final IconData icon;
  final String title;
  final VoidCallback? onChanged;

  const _AttendanceOption({
    required this.value,
    required this.groupValue,
    required this.icon,
    required this.title,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onChanged,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer.withValues(alpha: 0.7)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : Colors.black.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? colorScheme.primary
                  : Colors.black54,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Radio<AttendanceStatus>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged == null
                  ? null
                  : (_) {
                      onChanged!();
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class _EventDetailRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EventDetailRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 21,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}