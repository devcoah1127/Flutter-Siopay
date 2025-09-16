class UserDetails {
  int id;
  String firstname;
  String lastname;
  String email;
  String phone;
  String country;
  String? pic;
  String? account_number;
  String? referral_code;
  String? location;
  int? status;

  UserWallet? userWallet;

  UserDetails(
      {required this.id,
      required this.firstname,
      required this.lastname,
      required this.email,
      required this.phone,
      required this.country,
      required this.pic,
      this.status,
      this.account_number,
      this.referral_code,
      this.location,
      this.userWallet});

  UserDetails.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        firstname = json['name'] ?? json['name'].toString(),
        lastname = json['lname'] ?? json['name'].toString().split(' ').last,
        email = json['email'],
        phone = json['phone'],
        country = json['country_code'],
        pic = json['photo'],
        status = json['status'],
        account_number = json['account_number'],
        referral_code = json['referral_code'],
        location = json['location'],
        userWallet = json['userWallet'] != null
            ? UserWallet.fromJson(json['userWallet'])
            : null;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = firstname;
    data['lname'] = lastname;

    data['email'] = email;
    data['phone'] = phone;
    data['country_code'] = country;
    data['photo'] = pic;
    data['status'] = status;
    data['account_number'] = account_number;
    data['referral_code'] = referral_code;
    data['location'] = location;
    if (userWallet != null) {
      data['userWallet'] = userWallet!.toJson();
    }
    return data;
  }
}

class UserWallet {
  int? id;
  var totalBalance;
  var availableBalance;
  var commissionBalance;
  int? userId;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? title;
  int? ownerId;
  List<WalletServices>? walletServices;

  UserWallet(
      {this.id,
      this.totalBalance,
      this.availableBalance,
      this.commissionBalance,
      this.userId,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.title,
      this.ownerId,
      this.walletServices});

  UserWallet.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    totalBalance = json['total_balence'];
    availableBalance = json['avialable_balence'];
    commissionBalance = json['commission_balence'];
    userId = json['user_id'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    title = json['title'];
    ownerId = json['owner_id'];
    if (json['wallet_services'] != null) {
      walletServices = <WalletServices>[];
      json['wallet_services'].forEach((v) {
        walletServices!.add(WalletServices.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['total_balence'] = totalBalance;
    data['avialable_balence'] = availableBalance;
    data['commission_balence'] = commissionBalance;
    data['user_id'] = userId;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['title'] = title;
    data['owner_id'] = ownerId;
    if (walletServices != null) {
      data['wallet_services'] = walletServices!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class WalletServices {
  int? id;
  int? walletId;
  int? serviceId;
  String? createdAt;
  String? updatedAt;
  String? balance;

  WalletServices(
      {this.id,
      this.walletId,
      this.serviceId,
      this.createdAt,
      this.updatedAt,
      this.balance});

  WalletServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    walletId = json['wallet_id'];
    serviceId = json['service_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    balance = json['balance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['wallet_id'] = walletId;
    data['service_id'] = serviceId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['balance'] = balance;
    return data;
  }
}
