/// Plain-text version of a formulation for copying into chat or notes.
///
/// Built from the same `inputs` / `outputs` maps the preview screen uses, so
/// it works for both fresh previews and saved formulations.
String formulationSummary({
  required Map<String, dynamic> inputs,
  required Map<String, dynamic> outputs,
  required bool isCorrection,
  String? clientName,
}) {
  String? text(dynamic value) {
    final s = value?.toString().trim();
    return (s == null || s.isEmpty || s == 'null') ? null : s;
  }

  String? tone(dynamic profile, dynamic fallback) {
    if (profile is Map) {
      final display = text(profile['display']);
      if (display != null) return display;
    }
    return text(fallback);
  }

  final lines = <String>[
    [
      isCorrection ? 'Color correction' : 'Color formulation',
      if (text(clientName) != null) text(clientName)!,
    ].join(' for '),
  ];

  if (isCorrection) {
    final current = [
      if (text(inputs['previousColorLevel']) != null)
        'level ${text(inputs['previousColorLevel'])}',
      tone(inputs['previousToneProfile'], inputs['previousColorTone']),
    ].whereType<String>().join(' ');
    final target = [
      if (text(inputs['targetLevel']) != null)
        'level ${text(inputs['targetLevel'])}',
      tone(inputs['targetToneProfile'], inputs['targetTone']),
    ].whereType<String>().join(' ');
    if (text(inputs['naturalBaseLevel']) != null) {
      lines.add('NBL: ${text(inputs['naturalBaseLevel'])}');
    }
    if (current.isNotEmpty) lines.add('Current: $current');
    if (target.isNotEmpty) lines.add('Target: $target');
  } else {
    final parts = <String>[
      if (text(inputs['naturalBaseLevel']) != null)
        'NBL ${text(inputs['naturalBaseLevel'])}',
      if (text(inputs['greyPercentage']) != null)
        'Grey ${text(inputs['greyPercentage'])}%',
      if (text(inputs['desiredLevel']) != null)
        'Desired level ${text(inputs['desiredLevel'])}',
    ];
    if (parts.isNotEmpty) lines.add(parts.join(', '));
    final desiredTone = tone(
      inputs['desiredToneProfile'] ?? inputs['toneProfile'],
      inputs['desiredTone'],
    );
    if (desiredTone != null) lines.add('Tone: $desiredTone');
  }

  final developer = text(outputs['developerVolume']);
  final ratio = text(outputs['mixingRatio']);
  if (developer != null) lines.add('Developer: $developer vol');
  if (ratio != null) lines.add('Mixing ratio: $ratio');

  final steps = outputs['steps'];
  if (steps is List && steps.isNotEmpty) {
    lines.add('');
    lines.add('Steps:');
    var index = 1;
    for (final step in steps.whereType<Map>()) {
      final title = text(step['title']);
      final description = text(step['description']);
      final body = [title, description].whereType<String>().join(': ');
      if (body.isNotEmpty) lines.add('${index++}. $body');
    }
  }

  if (outputs['executable'] == false) {
    final gates = outputs['gates'];
    final messages =
        gates is List
            ? gates
                .whereType<Map>()
                .map((gate) => text(gate['message']))
                .whereType<String>()
                .toSet()
            : const <String>{};
    lines.add('');
    lines.add('Staged service required.');
    lines.addAll(messages);
  }

  final note = text(outputs['noteToStylist']);
  if (note != null && !lines.contains(note)) {
    lines.add('');
    lines.add('Note: $note');
  }

  final clientNotes = text(inputs['longDescription']);
  if (clientNotes != null) {
    lines.add('');
    lines.add('Client notes: $clientNotes');
  }

  return lines.join('\n').trim();
}
