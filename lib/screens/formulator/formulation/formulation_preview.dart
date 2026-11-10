import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:smart_swatcher/controllers/auth_controller.dart';
import 'package:smart_swatcher/controllers/folder_controller.dart';
import 'package:smart_swatcher/helpers/formulation_summary.dart';
import 'package:smart_swatcher/models/formulation_model.dart';
import 'package:smart_swatcher/routes/routes.dart';
import 'package:smart_swatcher/utils/app_constants.dart';
import 'package:smart_swatcher/utils/colors.dart';
import 'package:smart_swatcher/utils/dimensions.dart';
import 'package:smart_swatcher/widgets/app_cached_network_image.dart';
import 'package:smart_swatcher/widgets/custom_appbar.dart';
import 'package:smart_swatcher/widgets/custom_button.dart';
import 'package:smart_swatcher/widgets/formulation_analysis_card.dart';

import '../../../widgets/snackbars.dart';

class FormulationPreview extends StatefulWidget {
  const FormulationPreview({super.key});

  @override
  State<FormulationPreview> createState() => _FormulationPreviewState();
}

class _FormulationPreviewState extends State<FormulationPreview>
    with WidgetsBindingObserver {
  final ClientFolderController controller = Get.find<ClientFolderController>();

  Map<String, dynamic> inputs = {};
  Map<String, dynamic> outputs = {};
  String description = '';
  String formulationType = 'color_formulation';
  String? formulationId;
  Timer? _predictionRefreshTimer;
  bool _predictionRefreshInFlight = false;
  bool _isRetryingPrediction = false;
  bool _isForeground = true;

  bool get isCorrection => formulationType == 'color_correction';
  bool get isSavedFormulation =>
      formulationId != null && formulationId!.trim().isNotEmpty;
  bool get isPredictionActive =>
      predictionStatus == 'queued' || predictionStatus == 'in_progress';
  bool get isPredictionDelayed =>
      predictionStatus == 'queued' &&
      (outputs['predictionRetryNextAt']?.toString().trim().isNotEmpty ?? false);
  bool get canRetryPrediction =>
      isSavedFormulation &&
      (predictionStatus == 'failed' || predictionStatus == 'not_requested') &&
      !_isRetryingPrediction;

  String get predictionStatus =>
      outputs['predictionImageStatus']?.toString() ?? 'not_requested';

  String? get predictionErrorCategory =>
      outputs['predictionErrorCategory']?.toString().trim();

  String? get predictionErrorCode =>
      outputs['predictionErrorCode']?.toString().trim();

  /// The engine marks plans it can't safely run in one sitting (e.g. lift
  /// beyond four levels) as `executable: false` and explains why in `gates`.
  /// Older saved records don't carry the flag, so missing means executable.
  bool get isExecutable => outputs['executable'] != false;

  List<String> get gateMessages {
    final gates = outputs['gates'];
    if (gates is! List) return const [];
    return gates
        .whereType<Map>()
        .map((gate) => gate['message']?.toString().trim() ?? '')
        .where((message) => message.isNotEmpty)
        .toSet()
        .toList();
  }

  FormulationAnalysisModel? get previewAnalysis =>
      FormulationAnalysisModel.fromJsonLike(outputs['analysis']);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hydrateFromArguments();
    if (isSavedFormulation && isPredictionActive) {
      _startPredictionRefresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _predictionRefreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (!_isForeground) {
      _predictionRefreshTimer?.cancel();
      _predictionRefreshTimer = null;
      return;
    }
    if (isSavedFormulation && isPredictionActive) {
      _startPredictionRefresh();
    }
  }

  void _hydrateFromArguments() {
    if (Get.arguments is! Map) {
      return;
    }

    final bundle = Map<String, dynamic>.from(Get.arguments as Map);
    inputs = Map<String, dynamic>.from((bundle['inputs'] as Map?) ?? {});
    outputs = Map<String, dynamic>.from((bundle['outputs'] as Map?) ?? {});
    description =
        inputs['longDescription']?.toString() ??
        bundle['longDescription']?.toString() ??
        '';
    formulationType =
        bundle['formulationType']?.toString() ??
        inputs['formulationType']?.toString() ??
        'color_formulation';
    formulationId =
        bundle['formulationId']?.toString() ??
        inputs['formulationId']?.toString();
  }

  Future<void> _refreshSavedFormulation({
    bool refreshPrediction = false,
  }) async {
    if (!isSavedFormulation) {
      return;
    }

    final formulation = await controller.fetchFormulationById(
      formulationId!,
      refreshPrediction: refreshPrediction,
    );

    if (formulation == null || !mounted) {
      if (!refreshPrediction) {
        _predictionRefreshTimer?.cancel();
      }
      return;
    }

    setState(() {
      _applyFormulation(formulation);
    });

    if (!formulation.isPredictionActive) {
      _predictionRefreshTimer?.cancel();
    }
  }

  void _applyFormulation(FormulationModel formulation) {
    final analysisMap = formulation.analysis?.toJson();

    formulationId = formulation.id;
    formulationType = formulation.formulationType;
    description = formulation.longDescription ?? description;
    inputs = {
      ...?formulation.inputData,
      'formulationId': formulation.id,
      'folderId': formulation.folderId,
      'formulationType': formulation.formulationType,
      'imageUrl': formulation.imageUrl ?? formulation.inputData?['imageUrl'],
      'naturalBaseLevel':
          formulation.inputData?['naturalBaseLevel'] ??
          formulation.naturalBaseLevel,
      'youthNaturalBaseLevel': formulation.inputData?['youthNaturalBaseLevel'],
      'greyPercentage':
          formulation.inputData?['greyPercentage'] ??
          formulation.greyPercentage,
      'shadeType': formulation.inputData?['shadeType'] ?? formulation.shadeType,
      'desiredLevel':
          formulation.inputData?['desiredLevel'] ?? formulation.desiredLevel,
      'desiredTone':
          formulation.inputData?['desiredTone'] ?? formulation.desiredTone,
      'toneProfile':
          formulation.inputData?['toneProfile'] ??
          formulation.toneProfile?.toJson(),
      'desiredToneProfile':
          formulation.inputData?['desiredToneProfile'] ??
          formulation.desiredToneProfile?.toJson(),
      'previousColorLevel':
          formulation.inputData?['previousColorLevel'] ??
          formulation.previousColorLevel,
      'previousColorTone':
          formulation.inputData?['previousColorTone'] ??
          formulation.previousColorTone,
      'previousToneProfile':
          formulation.inputData?['previousToneProfile'] ??
          formulation.previousToneProfile?.toJson(),
      'targetLevel':
          formulation.inputData?['targetLevel'] ?? formulation.targetLevel,
      'targetTone':
          formulation.inputData?['targetTone'] ?? formulation.targetTone,
      'targetToneProfile':
          formulation.inputData?['targetToneProfile'] ??
          formulation.targetToneProfile?.toJson(),
      'longDescription':
          formulation.longDescription ??
          formulation.inputData?['longDescription'],
    };

    outputs = {
      ...?formulation.resultData,
      'steps': formulation.resultData?['steps'] ?? formulation.steps,
      'media': formulation.resultData?['media'] ?? formulation.media,
      'analysis': formulation.resultData?['analysis'] ?? analysisMap,
      'predictionImageUrl':
          formulation.predictionImageUrl ??
          formulation.resultData?['predictionImageUrl'],
      'predictionImageStatus': formulation.predictionImageStatus,
      'predictionImageError': formulation.predictionImageError,
      'predictionErrorCategory': formulation.predictionErrorCategory,
      'predictionErrorCode': formulation.predictionErrorCode,
      'predictionRetryCount': formulation.predictionRetryCount,
      'predictionRetryNextAt': formulation.predictionRetryNextAt,
      'developerVolume':
          formulation.resultData?['developerVolume'] ??
          formulation.developerVolume,
      'shadeAlerts': formulation.shadeAlerts,
      'shadeSubstitutions': formulation.shadeSubstitutions,
      'mixingRatio':
          formulation.resultData?['mixingRatio'] ?? formulation.mixingRatio,
      'noteToStylist':
          formulation.resultData?['noteToStylist'] ?? formulation.noteToStylist,
      'toneProfile':
          formulation.resultData?['toneProfile'] ??
          formulation.toneProfile?.toJson(),
      'previousToneProfile':
          formulation.resultData?['previousToneProfile'] ??
          formulation.previousToneProfile?.toJson(),
      'targetToneProfile':
          formulation.resultData?['targetToneProfile'] ??
          formulation.targetToneProfile?.toJson(),
    };
  }

  Future<void> _recordStylistSubstitution(Map alert) async {
    final id = formulationId;
    if (id == null || id.isEmpty) return;
    final shadeName = alert['shadeName']?.toString() ?? 'Saved shade';
    final input = TextEditingController();
    final replacement = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Record your substitution'),
            content: TextField(
              controller: input,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Replacement shade',
                hintText: 'Enter the shade you selected',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed:
                    () => Navigator.of(dialogContext).pop(input.text.trim()),
                child: const Text('Save'),
              ),
            ],
          ),
    );
    input.dispose();
    if (replacement == null || replacement.trim().isEmpty) return;
    final response = await controller.repo.recordShadeSubstitution(id, {
      'stepOrder': alert['stepOrder'] ?? 1,
      'originalProductId': alert['productId'],
      'originalShadeText': shadeName,
      'replacementShadeText': replacement.trim(),
      'marketCode': alert['marketCode'] ?? 'GLOBAL',
    });
    if (response.statusCode == 200 || response.statusCode == 201) {
      await _refreshSavedFormulation();
      if (mounted) {
        CustomSnackBar.success(message: 'Your substitution was recorded');
      }
    } else if (mounted) {
      final message =
          response.body is Map
              ? response.body['message']?.toString()
              : response.statusText;
      CustomSnackBar.failure(
        message: message ?? 'Could not record substitution',
      );
    }
  }

  Future<void> _linkCatalogShadeToStep() async {
    final id = formulationId;
    if (id == null || id.isEmpty) return;
    try {
      final products = await controller.repo.getCatalogProducts();
      if (!mounted) return;
      if (products.isEmpty) {
        CustomSnackBar.failure(
          message: 'No manufacturer catalog products are available',
        );
        return;
      }
      final product = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        showDragHandle: true,
        builder:
            (sheetContext) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const ListTile(
                    title: Text('Link a catalog shade'),
                    subtitle: Text(
                      'This adds a product reference without changing the saved formula.',
                    ),
                  ),
                  ...products.map(
                    (item) => ListTile(
                      title: Text(
                        item['productName']?.toString() ?? 'Catalog product',
                      ),
                      subtitle: Text(
                        item['availabilityStatus']?.toString() ?? 'active',
                      ),
                      onTap: () => Navigator.of(sheetContext).pop(item),
                    ),
                  ),
                ],
              ),
            ),
      );
      if (product == null || !mounted) return;
      final rawSteps = outputs['steps'];
      final steps =
          rawSteps is List ? rawSteps.whereType<Map>().toList() : const <Map>[];
      if (steps.isEmpty) {
        CustomSnackBar.failure(message: 'This formula has no steps to link');
        return;
      }
      final stepOrder = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        builder:
            (sheetContext) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const ListTile(title: Text('Choose the formula step')),
                  ...steps.map((step) {
                    final order = int.tryParse(
                      (step['stepOrder'] ?? step['step_order'] ?? '')
                          .toString(),
                    );
                    return ListTile(
                      title: Text(step['title']?.toString() ?? 'Formula step'),
                      subtitle: Text(step['description']?.toString() ?? ''),
                      onTap:
                          order == null
                              ? null
                              : () => Navigator.of(sheetContext).pop(order),
                    );
                  }),
                ],
              ),
            ),
      );
      if (stepOrder == null || !mounted) return;
      final auth = Get.find<AuthController>();
      final marketCode =
          auth.stylistProfile.value?.country ??
          auth.companyProfile.value?.country ??
          'GLOBAL';
      final response = await controller.repo.linkCatalogProductToStep(id, {
        'stepOrder': stepOrder,
        'productId': product['id'],
        'marketCode': marketCode,
      });
      if (response.statusCode == 200) {
        await _refreshSavedFormulation();
        if (mounted) CustomSnackBar.success(message: 'Catalog shade linked');
      } else if (mounted) {
        final message =
            response.body is Map
                ? response.body['message']?.toString()
                : response.statusText;
        CustomSnackBar.failure(
          message: message ?? 'Could not link catalog shade',
        );
      }
    } catch (error) {
      if (mounted) {
        CustomSnackBar.failure(
          message: error.toString().replaceFirst('Exception: ', ''),
        );
      }
    }
  }

  void _startPredictionRefresh() {
    if (!_isForeground || !isSavedFormulation || !isPredictionActive) {
      return;
    }

    if (_predictionRefreshInFlight ||
        (_predictionRefreshTimer?.isActive ?? false)) {
      return;
    }

    _predictionRefreshTimer = Timer(const Duration(seconds: 4), () async {
      _predictionRefreshTimer = null;
      if (!mounted || _predictionRefreshInFlight) return;

      _predictionRefreshInFlight = true;
      try {
        await _refreshSavedFormulation(refreshPrediction: true);
      } finally {
        _predictionRefreshInFlight = false;
      }

      if (mounted && _isForeground && isPredictionActive) {
        _startPredictionRefresh();
      }
    });
  }

  Future<void> _retryPrediction() async {
    if (!canRetryPrediction) {
      return;
    }

    setState(() {
      _isRetryingPrediction = true;
    });

    final formulation = await controller.retryPredictionImage(
      formulationId!,
      notifyOnFailure: true,
    );

    if (mounted) {
      setState(() {
        _isRetryingPrediction = false;
        if (formulation != null) {
          _applyFormulation(formulation);
        }
      });
    }

    if (formulation?.isPredictionActive == true) {
      _startPredictionRefresh();
    }
  }

  Future<void> _onSave() async {
    if (isSavedFormulation) {
      return;
    }

    if (!isExecutable) {
      final proceed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Not a single-session formula'),
          content: Text(
            [
              ...gateMessages,
              'There is no developer, ratio or step list for this plan. '
                  'It will be saved as a draft for reassessment.',
            ].join('\n\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Save as draft'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    String? folderId = inputs['folderId']?.toString();

    if ((folderId == null || folderId.isEmpty) &&
        Get.isRegistered<ClientFolderController>()) {
      folderId = Get.find<ClientFolderController>().currentFolder.value?.id;
    }

    if (folderId == null || folderId.isEmpty) {
      CustomSnackBar.failure(message: 'Folder ID is missing. Cannot save.');
      return;
    }

    final savePayload = {
      'folderId': folderId,
      'status': 'draft',
      'generatePredictionImage': true,
      'imageUrl': inputs['imageUrl'] ?? '',
      'predictionImageUrl': null,
      'finalImageUrl': '',
      'naturalBaseLevel': inputs['naturalBaseLevel'],
      'youthNaturalBaseLevel': inputs['youthNaturalBaseLevel'],
      'greyPercentage': inputs['greyPercentage'],
      'shadeType': inputs['shadeType'],
      'desiredLevel': inputs['desiredLevel'],
      'desiredTone': inputs['desiredTone'],
      'toneProfile': inputs['toneProfile'] ?? inputs['desiredToneProfile'],
      'desiredToneProfile':
          inputs['desiredToneProfile'] ?? inputs['toneProfile'],
      'previousColorLevel': inputs['previousColorLevel'],
      'previousColorTone': inputs['previousColorTone'],
      'previousToneProfile': inputs['previousToneProfile'],
      'targetLevel': inputs['targetLevel'],
      'targetTone': inputs['targetTone'],
      'targetToneProfile': inputs['targetToneProfile'] ?? inputs['toneProfile'],
      // Both are nullable on the API. Never fill in defaults here: a 0 vol /
      // 1:1 placeholder reads like a real instruction to a stylist.
      'developerVolume': outputs['developerVolume'],
      'mixingRatio': outputs['mixingRatio'],
      'noteToStylist': outputs['noteToStylist'] ?? '',
      'longDescription': description,
      'steps': outputs['steps'] ?? [],
      'media': outputs['media'] ?? [],
      'inputData': {
        ...inputs,
        'folderId': folderId,
        'formulationType': formulationType,
        'longDescription': description,
      },
      'resultData': outputs,
      'logicVersion': 'formulation-engine-v4-safety',
    };

    if (isCorrection) {
      controller.saveCorrection(savePayload);
    } else {
      controller.saveFormulation(savePayload);
    }
  }

  String _fullUrl(String? path) => MediaUrlHelper.resolve(path) ?? '';

  String _neutralStatusCopy() {
    if (!isSavedFormulation) {
      return 'This preview shows the recommended plan. Preview image generation starts after you tap Save & Generate.';
    }
    if (isPredictionDelayed) {
      return 'Preview image generation is delayed for this saved formulation. The app will retry automatically, and you can leave this screen while it continues in the background.';
    }
    if (isPredictionActive) {
      return 'Preview image generation is in progress. This screen refreshes automatically while the image is being prepared.';
    }
    if (predictionStatus == 'failed') {
      return 'Preview image generation did not complete. You can retry the preview image from this screen.';
    }
    if (predictionStatus == 'completed') {
      return 'Preview image generation completed successfully.';
    }
    return 'Preview image generation has not started for this saved item yet.';
  }

  String? _friendlyPredictionError(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final category = predictionErrorCategory?.toLowerCase();
    final code = predictionErrorCode?.toUpperCase();

    if (category == 'transient_provider' ||
        code == 'RESOURCE_EXHAUSTED' ||
        _rawErrorLooksLikeQuotaPayload(raw)) {
      return 'Preview image generation is delayed because the image service is temporarily busy. Your formulation is saved and you can retry later.';
    }

    if (category == 'server_configuration' || code == 'CONFIG_MISSING') {
      return 'Preview generation is currently unavailable on the server.';
    }

    if (category == 'input_validation' || code == 'INVALID_IMAGE') {
      return 'The source image could not be used for preview generation. Please upload a clear JPEG or PNG and try again.';
    }

    if (category == 'provider_validation' || code == 'VALIDATION_MISMATCH') {
      return 'The preview image did not match the requested level or tone closely enough after two attempts. Adjust the target or retry again.';
    }

    if (raw.contains('will retry automatically')) {
      return raw;
    }
    if (raw.startsWith('Prediction validation failed after retry:')) {
      return 'The preview image did not match the requested level or tone closely enough after two attempts. Adjust the target or retry again.';
    }
    if (raw.contains('did not return an image payload')) {
      return 'The preview service responded without a usable preview image. Please retry.';
    }
    if (raw.contains('not configured on the server')) {
      return 'Preview generation is currently unavailable on the server.';
    }

    return raw;
  }

  bool _rawErrorLooksLikeQuotaPayload(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('resource_exhausted') ||
        lower.contains('quota') ||
        lower.contains('rate limit') ||
        lower.contains('"code":429')) {
      return true;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final error = decoded['error'];
        final payload = error is Map ? error : decoded;
        final status = payload['status']?.toString().toUpperCase();
        final code = payload['code']?.toString();
        final message = payload['message']?.toString().toLowerCase() ?? '';
        return status == 'RESOURCE_EXHAUSTED' ||
            code == '429' ||
            message.contains('quota') ||
            message.contains('resource has been exhausted');
      }
    } catch (_) {
      return false;
    }

    return false;
  }

  String? _technicalPredictionError(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    if (raw.startsWith('Prediction validation failed after retry:')) {
      return raw
          .replaceFirst('Prediction validation failed after retry:', '')
          .trim();
    }
    return null;
  }

  String _summaryText() {
    if (isCorrection) {
      final previousLevel = inputs['previousColorLevel'] ?? '?';
      final previousToneProfile = FormulationToneProfile.fromJsonLike(
        inputs['previousToneProfile'],
      );
      final targetToneProfile = FormulationToneProfile.fromJsonLike(
        inputs['targetToneProfile'],
      );
      final previousTone =
          previousToneProfile?.effectiveDisplay ??
          inputs['previousColorTone'] ??
          'Current tone';
      final targetLevel = inputs['targetLevel'] ?? '?';
      final targetTone =
          targetToneProfile?.effectiveDisplay ??
          inputs['targetTone'] ??
          'Target tone';
      final baseLevel = inputs['naturalBaseLevel'] ?? '?';
      return 'Base $baseLevel • Current Lvl $previousLevel $previousTone → Target Lvl $targetLevel $targetTone';
    }

    final nbl = inputs['naturalBaseLevel'];
    final dl = inputs['desiredLevel'];
    final grey = inputs['greyPercentage'];
    final greyValue = int.tryParse(grey?.toString() ?? '');
    final toneProfile = FormulationToneProfile.fromJsonLike(
      inputs['desiredToneProfile'] ?? inputs['toneProfile'],
    );
    final desiredTone =
        toneProfile?.effectiveDisplay ??
        inputs['desiredTone']?.toString().trim();
    final lift =
        (dl is num && nbl is num && dl > nbl) ? (dl - nbl).toString() : '0';
    final youthBase = inputs['youthNaturalBaseLevel'];

    final parts = <String>[
      if (nbl != null) 'NBL $nbl',
      if (grey != null) 'Grey $grey%',
      if (greyValue == 100 && youthBase != null) 'Youth NBL $youthBase',
      if (dl != null) 'DL $dl',
      'Lift $lift',
      if (desiredTone?.isNotEmpty == true) desiredTone!,
    ];

    return parts.join(' • ');
  }

  List<dynamic> _steps() {
    final steps = outputs['steps'];
    return steps is List ? steps : const [];
  }

  @override
  Widget build(BuildContext context) {
    final originalImg = _fullUrl(inputs['imageUrl']?.toString());
    final predictionImg = _fullUrl(outputs['predictionImageUrl']?.toString());
    final predictionError = outputs['predictionImageError']?.toString();
    final friendlyPredictionError = _friendlyPredictionError(predictionError);
    final technicalPredictionError = _technicalPredictionError(predictionError);
    final showPredictionErrorBox =
        predictionStatus == 'failed' && friendlyPredictionError != null;
    final steps = _steps();
    final shadeAlerts =
        outputs['shadeAlerts'] is List
            ? (outputs['shadeAlerts'] as List).whereType<Map>().toList()
            : const <Map>[];
    final shadeSubstitutions =
        outputs['shadeSubstitutions'] is List
            ? (outputs['shadeSubstitutions'] as List).whereType<Map>().toList()
            : const <Map>[];

    return Scaffold(
      appBar: CustomAppbar(
        leadingIcon: const BackButton(),
        actionIcon: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: _copyFormula,
              child: const Icon(CupertinoIcons.doc_on_doc),
            ),
            if (!isSavedFormulation) ...[
              SizedBox(width: Dimensions.width15),
              InkWell(
                onTap: _onSave,
                child: Text(
                  'Save & Generate',
                  style: TextStyle(
                    fontSize: Dimensions.font16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary5,
                  ),
                ),
              ),
            ] else if (canRetryPrediction) ...[
              SizedBox(width: Dimensions.width15),
              InkWell(
                onTap: _retryPrediction,
                child: Text(
                  _isRetryingPrediction ? 'Retrying...' : 'Retry Preview',
                  style: TextStyle(
                    fontSize: Dimensions.font15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary5,
                  ),
                ),
              ),
            ] else if (isPredictionActive) ...[
              SizedBox(width: Dimensions.width15),
              Text(
                'Refreshing...',
                style: TextStyle(
                  fontSize: Dimensions.font14,
                  color: AppColors.grey4,
                ),
              ),
            ],
            SizedBox(width: Dimensions.width10),
          ],
        ),
      ),
      body: SizedBox(
        height: Dimensions.screenHeight,
        width: Dimensions.screenWidth,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (originalImg.isNotEmpty || predictionImg.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: Dimensions.width20),
                  child: Row(
                    children: [
                      Expanded(
                        child: _PreviewImagePanel(
                          label:
                              isCorrection ? 'Current Hair' : 'Natural Level',
                          imageUrl: originalImg,
                          heroTag:
                              'formulation_original_${formulationId ?? originalImg}',
                        ),
                      ),
                      SizedBox(width: Dimensions.width13),
                      Expanded(
                        child: _PreviewImagePanel(
                          label:
                              isCorrection
                                  ? 'Corrected Result'
                                  : 'Desired Level',
                          imageUrl: predictionImg,
                          heroTag:
                              'formulation_prediction_${formulationId ?? predictionImg}',
                          emptyMessage:
                              predictionStatus == 'failed'
                                  ? 'Preview failed'
                                  : isPredictionDelayed
                                  ? 'Retry scheduled'
                                  : isPredictionActive
                                  ? 'Generating preview'
                                  : 'Preview not ready',
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: Dimensions.height20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: Dimensions.width20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isCorrection
                              ? CupertinoIcons.wand_stars
                              : CupertinoIcons.drop,
                          color: AppColors.accent1,
                        ),
                        SizedBox(width: Dimensions.width10),
                        Expanded(
                          child: Text(
                            _summaryText(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: Dimensions.font16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimensions.height10),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(Dimensions.width15),
                      decoration: BoxDecoration(
                        color: AppColors.primary1,
                        borderRadius: BorderRadius.circular(
                          Dimensions.radius15,
                        ),
                      ),
                      child: Text(
                        _neutralStatusCopy(),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: Dimensions.font13,
                          color: AppColors.grey4,
                          height: 1.5,
                        ),
                      ),
                    ),
                    if (isSavedFormulation)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _linkCatalogShadeToStep,
                          icon: const Icon(Icons.link),
                          label: const Text('Link catalog shade'),
                        ),
                      ),
                    for (final alert in shadeAlerts) ...[
                      SizedBox(height: Dimensions.height10),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Dimensions.width15),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(
                            Dimensions.radius12,
                          ),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${alert['shadeName'] ?? 'Saved shade'} — ${alert['availabilityStatus'] ?? 'unavailable'} in ${alert['marketCode'] ?? 'this market'}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: Dimensions.font13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text('Your saved formula is unchanged.'),
                            if (alert['manufacturerRecommendation'] is Map) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Manufacturer-approved replacement: ${(alert['manufacturerRecommendation'] as Map)['productName'] ?? 'See product catalog'}',
                              ),
                            ],
                            TextButton(
                              onPressed:
                                  () => _recordStylistSubstitution(alert),
                              child: const Text('Record my substitution'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    for (final substitution in shadeSubstitutions) ...[
                      SizedBox(height: Dimensions.height8),
                      Text(
                        'Stylist substitution: ${substitution['originalShadeText'] ?? 'shade'} → ${substitution['replacementShadeText'] ?? ''}',
                        style: TextStyle(
                          fontSize: Dimensions.font12,
                          color: AppColors.grey4,
                        ),
                      ),
                    ],
                    if (showPredictionErrorBox) ...[
                      SizedBox(height: Dimensions.height10),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Dimensions.width10),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(
                            Dimensions.radius12,
                          ),
                          border: Border.all(
                            color: Colors.red.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              friendlyPredictionError,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: Dimensions.font12,
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.w500,
                                height: 1.45,
                              ),
                            ),
                            if (technicalPredictionError != null) ...[
                              SizedBox(height: Dimensions.height8),
                              Text(
                                technicalPredictionError,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: Dimensions.font12,
                                  color: AppColors.grey5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (!isExecutable) ...[
                      SizedBox(height: Dimensions.height15),
                      _GateWarning(messages: gateMessages),
                    ],
                    SizedBox(height: Dimensions.height15),
                    FormulationAnalysisCard(
                      analysis: previewAnalysis,
                      title: 'Recommendations',
                    ),
                    if (previewAnalysis != null)
                      SizedBox(height: Dimensions.height15),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          CupertinoIcons.lightbulb,
                          color: AppColors.accent1,
                          size: Dimensions.iconSize20,
                        ),
                        SizedBox(width: Dimensions.width10),
                        Expanded(
                          child: Text(
                            outputs['noteToStylist']
                                        ?.toString()
                                        .trim()
                                        .isNotEmpty ==
                                    true
                                ? outputs['noteToStylist'].toString()
                                : 'Follow the recommended steps carefully and adjust timing based on the client’s porosity and hair history.',
                            style: TextStyle(
                              height: 1.5,
                              fontSize: Dimensions.font14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!isSavedFormulation) ...[
                      IntrinsicWidth(
                        child: CustomButton(
                          text:
                              description.isEmpty
                                  ? 'Add client notes'
                                  : 'Edit client notes',
                          onPressed: () async {
                            final result = await Get.toNamed(
                              AppRoutes.addDescription,
                              arguments:
                                  description.isEmpty ? null : description,
                            );
                            if (result != null && result is String) {
                              setState(() {
                                description = result;
                              });
                            }
                          },
                          icon: Icon(
                            CupertinoIcons.pencil,
                            color: AppColors.primary5,
                            size: 16,
                          ),
                          backgroundColor: AppColors.bgColor,
                          borderColor: AppColors.primary5,
                          padding: EdgeInsets.symmetric(
                            horizontal: Dimensions.width10,
                            vertical: Dimensions.height10,
                          ),
                        ),
                      ),
                      SizedBox(height: Dimensions.height15),
                    ],
                    if (description.isNotEmpty) ...[
                      Text(
                        'Client Notes',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: Dimensions.font14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: Dimensions.height10),
                      Text(
                        description,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: Dimensions.font13,
                          color: AppColors.grey5,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: Dimensions.height20),
                    ],
                    if (steps.isNotEmpty) ...[
                      SizedBox(height: Dimensions.height20),
                      Text(
                        'Recommended Steps',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: Dimensions.font16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: Dimensions.height10),
                      ...steps.map((step) => _PreviewStepCard(step: step)),
                    ],
                    SizedBox(height: Dimensions.height40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Figma's sheet has Post, Share and Copy link, but there's no formula-post
  // flow, share sheet plugin or public formulation link yet, and all three
  // used to just close the sheet. Copying the formula as text is the part
  // that works today.
  Future<void> _copyFormula() async {
    final summary = formulationSummary(
      inputs: {...inputs, 'longDescription': description},
      outputs: outputs,
      isCorrection: isCorrection,
      clientName: controller.currentFolder.value?.clientName,
    );
    await Clipboard.setData(ClipboardData(text: summary));
    CustomSnackBar.success(message: 'Formula copied');
  }
}

class _PreviewImagePanel extends StatelessWidget {
  const _PreviewImagePanel({
    required this.label,
    required this.imageUrl,
    required this.heroTag,
    this.emptyMessage,
  });

  final String label;
  final String imageUrl;
  final String heroTag;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.trim().isNotEmpty;

    return Container(
      height: Dimensions.height100 * 2.35,
      decoration: BoxDecoration(
        color: hasImage ? AppColors.grey2 : AppColors.bgColor,
        borderRadius: BorderRadius.circular(Dimensions.radius20),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child:
                hasImage
                    ? AppCachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(Dimensions.radius20),
                      enableFullscreen: true,
                      heroTag: heroTag,
                    )
                    : Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.width15,
                      ),
                      child: Text(
                        emptyMessage ?? 'No image available',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: Dimensions.font12,
                          color: AppColors.grey4,
                        ),
                      ),
                    ),
          ),
          Positioned(
            top: Dimensions.height10,
            left: Dimensions.width10,
            child: Chip(label: Text(label)),
          ),
        ],
      ),
    );
  }
}

class _PreviewStepCard extends StatelessWidget {
  const _PreviewStepCard({required this.step});

  final dynamic step;

  @override
  Widget build(BuildContext context) {
    final stepMap =
        step is Map<String, dynamic>
            ? step
            : step is Map
            ? step.map((key, value) => MapEntry(key.toString(), value))
            : <String, dynamic>{};

    final order = stepMap['stepOrder'] ?? stepMap['step_order'] ?? 1;
    final title = stepMap['title']?.toString() ?? 'Step';
    final description = stepMap['description']?.toString() ?? '';
    final stepType =
        stepMap['stepType']?.toString() ??
        stepMap['step_type']?.toString() ??
        '';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: Dimensions.height12),
      padding: EdgeInsets.all(Dimensions.width15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radius15),
        border: Border.all(color: AppColors.grey2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: Dimensions.width24,
            height: Dimensions.width24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary5,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$order',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: Dimensions.font12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: Dimensions.width13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: Dimensions.font14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (stepType.trim().isNotEmpty) ...[
                  SizedBox(height: Dimensions.height5),
                  Text(
                    stepType.replaceAll('_', ' ').capitalizeFirst ?? stepType,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: Dimensions.font12,
                      color: AppColors.primary5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (description.trim().isNotEmpty) ...[
                  SizedBox(height: Dimensions.height8),
                  Text(
                    description,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: Dimensions.font12,
                      color: AppColors.grey5,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GateWarning extends StatelessWidget {
  const _GateWarning({required this.messages});

  final List<String> messages;

  @override
  Widget build(BuildContext context) {
    final lines =
        messages.isEmpty
            ? const [
              'This plan needs reassessment before it can be mixed. '
                  'No developer or step list was generated.',
            ]
            : messages;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimensions.width15),
      decoration: BoxDecoration(
        color: AppColors.accent1.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radius12),
        border: Border.all(color: AppColors.accent1.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_triangle,
            color: AppColors.accent1,
            size: Dimensions.iconSize20,
          ),
          SizedBox(width: Dimensions.width10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Staged service required',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: Dimensions.font14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent1,
                  ),
                ),
                SizedBox(height: Dimensions.height5),
                ...lines.map(
                  (line) => Text(
                    line,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: Dimensions.font13,
                      color: AppColors.grey5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
