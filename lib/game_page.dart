import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'models.dart';
import 'tts_service.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late List<int> _numbers;
  late List<int> _quantities;
  int? _selectedNumber;
  int? _selectedQuantity;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    final settings = context.read<SettingsModel>();
    final max = settings.maxNumber;
    final optionsCount = settings.optionsCount;
    final rand = Random();
    final set = <int>{};

    while (set.length < optionsCount) {
      set.add(rand.nextInt(max) + 1);
    }

    _numbers = set.toList()..sort();
    _quantities = List<int>.from(_numbers)..shuffle(rand);
    _selectedNumber = null;
    _selectedQuantity = null;

    setState(() {});
  }

  void _onTapNumber(int value) async {
    setState(() => _selectedNumber = value);
    await context.read<TtsService>().speak(value.toString());
  }

  Future<void> _onTapQuantity(int value) async {
    if (_selectedNumber == null) {
      await context.read<TtsService>().speak('Selecione um número primeiro');
      return;
    }

    final stats = context.read<StatsModel>();
    final success = value == _selectedNumber;

    if (success) {
      stats.record(success: true);
      HapticFeedback.selectionClick();
      await context.read<TtsService>().speak('Acertou: ${value.toString()}');
      setState(() => _showSuccess = true);
    } else {
      stats.record(success: false);
      HapticFeedback.lightImpact();
      await context.read<TtsService>().speak('Tente outra vez');
      setState(() {
        _selectedQuantity = value;
      });

      await Future.delayed(const Duration(microseconds: 500));

      if (mounted) {
        setState(() => _selectedQuantity = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Semantics(
                label: 'Escolha um número',
                child: Text(
                  '1) Escolha um número',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: _numbers
                  .map(
                    (n) => _NumberCard(
                      value: n,
                      selected: _selectedNumber == n,
                      onTap: () => _onTapNumber(n),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Semantics(
                label: 'Agora escolha a quantidade correspondente',
                child: Text(
                  '2) Agora toque na quantidade correspondente',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: _quantities
                  .map(
                    (q) => _QuantityCard(
                      value: q,
                      selected: _selectedQuantity == q,
                      isCandidate: _selectedNumber != null,
                      onTap: () => _onTapQuantity(q),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            // Controles
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Nova rodada'),
                    onPressed: _generateRound,
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Zerar placar'),
                    onPressed: () => context.read<StatsModel>().reset(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Info do nível
            Text(
              'Nível: 1–${settings.maxNumber} | Opções: ${settings.optionsCount}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
          ],
        ),
        if (_showSuccess)
          _SuccessOverlay(
            onNext: () {
              setState(() => _showSuccess = false);
              _generateRound();
            },
            number: _selectedNumber ?? 0,
            color: colorScheme.primary,
          ),
      ],
    );
  }
}

class _NumberCard extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onTap;
  const _NumberCard({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = selected ? colorScheme.primary : colorScheme.outline;
    final bg =
        selected ? colorScheme.primary.withOpacity(0.1) : colorScheme.surface;
    return Semantics(
      label: 'Número $value',
      button: true,
      selected: selected,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(minWidth: 120, maxWidth: 120, minHeight: 80),
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor, width: 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Center(
              child: Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityCard extends StatelessWidget {
  final int value;
  final bool selected;
  final bool isCandidate;
  final VoidCallback onTap;

  const _QuantityCard({
    required this.value,
    required this.selected,
    required this.isCandidate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final borderColor =
        selected ? Colors.red : (isCandidate ? cs.primary : cs.outline);
    final bg = selected ? Colors.red.withOpacity(0.08) : cs.surface;

    return Semantics(
      label: 'Quantidade $value',
      button: true,
      selected: selected,
      child: IntrinsicWidth(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 120,
            maxWidth: 260,
            minHeight: 100,
          ),
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: borderColor, width: 2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: _Dots(value: value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int value;
  const _Dots({required this.value});

  @override
  Widget build(BuildContext context) {
    // ATÉ 5 → linha única
    if (value <= 5) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          value,
          (_) => const _Dot(),
        ),
      );
    }

    // ACIMA DE 5 → dividir igualmente em duas linhas
    final top = (value / 2).ceil(); // ex: 7 → 4
    final bottom = value - top; // ex: 7 → 3

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(top, (_) => const _Dot()),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(bottom, (_) => const _Dot()),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _SuccessOverlay extends StatelessWidget {
  final VoidCallback onNext;
  final int number;
  final Color color;
  const _SuccessOverlay({
    required this.onNext,
    required this.number,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Acertou, número $number',
      child: Container(
        color: Colors.black.withOpacity(0.6),
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 72, color: color),
                  const SizedBox(height: 8),
                  const Text(
                    'Muito bem!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Você pareou o número $number.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Próxima rodada'),
                    onPressed: onNext,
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
