import 'package:dart_countries/dart_countries.dart';
import 'package:siopay/models/service_model.dart';

// class Beneficiary {
//   int id;
//   String firstName;
//   String lastName;
//   String gender;
//   String phone;
//   String relationship;
//   int countryId;
//   Countries? country;
//   List<BankAccount> bankAccounts;
//   String? beneficiaryEmail;

//   String? status;
//   String? identityType;
//   String? identityNumber;
//   String? frontAttachment;
//   String? backAttachment;
//   int? cityId;
//   String? stateName;
//   int? customerId;
//   String? bankAccountType;
//   String? accountNumber;
//   String? iban;
//   String? bankName;
//   String? accountHolderName;
//   int? userId;
//   String? createdAt;
//   String? updatedAt;
//   String? bankCode;
//   String? businessName;
//   int? deleted;
//   String? mobileProvider;
//   String? cashProvider;
//   String? street;
//   int? postalCode;
//   String? branchCode;
//   String? sortCode;
//   String? reference;
//   String? identityCardId;
//   String? pixKeyType;
//   String? pixKeyValue;
//   int? bankId;
//   Null city;
//   AzaBank? azaBank;

//   Beneficiary(
//       {required this.id,
//       required this.firstName,
//       required this.lastName,
//       required this.gender,
//       required this.phone,
//       required this.relationship,
//       required this.countryId,
//       required this.country,
//       required this.bankAccounts,
//       this.beneficiaryEmail,
//       this.status,
//       this.identityType,
//       this.identityNumber,
//       this.frontAttachment,
//       this.backAttachment,
//       this.cityId,
//       this.stateName,
//       this.customerId,
//       this.bankAccountType,
//       this.accountNumber,
//       this.iban,
//       this.bankName,
//       this.accountHolderName,
//       this.userId,
//       this.createdAt,
//       this.updatedAt,
//       this.bankCode,
//       this.businessName,
//       this.deleted,
//       this.mobileProvider,
//       this.cashProvider,
//       this.street,
//       this.postalCode,
//       this.branchCode,
//       this.sortCode,
//       this.reference,
//       this.identityCardId,
//       this.pixKeyType,
//       this.pixKeyValue,
//       this.bankId,
//       this.city,
//       this.azaBank});

//   factory Beneficiary.fromJson(Map jsn) {
//     return Beneficiary(
//         id: jsn['id'],
//         firstName: jsn['first_name'] ?? '',
//         lastName: jsn['last_name'] ?? '',
//         gender: jsn['gender'] ?? '',
//         phone: jsn['phone'] ?? '',
//         relationship: jsn['relationship'] ?? '',
//         countryId: jsn['country_id'] ?? 0,
//         country:
//             jsn['country'] != null ? Countries.fromJson(jsn['country']) : null,
//         bankAccounts: (jsn['bank_accounts'] ?? [])
//             .map<BankAccount>((e) => BankAccount.fromJson(e))
//             .toList(),
//         beneficiaryEmail: jsn['beneficiary_email'],
//         status: jsn['status'],
//         identityType: jsn['identity_type'],
//         identityNumber: jsn['identity_number'],
//         frontAttachment: jsn['front_attachment'],
//         backAttachment: jsn['back_attachment'],
//         cityId: jsn['city_id'],
//         stateName: jsn['state_name'],
//         customerId: jsn['customer_id'],
//         bankAccountType: jsn['bank_account_type'],
//         accountNumber: jsn['account_number'],
//         iban: jsn['iban'],
//         bankName: jsn['bank_name'],
//         accountHolderName: jsn['account_holder_name'],
//         userId: jsn['user_id'],
//         createdAt: jsn['created_at'],
//         updatedAt: jsn['updated_at'],
//         bankCode: jsn['bank_code'],
//         businessName: jsn['business_name'],
//         deleted: jsn['deleted'],
//         mobileProvider: jsn['mobile_provider'],
//         cashProvider: jsn['cash_provider'],
//         street: jsn['street'],
//         postalCode: jsn['postal_code'],
//         branchCode: jsn['branch_code'],
//         sortCode: jsn['sort_code'],
//         reference: jsn['reference'],
//         identityCardId: jsn['identity_card_id'],
//         pixKeyType: jsn['pix_key_type'],
//         pixKeyValue: jsn['pix_key_value'],
//         bankId: jsn['bank_id'],
//         city: jsn['city'],
//         azaBank: jsn['aza_bank'] != null
//             ? new AzaBank.fromJson(jsn['aza_bank'])
//             : null);
//   }

//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'first_name': firstName,
//         'last_name': lastName,
//         'gender': gender,
//         'phone': phone,
//         'relationship': relationship,
//         'country_id': countryId,
//         'country': country?.toJson(),
//         'bank_accounts': bankAccounts.map((e) => e.toJson()).toList(),
//         'beneficiary_email': beneficiaryEmail,

//          'status' :status,
//     data['identity_type'] = this.identityType;
//     data['identity_number'] = this.identityNumber;
//     data['front_attachment'] = this.frontAttachment;
//     data['back_attachment'] = this.backAttachment;
//     data['country_id'] = this.countryId;
//     data['city_id'] = this.cityId;
//     data['state_name'] = this.stateName;
//     data['customer_id'] = this.customerId;
//     data['bank_account_type'] = this.bankAccountType;
//     data['account_number'] = this.accountNumber;
//     data['iban'] = this.iban;
//     data['bank_name'] = this.bankName;
//     data['account_holder_name'] = this.accountHolderName;
//     data['user_id'] = this.userId;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     data['beneficiary_email'] = this.beneficiaryEmail;
//     data['bank_code'] = this.bankCode;
//     data['business_name'] = this.businessName;
//     data['deleted'] = this.deleted;
//     data['mobile_provider'] = this.mobileProvider;
//     data['cash_provider'] = this.cashProvider;
//     data['street'] = this.street;
//     data['postal_code'] = this.postalCode;
//     data['branch_code'] = this.branchCode;
//     data['sort_code'] = this.sortCode;
//     data['reference'] = this.reference;
//     data['identity_card_id'] = this.identityCardId;
//     data['pix_key_type'] = this.pixKeyType;
//     data['pix_key_value'] = this.pixKeyValue;
//     data['bank_id'] = this.bankId;
//     if (this.country != null) {
//       data['country'] = this.country.toJson();
//     }
//     data['city'] = this.city;
//     if (this.azaBank != null) {
//       data['aza_bank'] = this.azaBank.toJson();
//     }
//       };

//   @override
//   bool operator ==(Object other) =>
//       other is Beneficiary &&
//       other.id == id &&
//       other.firstName == firstName &&
//       other.lastName == lastName;

//   @override
//   int get hashCode => Object.hash(id, firstName, lastName);
// }

class Beneficiary {
  int? id;
  String? firstName;
  String? lastName;
  String? gender;
  String? phone;
  String? relationship;
  int? countryId;
  Countries? country;
  List<BankAccount>? bankAccounts;
  String? beneficiaryEmail;
  String? reason;
  String? status;
  String? identityType;
  String? identityNumber;
  String? frontAttachment;
  String? backAttachment;
  int? cityId;
  String? stateName;
  int? customerId;
  String? bankAccountType;
  int? bankAccount;
  String? accountNumber;
  String? iban;
  String? bankName;
  String? accountHolderName;
  int? userId;
  String? createdAt;
  String? updatedAt;
  String? bankCode;
  String? businessName;
  int? deleted;
  String? mobileProvider;
  String? phoneNumber;

  String? cashProvider;
  String? street;
  int? postalCode;
  String? branchCode;
  String? sortCode;
  String? reference;
  String? identityCardId;
  String? pixKeyType;
  String? pixKeyValue;
  int? bankId;
  Null city;
  AzaBank? azaBank;
  Beneficiary(
      {this.id,
      this.firstName,
      this.lastName,
      this.phone,
      this.gender,
      this.relationship,
      this.status,
      this.identityType,
      this.identityNumber,
      this.frontAttachment,
      this.backAttachment,
      this.countryId,
      this.cityId,
      this.stateName,
      this.customerId,
      this.bankAccountType,
      this.bankAccount,
      this.accountNumber,
      this.iban,
      this.bankName,
      this.accountHolderName,
      this.userId,
      this.createdAt,
      this.updatedAt,
      this.beneficiaryEmail,
      this.bankCode,
      this.businessName,
      this.deleted,
      this.mobileProvider,
      this.phoneNumber,
      this.cashProvider,
      this.street,
      this.postalCode,
      this.branchCode,
      this.sortCode,
      this.reference,
      this.identityCardId,
      this.pixKeyType,
      this.pixKeyValue,
      this.bankId,
      this.country,
      this.city,
      this.azaBank,
      this.reason});

  Beneficiary.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    phone = json['phone'];
    gender = json['gender'];
    relationship = json['relationship'];
    status = json['status'];
    identityType = json['identity_type'];
    identityNumber = json['identity_number'];
    frontAttachment = json['front_attachment'];
    backAttachment = json['back_attachment'];
    countryId = json['country_id'];
    cityId = json['city_id'];
    stateName = json['state_name'];
    customerId = json['customer_id'];
    bankAccountType = json['bank_account_type'];
    bankAccount = json['bank_account'];
    accountNumber = json['account_number'];
    iban = json['iban'];
    bankName = json['bank_name'];
    accountHolderName = json['account_holder_name'];
    userId = json['user_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    beneficiaryEmail = json['beneficiary_email'];
    bankCode = json['bank_code'];
    businessName = json['business_name'];
    deleted = json['deleted'];
    mobileProvider = json['mobile_provider'];
    phoneNumber = json['phone_number'];
    cashProvider = json['cash_provider'];
    street = json['street'];
    postalCode = json['postal_code'];
    branchCode = json['branch_code'];
    sortCode = json['sort_code'];
    reference = json['reference'];
    identityCardId = json['identity_card_id'];
    pixKeyType = json['pix_key_type'];
    pixKeyValue = json['pix_key_value'];
    bankId = json['bank_id'];
    country = json['country'] != null
        ? new Countries.fromJson(json['country'])
        : null;
    city = json['city'];
    azaBank = json['aza_bank'] != null
        ? new AzaBank.fromJson(json['aza_bank'])
        : null;
    reason = json['reason'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['first_name'] = this.firstName;
    data['last_name'] = this.lastName;
    data['phone'] = this.phone;
    data['gender'] = this.gender;
    data['relationship'] = this.relationship;
    data['status'] = this.status;
    data['identity_type'] = this.identityType;
    data['identity_number'] = this.identityNumber;
    data['front_attachment'] = this.frontAttachment;
    data['back_attachment'] = this.backAttachment;
    data['country_id'] = this.countryId;
    data['city_id'] = this.cityId;
    data['state_name'] = this.stateName;
    data['customer_id'] = this.customerId;
    data['bank_account_type'] = this.bankAccountType;
    data['bank_account'] = this.bankAccount;

    data['account_number'] = this.accountNumber;
    data['iban'] = this.iban;
    data['bank_name'] = this.bankName;
    data['account_holder_name'] = this.accountHolderName;
    data['user_id'] = this.userId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['beneficiary_email'] = this.beneficiaryEmail;
    data['bank_code'] = this.bankCode;
    data['business_name'] = this.businessName;
    data['deleted'] = this.deleted;
    data['mobile_provider'] = this.mobileProvider;
    data['phone_number'] = this.phoneNumber;
    data['cash_provider'] = this.cashProvider;
    data['street'] = this.street;
    data['postal_code'] = this.postalCode;
    data['branch_code'] = this.branchCode;
    data['sort_code'] = this.sortCode;
    data['reference'] = this.reference;
    data['identity_card_id'] = this.identityCardId;
    data['pix_key_type'] = this.pixKeyType;
    data['pix_key_value'] = this.pixKeyValue;
    data['bank_id'] = this.bankId;
    if (this.country != null) {
      data['country'] = this.country?.toJson();
    }
    data['city'] = this.city;
    if (this.azaBank != null) {
      data['aza_bank'] = this.azaBank?.toJson();
    }
    data['reason'] = this.reason;
    return data;
  }

  @override
  bool operator ==(Object other) =>
      other is Beneficiary &&
      other.id == id &&
      other.firstName == firstName &&
      other.lastName == lastName;

  @override
  int get hashCode => Object.hash(id, firstName, lastName);
}

class BeneficiaryCountry {
  int id;
  String phoneCode;

  BeneficiaryCountry({
    required this.id,
    required this.phoneCode,
  });

  factory BeneficiaryCountry.fromJson(Map<String, dynamic> json) =>
      BeneficiaryCountry(
        id: json['id'],
        phoneCode: json['phonecode'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'phonecode': phoneCode,
      };
}

class BankAccount {
  int? id;
  String? firstName;
  String? lastName;
  String? fatherName;
  String? phone;
  String? dob;
  String? gender;
  String? relationship;
  String? status;
  String? identityType;
  String? identityNumber;
  Null frontAttachment;
  Null backAttachment;
  int? countryId;
  Null cityId;
  String? stateName;
  Null customerId;
  String? bankAccountType;
  String? accountNumber;
  String? iban;
  String? bankName;
  String? accountHolderName;
  int? userId;
  String? createdAt;
  String? updatedAt;
  String? beneficiaryEmail;
  String? bankCode;
  String? businessName;
  int? deleted;

  BankAccount(
      {this.id,
      this.firstName,
      this.lastName,
      this.fatherName,
      this.phone,
      this.dob,
      this.gender,
      this.relationship,
      this.status,
      this.identityType,
      this.identityNumber,
      this.frontAttachment,
      this.backAttachment,
      this.countryId,
      this.cityId,
      this.stateName,
      this.customerId,
      this.bankAccountType,
      this.accountNumber,
      this.iban,
      this.bankName,
      this.accountHolderName,
      this.userId,
      this.createdAt,
      this.updatedAt,
      this.beneficiaryEmail,
      this.bankCode,
      this.businessName,
      this.deleted});

  BankAccount.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    fatherName = json['father_name'];
    phone = json['phone'];
    dob = json['dob'];
    gender = json['gender'];
    relationship = json['relationship'];
    status = json['status'];
    identityType = json['identity_type'];
    identityNumber = json['identity_number'];
    frontAttachment = json['front_attachment'];
    backAttachment = json['back_attachment'];
    countryId = json['country_id'];
    cityId = json['city_id'];
    stateName = json['state_name'];
    customerId = json['customer_id'];
    bankAccountType = json['bank_account_type'];
    accountNumber = json['account_number'];
    iban = json['iban'];
    bankName = json['bank_name'];
    accountHolderName = json['account_holder_name'];
    userId = json['user_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    beneficiaryEmail = json['beneficiary_email'];
    bankCode = json['bank_code'];
    businessName = json['business_name'];
    deleted = json['deleted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['first_name'] = this.firstName;
    data['last_name'] = this.lastName;
    data['father_name'] = this.fatherName;
    data['phone'] = this.phone;
    data['dob'] = this.dob;
    data['gender'] = this.gender;
    data['relationship'] = this.relationship;
    data['status'] = this.status;
    data['identity_type'] = this.identityType;
    data['identity_number'] = this.identityNumber;
    data['front_attachment'] = this.frontAttachment;
    data['back_attachment'] = this.backAttachment;
    data['country_id'] = this.countryId;
    data['city_id'] = this.cityId;
    data['state_name'] = this.stateName;
    data['customer_id'] = this.customerId;
    data['bank_account_type'] = this.bankAccountType;
    data['account_number'] = this.accountNumber;
    data['iban'] = this.iban;
    data['bank_name'] = this.bankName;
    data['account_holder_name'] = this.accountHolderName;
    data['user_id'] = this.userId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['beneficiary_email'] = this.beneficiaryEmail;
    data['bank_code'] = this.bankCode;
    data['business_name'] = this.businessName;
    data['deleted'] = this.deleted;
    return data;
  }
}

class AzaBank {
  int? id;
  String? refId;
  String? type;
  String? provider;
  int? otcPermitted;
  int? isDefault;
  String? createdAt;
  String? updatedAt;

  AzaBank(
      {this.id,
      this.refId,
      this.type,
      this.provider,
      this.otcPermitted,
      this.isDefault,
      this.createdAt,
      this.updatedAt});

  AzaBank.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    refId = json['ref_id'];
    type = json['type'];
    provider = json['provider'];
    otcPermitted = json['otc_permitted'];
    isDefault = json['is_default'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ref_id'] = this.refId;
    data['type'] = this.type;
    data['provider'] = this.provider;
    data['otc_permitted'] = this.otcPermitted;
    data['is_default'] = this.isDefault;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
