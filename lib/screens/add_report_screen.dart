import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/anti_spam_service.dart';

class AddReportScreen extends StatefulWidget {
  final int? initialLineId;

  const AddReportScreen({
    super.key,
    this.initialLineId,
  });

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final BusRepository _repository = BusRepository();
  late final AntiSpamService _antiSpamService =
  AntiSpamService(_repository);

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];

  BusLine? _selectedLine;
  BusStop? _selectedStop;

  String? _selectedStatus;
  int? _selectedCrowdLevel;

  bool _loading = true;
  bool _publishing = false;

  @override
  void initState() {
    super.initState();
    _loadLines();
  }

  Future<void> _loadLines() async {
    try {
      final lines = await _repository.getLines();

      if (!mounted) return;

      setState(() {
        _lines = lines;
        _loading = false;
      });

      if (widget.initialLineId != null) {
        BusLine? line;

        for (final item in lines) {
          if (item.id == widget.initialLineId) {
            line = item;
            break;
          }
        }

        if (line != null) {
          await _selectLine(line);
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);
      _showMessage('Erreur de chargement: $e');
    }
  }

  Future<void> _selectLine(BusLine? line) async {
    setState(() {
      _selectedLine = line;
      _selectedStop = null;
      _stops = [];
    });

    if (line == null || line.id == null) return;

    try {
      final stops = await _repository.getStops(line.id!);

      if (!mounted) return;

      setState(() {
        _stops = stops;
      });
    } catch (e) {
      _showMessage('Erreur de chargement des arrêts: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _publishReport() async {
    if (_selectedLine == null ||
        _selectedStop == null ||
        _selectedStatus == null ||
        _selectedCrowdLevel == null) {
      _showMessage('Veuillez remplir tous les champs.');
      return;
    }

    setState(() => _publishing = true);

    try {
      final wait = await _antiSpamService.remainingWait(
        _selectedLine!.id!,
      );

      if (!mounted) return;

      if (wait != null) {
        _showMessage(
          'Réessayez dans ${wait.inSeconds + 1} s.',
        );
        return;
      }

      final report = Report(
        lineId: _selectedLine!.id!,
        stopId: _selectedStop!.id!,
        status: _selectedStatus!,
        crowdLevel: _selectedCrowdLevel!,
        createdAt: DateTime.now(),
      );

      await _repository.insertReport(report);

      if (!mounted) return;

      _showMessage('Signalement publié avec succès !');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Erreur: $e');
    } finally {
      if (mounted) {
        setState(() => _publishing = false);
      }
    }
  }

  Widget _buildStatusChoice(String status) {
    return ChoiceChip(
      label: Text(status),
      selected: _selectedStatus == status,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
      },
    );
  }

  Widget _buildCrowdChoice(int level, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedCrowdLevel == level,
      onSelected: (selected) {
        setState(() {
          _selectedCrowdLevel = selected ? level : null;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau signalement'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _lines.isEmpty
          ? const Center(child: Text('Aucune ligne disponible'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ligne de bus',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<BusLine>(
              value: _selectedLine,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Choisir une ligne',
              ),
              items: _lines.map((line) {
                return DropdownMenuItem(
                  value: line,
                  child: Text('${line.code} - ${line.name}'),
                );
              }).toList(),
              onChanged: _selectLine,
            ),

            const SizedBox(height: 20),

            const Text(
              'Arrêt',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<BusStop>(
              value: _selectedStop,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Choisir un arrêt',
              ),
              items: _stops.map((stop) {
                return DropdownMenuItem(
                  value: stop,
                  child: Text(stop.name),
                );
              }).toList(),
              onChanged: _selectedLine == null
                  ? null
                  : (stop) {
                setState(() {
                  _selectedStop = stop;
                });
              },
            ),

            const SizedBox(height: 24),

            const Text(
              'État du bus',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildStatusChoice('PASSAGE'),
                _buildStatusChoice('COMPLET'),
                _buildStatusChoice('RETARD'),
                _buildStatusChoice('PANNE'),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Niveau d’affluence',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              children: [
                _buildCrowdChoice(1, '1 - Faible'),
                _buildCrowdChoice(2, '2 - Moyen'),
                _buildCrowdChoice(3, '3 - Élevé'),
              ],
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                _publishing ? null : _publishReport,
                icon: _publishing
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.send),
                label: Text(
                  _publishing ? 'Publication...' : 'Publier',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
