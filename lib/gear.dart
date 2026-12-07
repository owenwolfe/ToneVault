import 'dart:math' as math;

import 'package:flutter/material.dart';

class GearChecklist extends StatefulWidget {
  const GearChecklist(this.label, this.settings, {super.key});
  final String label, settings;
  @override
  State<GearChecklist> createState() => _GearChecklistState();
}

class _GearChecklistState extends State<GearChecklist> {
  final checked = <int>{};
  static final control = RegExp(
    r'\b([A-Za-z]+)(?:\s*[:=]\s*|\s+)(10(?:\.0+)?|[0-9](?:\.\d+)?)(?![\d.%/a-zA-Z])',
  );
  @override
  Widget build(BuildContext context) {
    final knobs = widget.label == 'Guitar'
        ? <RegExpMatch>[]
        : control.allMatches(widget.settings).toList();
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(title: Text(widget.label), subtitle: Text(widget.settings)),
          for (var i = 0; i < math.max(1, knobs.length); i++)
            CheckboxListTile(
              value: checked.contains(i),
              onChanged: (v) => setState(() {
                if (v == true) {
                  checked.add(i);
                } else {
                  checked.remove(i);
                }
              }),
              title: Text(
                knobs.isEmpty
                    ? 'Set ${widget.label.toLowerCase()}'
                    : knobs[i][0]!,
              ),
              secondary: knobs.isEmpty
                  ? null
                  : Transform.rotate(
                      angle:
                          (double.parse(knobs[i][2]!) / 10 - 0.5) *
                          1.5 *
                          math.pi,
                      child: const CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.black87,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            width: 3,
                            height: 12,
                            child: ColoredBox(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
