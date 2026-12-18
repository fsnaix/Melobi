import 'package:flutter/material.dart';

import '../../core/backend.dart';
import '../../l10n/app_localizations.dart';
import '../adaptive_scaffold.dart';
import '../routes.dart';
import '../settings/settings_scope.dart';
import '../theme/tokens.dart';

/// Placeholder for one instrument's play surface (landscape-locked), with the
/// child-visible free-scale toggle and the once-only gesture hint.
class InstrumentScreen extends StatefulWidget {
  const InstrumentScreen({super.key, required this.id});
  final InstrumentId id;

  @override
  State<InstrumentScreen> createState() => _InstrumentScreenState();
}

class _InstrumentScreenState extends State<InstrumentScreen> {
  bool? _showHint;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final s = SettingsScope.of(context);
    final id = widget.id;
    if (_showHint == null) {
      // Show the hint for this visit and remember it was seen, even if the
      // child never taps "got it".
      _showHint = !s.hintSeen(id);
      if (_showHint!) {
        WidgetsBinding.instance.addPostFrameCallback((_) => s.markHintSeen(id));
      }
    }
    final showHint = _showHint!;
    final onField = t.onFieldOf(id);
    return LandscapeLock(
      child: AdaptiveScaffold(
        title: instrumentNames[id]!,
        backgroundColor: t.fieldOf(id),
        foregroundColor: onField,
        maxContentWidth: double.infinity,
        actions: [
          IconButton(
            key: const Key('open-card'),
            iconSize: 32,
            tooltip: l.openCard,
            constraints: BoxConstraints.tightFor(
              width: t.childTouch,
              height: t.childTouch,
            ),
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.pushNamed(context, Routes.card(id)),
          ),
          Row(
            children: [
              Text(l.freeScale, style: TextStyle(color: onField)),
              // The global Unlocked scale already frees every instrument, so
              // the switch then shows on and cannot be changed (see
              // `stepToMidi`). The backend follows the store.
              Switch(
                key: const Key('free-scale'),
                value: s.freeScale(id) || s.scale == ScaleId.unlocked,
                onChanged: s.scale == ScaleId.unlocked
                    ? null
                    : (v) => s.setFreeScale(id, v),
              ),
            ],
          ),
        ],
        body: Stack(
          children: [
            Center(
              child: Text(
                l.instrumentPlaceholder,
                style: TextStyle(color: onField, fontSize: t.textTitle),
              ),
            ),
            if (showHint)
              Positioned(
                left: t.spaceMd,
                right: t.spaceMd,
                bottom: t.spaceMd,
                child: Card(
                  key: const Key('gesture-hint'),
                  child: Padding(
                    padding: EdgeInsets.all(t.spaceMd),
                    child: Row(
                      children: [
                        Expanded(child: Text(l.hintSwipe)),
                        TextButton(
                          key: const Key('hint-dismiss'),
                          onPressed: () => setState(() => _showHint = false),
                          child: Text(l.hintGotIt),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
