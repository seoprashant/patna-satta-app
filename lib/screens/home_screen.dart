import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LiveResults? _data;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Har 60 second mein auto-refresh — result aate hi khud update
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await Api.fetchResults();
      if (mounted) setState(() { _data = data; _error = null; });
    } catch (e) {
      if (mounted && _data == null) setState(() => _error = e.toString());
    }
  }

  String _updatedLabel() {
    final raw = _data?.lastUpdated ?? '';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return '';
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ap = dt.hour >= 12 ? 'PM' : 'AM';
    return 'Updated: $h:$m $ap';
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _ErrorView(message: _error!, onRetry: () {
        setState(() => _error = null);
        _load();
      });
    }
    if (_data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Patna wale games sabse upar
    final games = [..._data!.games];
    games.sort((a, b) {
      if (a.isPatna != b.isPatna) return a.isPatna ? -1 : 1;
      return 0;
    });

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('🎯 Aaj Ke Live Results',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800)),
                Text(_updatedLabel(),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.greenAccent)),
              ],
            ),
          ),
          ...games.map((g) => _GameCard(game: g)),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  final GameResult game;
  const _GameCard({required this.game});

  @override
  Widget build(BuildContext context) {
    final gold = const Color(0xFFD4AF37);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: game.isPatna ? gold : Colors.white12,
          width: game.isPatna ? 1.4 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.isPatna ? '⭐ ${game.name}' : game.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: game.isPatna ? gold : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('🕒 ${game.time}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white54)),
                ],
              ),
            ),
            _NumBox(label: 'KAL', value: game.yesterday, dim: true),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded,
                size: 18, color: Colors.white38),
            const SizedBox(width: 10),
            _NumBox(
              label: 'AAJ',
              value: game.declared ? game.today : '⏳',
              dim: false,
              green: game.declared,
            ),
          ],
        ),
      ),
    );
  }
}

class _NumBox extends StatelessWidget {
  final String label;
  final String value;
  final bool dim;
  final bool green;
  const _NumBox(
      {required this.label,
      required this.value,
      this.dim = false,
      this.green = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 10, color: Colors.white38)),
        const SizedBox(height: 2),
        Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: green
                ? const Color(0xFF14532D)
                : (dim ? Colors.white10 : Colors.white12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: green
                  ? const Color(0xFF4ADE80)
                  : (dim ? Colors.white60 : Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.white38),
            const SizedBox(height: 12),
            const Text('Internet check karein',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.white54)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Dobara Try Karein'),
            ),
          ],
        ),
      ),
    );
  }
}
