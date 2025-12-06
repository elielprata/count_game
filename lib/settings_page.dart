import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models.dart';
import 'tts_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Acessibilidade & Nível')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Alto contraste'),
            subtitle: const Text('Fundo escuro, texto e contornos fortes'),
            value: settings.highContrast,
            onChanged: (v) => settings.setHighContrast(v),
          ),
          SwitchListTile(
            title: const Text('Leitura por voz (TTS)'),
            subtitle: const Text('Narra números e feedback'),
            value: settings.ttsEnabled,
            onChanged: (v) {
              settings.setTtsEnabled(v);
              context.read<TtsService>().setEnabled(v);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Opções visíveis por rodada'),
            subtitle: const Text('Menos opções = menos distração'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [2, 3, 4].map((n) {
                final selected = settings.optionsCount == n;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text('$n'),
                    selected: selected,
                    onSelected: (_) => settings.setOptionsCount(n),
                  ),
                );
              }).toList(),
            ),
          ),
          ListTile(
            title: const Text('Intervalo de números'),
            subtitle: const Text('Comece pequeno e evolua'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 8,
              children: [5, 10, 20].map((max) {
                final selected = settings.maxNumber == max;
                return ChoiceChip(
                  label: Text('1–$max'),
                  selected: selected,
                  onSelected: (_) => settings.setMaxNumber(max),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Dica: sessões curtas (2–5 minutos) e feedback imediato ajudam na atenção.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
