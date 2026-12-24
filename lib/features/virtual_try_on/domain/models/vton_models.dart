int _vtonInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? fallback;
}

class VtonQuotaModel {
  final bool allowed;
  final int used;
  final int limit;
  final int remaining;
  final String? message;

  const VtonQuotaModel({
    this.allowed = true,
    this.used = 0,
    this.limit = 5,
    this.remaining = 5,
    this.message,
  });

  factory VtonQuotaModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const VtonQuotaModel();
    return VtonQuotaModel(
      allowed: json['allowed'] != false,
      used: _vtonInt(json['used']),
      limit: _vtonInt(json['limit'], 5),
      remaining: _vtonInt(json['remaining'], 5),
      message: json['message']?.toString(),
    );
  }
}

class VtonSavedPhotoModel {
  final int id;
  final String label;
  final String? expiresAt;

  const VtonSavedPhotoModel({
    required this.id,
    this.label = 'صورتي',
    this.expiresAt,
  });

  factory VtonSavedPhotoModel.fromJson(Map<String, dynamic> json) {
    return VtonSavedPhotoModel(
      id: _vtonInt(json['id']),
      label: (json['label'] ?? 'صورتي').toString(),
      expiresAt: json['expires_at']?.toString(),
    );
  }
}

class VtonStatusModel {
  final bool enabled;
  final bool allowGuests;
  final int retentionHours;
  final VtonQuotaModel quota;
  final VtonSavedPhotoModel? savedPhoto;

  const VtonStatusModel({
    this.enabled = false,
    this.allowGuests = true,
    this.retentionHours = 24,
    this.quota = const VtonQuotaModel(),
    this.savedPhoto,
  });

  factory VtonStatusModel.fromJson(Map<String, dynamic> json) {
    return VtonStatusModel(
      enabled: json['enabled'] == true || json['enabled'] == 1,
      allowGuests: json['allow_guests'] != false,
      retentionHours: _vtonInt(json['retention_hours'], 24),
      quota: VtonQuotaModel.fromJson(
        json['quota'] is Map<String, dynamic> ? json['quota'] as Map<String, dynamic> : null,
      ),
      savedPhoto: json['saved_photo'] is Map<String, dynamic>
          ? VtonSavedPhotoModel.fromJson(json['saved_photo'] as Map<String, dynamic>)
          : null,
    );
  }
}

class VtonSessionModel {
  final String uuid;
  final int productId;
  final String status; // queued|processing|completed|failed
  final String? colorHex;
  final String? sizeLabel;
  final String? fitHint;
  final String? garmentCategory;
  final String? provider;
  final String? inputImageUrl;
  final String? resultImageUrl;
  final int? durationMs;
  final String? errorMessage;
  final String? expiresAt;

  const VtonSessionModel({
    required this.uuid,
    required this.productId,
    required this.status,
    this.colorHex,
    this.sizeLabel,
    this.fitHint,
    this.garmentCategory,
    this.provider,
    this.inputImageUrl,
    this.resultImageUrl,
    this.durationMs,
    this.errorMessage,
    this.expiresAt,
  });

  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isPending => status == 'queued' || status == 'processing';

  factory VtonSessionModel.fromJson(Map<String, dynamic> json) {
    return VtonSessionModel(
      uuid: (json['uuid'] ?? '').toString(),
      productId: _vtonInt(json['product_id']),
      status: (json['status'] ?? 'queued').toString(),
      colorHex: json['color_hex']?.toString(),
      sizeLabel: json['size_label']?.toString(),
      fitHint: json['fit_hint']?.toString(),
      garmentCategory: json['garment_category']?.toString(),
      provider: json['provider']?.toString(),
      inputImageUrl: json['input_image_url']?.toString(),
      resultImageUrl: json['result_image_url']?.toString(),
      durationMs: json['duration_ms'] != null ? _vtonInt(json['duration_ms']) : null,
      errorMessage: json['error_message']?.toString(),
      expiresAt: json['expires_at']?.toString(),
    );
  }
}
