import 'package:flutter_test/flutter_test.dart';
import 'package:smart_swatcher/models/formulation_draft.dart';
import 'package:smart_swatcher/models/formulation_model.dart';

void main() {
  group('FormulationDraftValidator', () {
    test('accepts a complete typed draft', () {
      final draft = FormulationDraft(
        folderId: 'folder-1',
        assetReference: 'asset-1',
        naturalBaseLevel: 4,
        greyPercentage: 30,
        desiredLevel: 7,
        desiredToneProfile: const FormulationToneProfile(
          family: 'warm',
          tones: ['copper'],
        ),
      );

      expect(FormulationDraftValidator.validate(draft), isEmpty);
    });

    test('reports missing and unsafe wizard fields', () {
      const draft = FormulationDraft(
        folderId: '',
        assetReference: '',
        naturalBaseLevel: 0,
        greyPercentage: 101,
        desiredLevel: 13,
      );

      expect(FormulationDraftValidator.validate(draft), hasLength(6));
    });

    test('removes tones that do not belong to the new level or family', () {
      final result = FormulationDraftValidator.reconcileToneIds(
        ['ash', 'copper', 'gold', 'pearl'],
        [
          {'id': 'copper'},
          {'id': 'gold'},
        ],
      );

      expect(result, ['copper', 'gold']);
    });
  });
}
