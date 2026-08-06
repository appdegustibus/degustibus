import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _openEventCodeDialog(
    BuildContext context,
  ) async {
    final controller = TextEditingController();

    final eventCode = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Partecipa a un invito'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization:
                TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Codice evento',
              hintText: 'Es. DG-A7K4P2',
              prefixIcon: Icon(Icons.key_outlined),
            ),
            onSubmitted: (value) {
              Navigator.of(dialogContext).pop(value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(),
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(
                  controller.text,
                );
              },
              child: const Text('Continua'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (eventCode == null || !context.mounted) {
      return;
    }

    final normalizedCode =
        eventCode.trim().toUpperCase();

    if (normalizedCode.isEmpty) {
      return;
    }

    context.go('/e/$normalizedCode');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color:
                          colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.restaurant_menu,
                      size: 58,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'DeGustibus',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Organizza pranzi, cene ed eventi\n'
                    'rispettando le esigenze di tutti.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Raccogli allergie, intolleranze e '
                    'preferenze alimentari tramite un semplice link.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label:
                          const Text('Crea un evento'),
                      onPressed: () =>
                          context.push('/create'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      icon:
                          const Icon(Icons.event_note_outlined),
                      label:
                          const Text('I miei eventi'),
                      onPressed: () =>
                          context.push('/events'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: TextButton.icon(
                      icon: const Icon(Icons.link),
                      label: const Text(
                        'Partecipa a un invito',
                      ),
                      onPressed: () =>
                          _openEventCodeDialog(context),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Semplice per chi organizza.\n'
                    'Chiaro per chi partecipa.',
                    textAlign: TextAlign.center,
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