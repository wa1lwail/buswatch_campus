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
  String? _spamMessage; // message anti-spam affiché sous le bouton

  static const _blue = Color(0xFF1E3A8A);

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
      _spamMessage = null;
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
        final seconds = wait.inSeconds + 1;
        setState(() {
          _spamMessage =
          'Vous avez déjà signalé un bus sur la ligne ${_selectedLine!.code}. '
              'Réessayez dans ${seconds ~/ 60} min ${seconds % 60} s.';
        });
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

  Widget _buildChoice(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: _blue,
      backgroundColor: Colors.white,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF334155),
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide(color: selected ? _blue : const Color(0xFFCBD5E1)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildStatusChoice(String status) => _buildChoice(
    status,
    _selectedStatus == status,
        () => setState(() => _selectedStatus = status),
  );

  Widget _buildCrowdChoice(int level, String label) => _buildChoice(
    label,
    _selectedCrowdLevel == level,
        () => setState(() => _selectedCrowdLevel = level),
  );

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF475569),
      ),
    ),
  );

  InputDecoration _fieldDecoration(String hint) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
    );
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      disabledBorder: border,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Signaler un bus', style: TextStyle(fontSize: 20)),
            Text('4 choix rapides', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _lines.isEmpty
          ? const Center(child: Text('Aucune ligne disponible'))
          : SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('① Ligne'),
            DropdownButtonFormField<BusLine>(
              initialValue: _selectedLine,
              isExpanded: true,
              decoration: _fieldDecoration('Choisir une ligne'),
              items: _lines.map((line) {
                return DropdownMenuItem(
                  value: line,
                  child: Text('${line.code} · ${line.name}'),
                );
              }).toList(),
              onChanged: _selectLine,
            ),
            _buildLabel('② Arrêt'),
            DropdownButtonFormField<BusStop>(
              key: ValueKey(_selectedLine?.id),
              initialValue: _selectedStop,
              isExpanded: true,
              decoration: _fieldDecoration('Choisir un arrêt'),
              items: _stops.map((stop) {
                return DropdownMenuItem(
                  value: stop,
                  child: Text('${stop.stopOrder}. ${stop.name}'),
                );
              }).toList(),
              onChanged: _selectedLine == null
                  ? null
                  : (stop) => setState(() => _selectedStop = stop),
            ),
            _buildLabel('③ État du bus'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final status in Report.statuses)
                  _buildStatusChoice(status),
              ],
            ),
            _buildLabel('④ Affluence'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildCrowdChoice(1, '1 · Faible'),
                _buildCrowdChoice(2, '2 · Moyenne'),
                _buildCrowdChoice(3, '3 · Élevée'),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _publishing ? null : _publishReport,
                style: FilledButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  _publishing
                      ? 'Publication...'
                      : 'Publier le signalement',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (_spamMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  border: Border.all(color: const Color(0xFFFDBA74)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '⏳ Anti-spam : $_spamMessage',
                  style: const TextStyle(color: Color(0xFF9A3412)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}