import 'package:flutter/material.dart';

import '../../core/backend.dart';
import '../../l10n/app_localizations.dart';
import '../settings/settings_scope.dart';
import '../settings/settings_store.dart';
import '../theme/tokens.dart';
import 'pin_dialog.dart';

class AdultScreen extends StatelessWidget {
  const AdultScreen({super.key});

  static const keyNames = [
    'C',
    'C♯',
    'D',
    'E♭',
    'E',
    'F',
    'F♯',
    'G',
    'A♭',
    'A',
    'B♭',
    'B',
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = SettingsScope.of(context);
    final t = context.tokens;
    final scaleNames = {
      ScaleId.bac: l.scaleBac,
      ScaleId.nam: l.scaleNam,
      ScaleId.tayNguyen: l.scaleTayNguyen,
      ScaleId.unlocked: l.scaleUnlocked,
    };

    Widget slider(
      String label,
      int value,
      int min,
      int max,
      Key k,
      ValueChanged<int> on,
    ) {
      return ListTile(
        title: Text('$label: $value'),
        subtitle: Slider(
          key: k,
          value: value.toDouble().clamp(min.toDouble(), max.toDouble()),
          min: min.toDouble(),
          max: max.toDouble(),
          onChanged: (v) => on(v.round()),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.adultMode)),
      body: ListView(
        padding: EdgeInsets.all(t.spaceMd),
        children: [
          slider(
            l.tempo,
            s.tempo,
            SettingsStore.tempoMin,
            SettingsStore.tempoMax,
            const Key('adult-tempo'),
            s.setTempo,
          ),
          ListTile(
            title: Text(l.key),
            trailing: DropdownButton<int>(
              key: const Key('adult-key'),
              value: s.key,
              items: [
                for (var i = 0; i < 12; i++)
                  DropdownMenuItem(value: i, child: Text(keyNames[i])),
              ],
              onChanged: (v) => s.setKey(v ?? 0),
            ),
          ),
          ListTile(
            title: Text(l.scale),
            trailing: DropdownButton<ScaleId>(
              key: const Key('adult-scale'),
              value: s.scale,
              items: [
                for (final id in ScaleId.values)
                  DropdownMenuItem(value: id, child: Text(scaleNames[id]!)),
              ],
              onChanged: (v) => s.setScale(v ?? ScaleId.bac),
            ),
          ),
          slider(
            l.reverb,
            s.reverb,
            0,
            SettingsStore.levelMax,
            const Key('adult-reverb'),
            s.setReverb,
          ),
          slider(
            l.master,
            s.master,
            0,
            SettingsStore.levelMax,
            const Key('adult-master'),
            s.setMaster,
          ),
          const Divider(),
          Text(l.maxConnection, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: t.spaceSm),
          _HostField(
            initial: s.maxHost,
            onSaved: s.setMaxHost,
            label: l.maxHost,
          ),
          const Divider(),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              key: const Key('adult-change-pin'),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final changed = await showPinGate(context, forceCreate: true);
                if (changed) {
                  messenger.showSnackBar(SnackBar(content: Text(l.pinChanged)));
                }
              },
              child: Text(l.pinChange),
            ),
          ),
        ],
      ),
    );
  }
}

class _HostField extends StatefulWidget {
  const _HostField({
    required this.initial,
    required this.onSaved,
    required this.label,
  });
  final String initial;
  final String label;
  final ValueChanged<String> onSaved;

  @override
  State<_HostField> createState() => _HostFieldState();
}

class _HostFieldState extends State<_HostField> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('adult-host'),
    controller: _c,
    keyboardType: TextInputType.number,
    decoration: InputDecoration(
      labelText: widget.label,
      border: const OutlineInputBorder(),
    ),
    onChanged: widget.onSaved,
  );
}
