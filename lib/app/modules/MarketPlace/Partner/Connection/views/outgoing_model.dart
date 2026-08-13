import 'package:construction_technect/app/modules/MarketPlace/Partner/Connection/views/incoming_model.dart';

class OutgoingConnectionsResponse {
  final bool success;
  final List<OutgoingConnection> connections;

  OutgoingConnectionsResponse({
    required this.success,
    required this.connections,
  });

  factory OutgoingConnectionsResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    final List<dynamic>? directConnections =
        json['connections'] as List<dynamic>?;
    final List<dynamic>? nestedConnections =
        data?['outgoingConnections'] as List<dynamic>?;

    return OutgoingConnectionsResponse(
      success: json['success'] ?? false,
      connections: (directConnections ?? nestedConnections ?? [])
          .map((e) => OutgoingConnection.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OutgoingConnection {
  final String id;
  final String connectorProfileId;
  final ConnectorProfile? connectorProfile; // Mirroring JSON
  final MerchantProfile? merchantProfile;
  final String merchantProfileId;
  final String requestedByProfileType;
  final String requestedByProfileId;
  final String requestedByUserId;
  final String status;
  final DateTime? requestedAt;
  final DateTime? respondedAt;
  final String? respondedByUserId;
  final DateTime? updatedAt;

  OutgoingConnection({
    required this.id,
    required this.connectorProfileId,
    this.connectorProfile,
    this.merchantProfile,
    required this.merchantProfileId,
    required this.requestedByProfileType,
    required this.requestedByProfileId,
    required this.requestedByUserId,
    required this.status,
    this.requestedAt,
    this.respondedAt,
    this.respondedByUserId,
    this.updatedAt,
  });

  factory OutgoingConnection.fromJson(Map<String, dynamic> json) {
    return OutgoingConnection(
      id: json['id'] ?? '',
      connectorProfileId: json['connectorProfileId'] ?? '',
      connectorProfile: json['connectorProfile'] != null
          ? ConnectorProfile.fromJson(
              json['connectorProfile'] as Map<String, dynamic>,
            )
          : null,
      merchantProfile: json['merchantProfile'] != null
          ? MerchantProfile.fromJson(
              json['merchantProfile'] as Map<String, dynamic>,
            )
          : null,
      merchantProfileId: json['merchantProfileId'] ?? '',
      requestedByProfileType: json['requestedByProfileType'] ?? '',
      requestedByProfileId: json['requestedByProfileId'] ?? '',
      requestedByUserId: json['requestedByUserId'] ?? '',
      status: json['status'] ?? '',
      requestedAt: json['requestedAt'] != null
          ? DateTime.tryParse(json['requestedAt'])
          : null,
      respondedAt: json['respondedAt'] != null
          ? DateTime.tryParse(json['respondedAt'])
          : null,
      respondedByUserId: json['respondedByUserId'],
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }
}
