import 'package:siopay/models/service_model.dart';
import 'package:siopay/models/user.dart';

class SingleServiceModel {
  ServiceModel? service;
  UserWallet? userWallet;
  Type? type;

  SingleServiceModel({this.service, this.userWallet, this.type});

  SingleServiceModel.fromJson(Map<String, dynamic> json) {
    service =
        json['service'] != null ? ServiceModel.fromJson(json['service']) : null;
    userWallet = json['user_wallet'] != null
        ? UserWallet.fromJson(json['user_wallet'])
        : null;
    type = json['type'] != null ? Type.fromJson(json['type']) : null;
  }
}

class Type {
  String? s11;
  String? s12;
  String? s13;

  Type({this.s11, this.s12, this.s13});

  Type.fromJson(Map<String, dynamic> json) {
    s11 = json['11'];
    s12 = json['12'];
    s13 = json['13'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['11'] = s11;
    data['12'] = s12;
    data['13'] = s13;
    return data;
  }

  /// Helper to get key-value map for dropdown
  Map<String, String> toMap() {
    final map = <String, String>{};
    if (s11 != null) map['11'] = s11!;
    if (s12 != null) map['12'] = s12!;
    if (s13 != null) map['13'] = s13!;
    return map;
  }
}
