import 'package:flutter/material.dart';

import '../../core/backend.dart';
import '../../l10n/app_localizations.dart';
import '../adaptive_scaffold.dart';
import '../theme/tokens.dart';

/// Placeholder: photo, short fact and a sound clip button (no audio yet).
class InstrumentCardScreen extends StatelessWidget {
  const InstrumentCardScreen({super.key, required this.id});
  final InstrumentId id;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return AdaptiveScaffold(
      title: '${l.instrumentCard}: ${instrumentNames[id]!}',
      body: ListView(
        padding: EdgeInsets.all(t.spaceMd),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: t.fieldOf(id),
              child: Center(
                child: Text(
                  instrumentNames[id]!,
                  style: TextStyle(
                    color: t.onFieldOf(id),
                    fontSize: t.textTitle,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: t.spaceMd),
          Text(l.instrumentCardFact),
          SizedBox(height: t.spaceMd),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.volume_up),
              label: Text(l.playSound),
            ),
          ),
        ],
      ),
    );
  }
}
