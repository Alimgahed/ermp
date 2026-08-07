import 'package:flutter/material.dart';

import '../../../models/domain.dart';

class DemoControlPanel extends StatefulWidget {
  const DemoControlPanel({super.key, required this.child});
  final Widget child;

  @override
  State<DemoControlPanel> createState() => _DemoControlPanelState();
}

class _DemoControlPanelState extends State<DemoControlPanel> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isOpen)
          Positioned(
            bottom: 80,
            right: 20,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              color: Colors.black87,
              child: Container(
                width: 300,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Enterprise Demo Control', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    const Text('Switch Persona:', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    _PersonaButton('HR Recruiter', AppRole.hr),
                    _PersonaButton('Hiring Manager', AppRole.manager),
                    _PersonaButton('Candidate', AppRole.candidate),
                    _PersonaButton('Executive', AppRole.executive),
                    const Divider(color: Colors.white24, height: 32),
                    const Text('Global Actions:', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    _ActionBtn('Generate Mock Candidate', () {}),
                    _ActionBtn('Trigger MS Teams Simulation', () {}),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            backgroundColor: Colors.indigo,
            onPressed: () => setState(() => _isOpen = !_isOpen),
            child: const Icon(Icons.settings, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _PersonaButton extends StatelessWidget {
  const _PersonaButton(this.label, this.role);
  final String label;
  final AppRole role;

  @override
  Widget build(BuildContext context) {
    // We would use Provider or inherited widget to change the global role
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: () {
        // demoStore.role = role
      },
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(label, style: const TextStyle(color: Colors.amber)),
    );
  }
}
