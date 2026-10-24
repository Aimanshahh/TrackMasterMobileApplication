class ShareLinkModel {
  final String? shareUrl;
  final String? expiresAt;
  final bool status;
  final String? message;

  const ShareLinkModel({
    this.shareUrl,
    this.expiresAt,
    required this.status,
    this.message,
  });

  factory ShareLinkModel.fromMap(Map<String, dynamic> map) {
    return ShareLinkModel(
      // API returns 'url' (not 'share_url') and 'expiration_date' (not 'expires_at')
      shareUrl: map['url']?.toString() ?? map['share_url']?.toString(),
      expiresAt:
          map['expiration_date']?.toString() ?? map['expires_at']?.toString(),
      status: map['status'] == true ||
          map['status'] == 1 ||
          map['status'] == 'success',
      message: map['message']?.toString() ?? map['error']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'share_url': shareUrl,
      'expires_at': expiresAt,
      'status': status,
      'message': message,
    };
  }
}
