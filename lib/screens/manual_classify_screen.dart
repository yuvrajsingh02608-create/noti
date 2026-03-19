import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:pingwise/services/ai_service.dart';
import 'package:pingwise/services/database_service.dart';
import 'package:pingwise/models/notification_model.dart';

class ManualClassifyScreen extends StatefulWidget {
  const ManualClassifyScreen({super.key});

  @override
  State<ManualClassifyScreen> createState() => _ManualClassifyScreenState();
}

class _ManualClassifyScreenState extends State<ManualClassifyScreen> {
  final TextEditingController _appController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _appController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _classify() async {
    if (_bodyController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = null;
    });

    final res =
        await AIService.classify(_appController.text, _bodyController.text);

    if (!mounted) return;
    setState(() {
      _result = res;
      _isLoading = false;
    });
  }

  Future<void> _save() async {
    if (_result == null) return;

    final n = NotificationModel(
      app: _appController.text.isEmpty ? "Direct" : _appController.text,
      title: "Manual Entry",
      body: _bodyController.text,
      priority: (_result!['priority'] as String).toUpperCase().trim(),
      reason: _result!['reason'],
      action: _result!['action'],
      emoji: _result!['emoji'],
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await DatabaseService.instance.insert(n);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('✓ Saved to list')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('New Analysis',
              style: TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Paste or type any notification:',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 16),
            _buildField(_appController, "App name (optional)", 1),
            const SizedBox(height: 12),
            _buildField(_bodyController, "Paste notification text here...", 5),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _classify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7B5CF6),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('🤖 Classify with AI →',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 32),
              _buildResultCard(),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _result = null;
                        _appController.clear();
                        _bodyController.clear();
                      }),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.white.withOpacity(0.1)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Clear',
                          style: TextStyle(color: Color(0xFF6B7280))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _getPriorityColor(_result!['priority']),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Save to List',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, int lines) {
    return TextField(
      controller: ctrl,
      maxLines: lines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF6B7280)),
        filled: true,
        fillColor: const Color(0xFF0D0D14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildResultCard() {
    final color = _getPriorityColor(_result!['priority']);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(_result!['emoji'], style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(8)),
            child: Text(_result!['priority'],
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.white)),
          ),
          const SizedBox(height: 20),
          Text(_result!['reason'],
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
          const SizedBox(height: 8),
          Text(_result!['action'],
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Color _getPriorityColor(String p) {
    if (p == 'IMPORTANT') return const Color(0xFFFF3B30);
    if (p == 'DIGEST') return const Color(0xFF3B82F6);
    return const Color(0xFF6B7280); // SPAM
  }
}
