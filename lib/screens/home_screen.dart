import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../widgets/line_card.dart';
import '../widgets/status_badge.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = BusRepository();

  List<BusLine> _lines = [];
  List<Report> _reports = [];
  final Map<int, int> _stopCounts = {};
  final Map<int, Report?> _lastReports = {};

  String _query = '';
  bool _loading = true;
  String? _error;
  int _request = 0; // pour ignorer le résultat d'une ancienne recherche

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    try {
      final lines = await _repository.searchLines(_query);
      for (final line in lines) {
        final id = line.id!;
        _stopCounts[id] = (await _repository.getStops(id)).length;
        _lastReports[id] = await _repository.getLatestReport(id);
      }
      final reports = await _repository.getRecentReports(limit: 5);

      if (!mounted || request != _request) return;
      setState(() {
        _lines = lines;
        _reports = reports;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _error = 'Erreur de chargement : $e';
      });
    }
  }

  /// Ouvre un écran puis recharge les données au retour.
  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Text('🚌 BusWatch Campus'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (value) {
                _query = value;
                _load();
              },
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne ou un arrêt...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        onPressed: () => _open(const AddReportScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Signaler un bus'),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          const _SectionTitle('LIGNES'),
          if (_lines.isEmpty) const Text('Aucune ligne trouvée.'),
          for (final line in _lines)
            LineCard(
              line: line,
              stopCount: _stopCounts[line.id] ?? 0,
              lastReport: _lastReports[line.id],
              onTap: () => _open(LineDetailScreen(line: line)),
            ),
          const SizedBox(height: 12),
          const _SectionTitle('DERNIERS SIGNALEMENTS'),
          if (_reports.isEmpty) const Text('Aucun signalement pour le moment.'),
          for (final report in _reports)
            Card(
              color: Colors.white,
              child: ListTile(
                title: Text('${report.lineCode} · ${report.stopName}'),
                subtitle: Text(
                  '${_timeLabel(report.createdAt)} · '
                      'affluence ${report.crowdLevel}/3',
                ),
                trailing: StatusBadge(status: report.status),
              ),
            ),
        ],
      ),
    );
  }

  String _timeLabel(DateTime date) {
    final age = DateTime.now().difference(date);
    if (age <= EtaCalculator.recentWindow) return 'il y a ${age.inMinutes} min';
    return 'à ${EtaCalculator.formatHHmm(date)}';
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF475569),
      ),
    ),
  );
}