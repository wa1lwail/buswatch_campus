import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../widgets/status_badge.dart';
import '../widgets/stop_timeline_tile.dart';
import 'add_report_screen.dart';

class LineDetailScreen extends StatefulWidget {
  final BusLine line;

  const LineDetailScreen({super.key, required this.line});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  final _repository = BusRepository();

  List<BusStop> _stops = [];
  Report? _last;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final stops = await _repository.getStops(widget.line.id!);
      final last = await _repository.getLatestReport(widget.line.id!);
      if (!mounted) return;
      setState(() {
        _stops = stops;
        _last = last;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Erreur de chargement : $e';
      });
    }
  }

  Future<void> _report() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddReportScreen(),
        // L'écran de signalement peut lire l'id de la ligne ici.
        settings: RouteSettings(arguments: widget.line.id),
      ),
    );
    if (mounted) _load(); // nouvel ETA au retour
  }

  @override
  Widget build(BuildContext context) {
    final total = _stops.fold<int>(0, (sum, stop) => sum + stop.minsFromPrev);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.line.code} · ${widget.line.name}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              '${_stops.length} arrêts · durée totale ≈ $total min',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        onPressed: _report,
        icon: const Icon(Icons.add),
        label: Text('Signaler sur ${widget.line.code}'),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    final etas = EtaCalculator.compute(_stops, _last);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          _buildLastReport(),
          const SizedBox(height: 16),
          const Text(
            'ARRÊTS DE LA LIGNE',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < etas.length; i++)
            StopTimelineTile(item: etas[i], isLast: i == etas.length - 1),
        ],
      ),
    );
  }

  Widget _buildLastReport() {
    final last = _last;
    final isRecent = last != null &&
        DateTime.now().difference(last.createdAt) <= EtaCalculator.recentWindow;

    if (!isRecent) {
      return const Card(
        color: Colors.white,
        child: ListTile(title: Text('Aucun signalement récent')),
      );
    }

    return Card(
      color: Colors.white,
      child: ListTile(
        title: Text(
          'Bus vu à ${last.stopName} · '
              '${EtaCalculator.formatHHmm(last.createdAt)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Dernier signalement · affluence ${last.crowdLevel}/3'),
        trailing: StatusBadge(status: last.status),
      ),
    );
  }
}