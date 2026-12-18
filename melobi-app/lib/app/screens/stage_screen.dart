import 'package:flutter/material.dart';

import '../../core/backend.dart';
import '../../l10n/app_localizations.dart';
import '../adaptive_scaffold.dart';
import '../backend/backend_controller.dart';
import '../routes.dart';
import '../theme/tokens.dart';

/// Placeholder for the band stage. Landscape-locked: six players and a stage
/// need the width, on phone and tablet alike.
class StageScreen extends StatefulWidget {
  const StageScreen({super.key});

  @override
  State<StageScreen> createState() => _StageScreenState();
}

class _StageScreenState extends State<StageScreen> {
  // Used only when there is no backend (tests of the shell alone).
  bool _localPlaying = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final backend = BackendScope.maybeOf(context);
    final playing = backend?.playing ?? _localPlaying;
    final t = context.tokens;
    return LandscapeLock(
      child: AdaptiveScaffold(
        title: l.stageTitle,
        actions: [
          IconButton(
            key: const Key('open-settings'),
            iconSize: 32,
            tooltip: l.settings,
            constraints: BoxConstraints.tightFor(
              width: t.childTouch,
              height: t.childTouch,
            ),
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(t.spaceMd),
              child: Text(l.stageHint),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: t.spaceMd),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: t.spaceMd,
                  runSpacing: t.spaceMd,
                  children: [
                    for (final id in InstrumentId.values) _PlayerTile(id: id),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(t.spaceMd),
              child: FilledButton.icon(
                key: const Key('band-toggle'),
                onPressed: () => backend != null
                    ? backend.setBandPlaying(!playing)
                    : setState(() => _localPlaying = !playing),
                icon: Icon(playing ? Icons.stop : Icons.play_arrow),
                label: Text(playing ? l.bandStop : l.bandPlay),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({required this.id});
  final InstrumentId id;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.fieldOf(id),
      borderRadius: BorderRadius.circular(t.radiusMd),
      child: InkWell(
        key: Key('player-${id.name}'),
        borderRadius: BorderRadius.circular(t.radiusMd),
        onTap: () => Navigator.pushNamed(context, Routes.instrument(id)),
        child: SizedBox(
          width: 120,
          height: 80,
          child: Center(
            child: Text(
              instrumentNames[id]!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: t.onFieldOf(id),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
