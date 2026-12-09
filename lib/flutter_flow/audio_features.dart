import 'package:flutter/material.dart';

/// To re-enable audio, set this to true, remove the "Disable audio features"
/// and "Verify audio plugins remain excluded" steps from codemagic.yaml, then
/// run `flutter pub get` to regenerate the iOS plugin registration.
const bool audioFeaturesEnabled = false;

class AudioTemporarilyDisabledPage extends StatelessWidget {
  const AudioTemporarilyDisabledPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Audio temporarily unavailable')),
    body: const AudioTemporarilyDisabledNotice(),
  );
}

class AudioTemporarilyDisabledNotice extends StatelessWidget {
  const AudioTemporarilyDisabledNotice({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.volume_off_outlined, size: 40),
          const SizedBox(height: 12),
          Text(
            'Audio features are temporarily disabled.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    ),
  );
}

Widget audioPageOrUnavailable(Widget page) =>
    audioFeaturesEnabled ? page : const AudioTemporarilyDisabledPage();
