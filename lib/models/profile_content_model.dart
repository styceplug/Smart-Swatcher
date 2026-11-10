import 'event_model.dart';

class DisplayMediaModel {
  final String id;
  final String ownerId;
  final String ownerType;
  final String url;
  final String? title;
  final String visibility;
  final DateTime? createdAt;

  const DisplayMediaModel({
    required this.id,
    required this.ownerId,
    required this.ownerType,
    required this.url,
    this.title,
    this.visibility = 'General',
    this.createdAt,
  });

  factory DisplayMediaModel.fromJson(Map<String, dynamic> json) {
    return DisplayMediaModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? '',
      ownerType: json['ownerType']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      title: json['title']?.toString(),
      visibility: json['visibility']?.toString() ?? 'General',
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString())
              : null,
    );
  }
}

class TipModel {
  final String id;
  final String ownerId;
  final String ownerType;
  final String title;
  final String description;
  final String visibility;
  final int saves;
  final bool isSaved;
  final DateTime? createdAt;

  const TipModel({
    required this.id,
    required this.ownerId,
    required this.ownerType,
    required this.title,
    required this.description,
    this.visibility = 'General',
    this.saves = 0,
    this.isSaved = false,
    this.createdAt,
  });

  factory TipModel.fromJson(Map<String, dynamic> json) {
    final viewer = json['viewer'];
    return TipModel(
      id: json['id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? '',
      ownerType: json['ownerType']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      visibility: json['visibility']?.toString() ?? 'General',
      saves: int.tryParse(json['saves']?.toString() ?? '0') ?? 0,
      isSaved: viewer is Map ? viewer['saved'] == true : false,
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString())
              : null,
    );
  }

  TipModel copyWith({int? saves, bool? isSaved}) {
    return TipModel(
      id: id,
      ownerId: ownerId,
      ownerType: ownerType,
      title: title,
      description: description,
      visibility: visibility,
      saves: saves ?? this.saves,
      isSaved: isSaved ?? this.isSaved,
      createdAt: createdAt,
    );
  }
}

class ProductModel {
  final String id;
  final String companyId;
  final String productName;
  final String? productImageUrl;
  final String? description;
  final String visibility;
  final List<String> otherImages;
  final double? price;
  final double? oldPrice;
  final int sortOrder;
  final DateTime? createdAt;
  final String availabilityStatus;
  final String marketCode;
  final String? approvedReplacementProductId;
  final String? approvedReplacementProductName;
  final List<Map<String, dynamic>> marketProfiles;
  final Map<String, dynamic> marketInfo;

  const ProductModel({
    required this.id,
    required this.companyId,
    required this.productName,
    this.productImageUrl,
    this.description,
    this.visibility = 'General',
    this.otherImages = const [],
    this.price,
    this.oldPrice,
    this.sortOrder = 0,
    this.createdAt,
    this.availabilityStatus = 'active',
    this.marketCode = 'GLOBAL',
    this.approvedReplacementProductId,
    this.approvedReplacementProductName,
    this.marketProfiles = const [],
    this.marketInfo = const {},
  });

  String availabilityStatusFor(String? country) {
    final key = (country ?? '').trim().toUpperCase();
    const countryCodes = {
      'NIGERIA': 'NG',
      'GHANA': 'GH',
      'KENYA': 'KE',
      'UNITED STATES': 'US',
      'USA': 'US',
      'UNITED KINGDOM': 'GB',
      'UK': 'GB',
      'CANADA': 'CA',
      'AUSTRALIA': 'AU',
      'SOUTH AFRICA': 'ZA',
      'INDIA': 'IN',
    };
    final code = countryCodes[key] ?? key;
    for (final profile in marketProfiles) {
      if (profile['marketCode']?.toString().toUpperCase() == code) {
        return profile['availabilityStatus']?.toString() ?? 'active';
      }
    }
    for (final profile in marketProfiles) {
      if (profile['marketCode']?.toString().toUpperCase() == 'GLOBAL') {
        return profile['availabilityStatus']?.toString() ?? 'active';
      }
    }
    return availabilityStatus;
  }

  String? approvedReplacementNameFor(String? country) {
    final key = (country ?? '').trim().toUpperCase();
    const countryCodes = {
      'NIGERIA': 'NG',
      'GHANA': 'GH',
      'KENYA': 'KE',
      'UNITED STATES': 'US',
      'USA': 'US',
      'UNITED KINGDOM': 'GB',
      'UK': 'GB',
      'CANADA': 'CA',
      'AUSTRALIA': 'AU',
      'SOUTH AFRICA': 'ZA',
      'INDIA': 'IN',
    };
    final code = countryCodes[key] ?? key;
    for (final profile in marketProfiles) {
      if (profile['marketCode']?.toString().toUpperCase() == code) {
        final replacement = profile['approvedReplacement'];
        return replacement is Map
            ? replacement['productName']?.toString()
            : null;
      }
    }
    for (final profile in marketProfiles) {
      if (profile['marketCode']?.toString().toUpperCase() == 'GLOBAL') {
        final replacement = profile['approvedReplacement'];
        return replacement is Map
            ? replacement['productName']?.toString()
            : null;
      }
    }
    return approvedReplacementProductName;
  }

  Map<String, dynamic> marketInfoFor(String? country) {
    final key = (country ?? '').trim().toUpperCase();
    const countryCodes = {
      'NIGERIA': 'NG',
      'GHANA': 'GH',
      'KENYA': 'KE',
      'UNITED STATES': 'US',
      'USA': 'US',
      'UNITED KINGDOM': 'GB',
      'UK': 'GB',
      'CANADA': 'CA',
      'AUSTRALIA': 'AU',
      'SOUTH AFRICA': 'ZA',
      'INDIA': 'IN',
    };
    final code = countryCodes[key] ?? key;
    for (final profile in marketProfiles) {
      if (profile['marketCode']?.toString().toUpperCase() == code &&
          profile['marketInfo'] is Map) {
        return Map<String, dynamic>.from(profile['marketInfo'] as Map);
      }
    }
    for (final profile in marketProfiles) {
      if (profile['marketCode']?.toString().toUpperCase() == 'GLOBAL' &&
          profile['marketInfo'] is Map) {
        return Map<String, dynamic>.from(profile['marketInfo'] as Map);
      }
    }
    return marketInfo;
  }

  String displayNameFor(String? country) =>
      marketInfoFor(country)['productName']?.toString() ?? productName;

  String? descriptionFor(String? country) =>
      marketInfoFor(country)['description']?.toString() ?? description;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      companyId: json['companyId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      productImageUrl: json['productImageUrl']?.toString(),
      description: json['description']?.toString(),
      visibility: json['visibility']?.toString() ?? 'General',
      otherImages:
          json['otherImages'] is List
              ? List<String>.from(json['otherImages'])
              : const [],
      price: double.tryParse(json['price']?.toString() ?? ''),
      oldPrice: double.tryParse(json['oldPrice']?.toString() ?? ''),
      sortOrder: int.tryParse(json['sortOrder']?.toString() ?? '0') ?? 0,
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'].toString())
              : null,
      availabilityStatus: json['availabilityStatus']?.toString() ?? 'active',
      marketCode: json['marketCode']?.toString() ?? 'GLOBAL',
      approvedReplacementProductId:
          json['approvedReplacementProductId']?.toString(),
      approvedReplacementProductName:
          json['approvedReplacement'] is Map
              ? json['approvedReplacement']['productName']?.toString()
              : null,
      marketProfiles:
          json['marketProfiles'] is List
              ? (json['marketProfiles'] as List)
                  .whereType<Map>()
                  .map((item) => Map<String, dynamic>.from(item))
                  .toList()
              : const [],
      marketInfo:
          json['marketInfo'] is Map
              ? Map<String, dynamic>.from(json['marketInfo'] as Map)
              : const {},
    );
  }
}

class ProfileContentBundle {
  final List<DisplayMediaModel> media;
  final List<TipModel> tips;
  final List<ProductModel> products;
  final List<EventModel> events;

  const ProfileContentBundle({
    this.media = const [],
    this.tips = const [],
    this.products = const [],
    this.events = const [],
  });
}
