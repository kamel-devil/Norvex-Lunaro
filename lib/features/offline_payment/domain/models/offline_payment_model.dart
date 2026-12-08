class OfflinePaymentModel {
  List<OfflineMethods>? offlineMethods;

  OfflinePaymentModel({this.offlineMethods});

  OfflinePaymentModel.fromJson(Map<String, dynamic> json) {
    if (json['offline_methods'] != null) {
      offlineMethods = <OfflineMethods>[];
      json['offline_methods'].forEach((v) {
        offlineMethods!.add(OfflineMethods.fromJson(v));
      });
    }
  }
}

class OfflineMethods {
  int? id;
  String? methodName;
  List<MethodFields>? methodFields;
  List<MethodInformations>? methodInformations;
  int? status;
  String? createdAt;
  String? updatedAt;

  OfflineMethods(
      {this.id,
      this.methodName,
      this.methodFields,
      this.methodInformations,
      this.status,
      this.createdAt,
      this.updatedAt});

  OfflineMethods.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    methodName = json['method_name'];
    if (json['method_fields'] != null) {
      methodFields = <MethodFields>[];
      json['method_fields'].forEach((v) {
        methodFields!.add(MethodFields.fromJson(v));
      });
    }
    if (json['method_informations'] != null) {
      methodInformations = <MethodInformations>[];
      json['method_informations'].forEach((v) {
        methodInformations!.add(MethodInformations.fromJson(v));
      });
    }
    status = int.parse(json['status'].toString());
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}

class MethodFields {
  String? inputName;
  String? inputData;

  MethodFields({this.inputName, this.inputData});

  MethodFields.fromJson(Map<String, dynamic> json) {
    inputName = json['input_name'];
    inputData = json['input_data'];
  }
}

class MethodInformations {
  String? customerInput;
  String? customerPlaceholder;
  int? isRequired;
  int? isImage;
  /// Set by the admin: information shown to the customer, not a field to fill.
  int? isDisplay;

  bool get isDisplayOnly => isDisplay == 1;

  MethodInformations(
      {this.customerInput,
      this.customerPlaceholder,
      this.isRequired,
      this.isImage,
      this.isDisplay});

  MethodInformations.fromJson(Map<String, dynamic> json) {
    customerInput = json['customer_input'];
    customerPlaceholder = json['customer_placeholder'];
    isRequired = int.tryParse('${json['is_required'] ?? 0}') ?? 0;
    isImage = int.tryParse('${json['is_image'] ?? 0}') ?? 0;
    isDisplay = int.tryParse('${json['is_display'] ?? 0}') ?? 0;
  }
}
