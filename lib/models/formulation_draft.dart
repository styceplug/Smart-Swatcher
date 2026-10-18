import 'formulation_model.dart';

/// Immutable client-side representation of the formulation wizard contract.
class FormulationDraft {
  const FormulationDraft({
    required this.folderId,
    required this.assetReference,
    required this.naturalBaseLevel,
    required this.greyPercentage,
    this.desiredLevel,
    this.desiredToneProfile,
    this.formulationType = 'color_formulation',
  });

  final String folderId;
  final String assetReference;
  final int naturalBaseLevel;
  final int greyPercentage;
  final int? desiredLevel;
  final FormulationToneProfile? desiredToneProfile;
  final String formulationType;

  FormulationDraft copyWith({
    int? desiredLevel,
    FormulationToneProfile? desiredToneProfile,
    bool clearDesiredTone = false,
  }) {
    return FormulationDraft(
      folderId: folderId,
      assetReference: assetReference,
      naturalBaseLevel: naturalBaseLevel,
      greyPercentage: greyPercentage,
      desiredLevel: desiredLevel ?? this.desiredLevel,
      desiredToneProfile:
          clearDesiredTone
              ? null
              : desiredToneProfile ?? this.desiredToneProfile,
      formulationType: formulationType,
    );
  }

  Map<String, dynamic> toJson() => {
    'folderId': folderId,
    'assetReference': assetReference,
    'naturalBaseLevel': naturalBaseLevel,
    'greyPercentage': greyPercentage,
    if (desiredLevel != null) 'desiredLevel': desiredLevel,
    if (desiredToneProfile != null)
      'desiredToneProfile': desiredToneProfile!.toJson(),
    'formulationType': formulationType,
  };
}

class FormulationDraftValidator {
  const FormulationDraftValidator._();

  static List<String> validate(FormulationDraft draft) {
    final errors = <String>[];
    if (draft.folderId.trim().isEmpty) {
      errors.add('A client folder is required.');
    }
    if (draft.assetReference.trim().isEmpty) {
      errors.add('A client image is required.');
    }
    if (draft.naturalBaseLevel < 1 || draft.naturalBaseLevel > 12) {
      errors.add('Natural base level must be between 1 and 12.');
    }
    if (draft.greyPercentage < 0 || draft.greyPercentage > 100) {
      errors.add('Grey percentage must be between 0 and 100.');
    }
    if (draft.desiredLevel != null &&
        (draft.desiredLevel! < 1 || draft.desiredLevel! > 12)) {
      errors.add('Desired level must be between 1 and 12.');
    }
    if (draft.desiredLevel != null && draft.desiredToneProfile == null) {
      errors.add('Choose a valid tone for the desired level.');
    }
    return errors;
  }

  static List<String> reconcileToneIds(
    List<String> selectedIds,
    Iterable<Map<String, dynamic>> availableTones,
  ) {
    final allowed =
        availableTones.map((tone) => tone['id']?.toString()).toSet();
    return selectedIds.where(allowed.contains).take(3).toList();
  }
}
