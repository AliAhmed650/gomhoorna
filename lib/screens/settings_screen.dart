import 'package:flutter/material.dart';

import '../data/fans_repo.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onSaved;
  const SettingsScreen({super.key, required this.onSaved});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _name = TextEditingController();
  String? _team;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    FansRepo.load().then((d) {
      if (!mounted) return;
      setState(() {
        _name.text = d.name;
        _team = d.myTeam;
        _loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await FansRepo.saveProfile(_name.text, _team);
    widget.onSaved();
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحفظ ✅')));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const AppHeader(),
        const SectionTitle('الإعدادات'),
        if (!_loaded)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator(color: C.accent)),
          )
        else ...[
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('اسمك', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              TextField(
                controller: _name,
                maxLength: 24,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: C.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: C.border),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text('فريقك', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in FansRepo.teams)
                    ChoiceChip(
                      label: Text(t),
                      selected: _team == t,
                      showCheckmark: false,
                      selectedColor: C.primary,
                      backgroundColor: C.bg,
                      side: const BorderSide(color: C.border),
                      onSelected: (_) => setState(() => _team = t),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: C.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('حفظ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              ),
            ]),
          ),
          Panel(
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, color: C.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    '$appName • النسخة 0.1.0\n$tagline\n'
                    '${FansRepo.useFirebase ? 'الجماهير: أونلاين ☁️' : 'الجماهير: محلي على الموبايل'}',
                    style: const TextStyle(color: C.muted, height: 1.6)),
              ),
            ]),
          ),
        ],
      ],
    );
  }
}
