import 'dart:convert';

class SignInRequest{
  final String phone;
  final String password;

  SignInRequest({required this.phone ,required this.password});

  factory SignInRequest.fromRaw(String str) => SignInRequest.fromJson(json.decode(str));

  factory SignInRequest.fromJson(Map<String, dynamic> json)=> SignInRequest(phone: json['phone'], password: json['password']);

  Map<dynamic, dynamic> toJson() =>
      {"phone": phone, "password": password};
}

class SignUpRequest{
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  String? password;
  String? confirmPassword;
  String? businessName;
  String? businessAddress;
  String? businessState;
  String? businessCity;
  int? type;


  SignUpRequest({
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.password,
    this.confirmPassword,
    this.businessName,
    this.businessAddress, this.businessState,this.businessCity,
    this.type
  });

  Map<String, dynamic> toJson()=>{
    "firstname": firstName,
    "lastname": lastName,
    "email": email,
    "phone": phone,
    "password": password,
    "confirmpassword": confirmPassword,
    "type":type,
    "business_name": businessName,
    "business_address": businessAddress,
    "business_state": businessState,
    "business_city": businessCity
  };
}

class PasswordResetRequest{
  final String email;

  PasswordResetRequest({required this.email});

  Map<dynamic, String> toJson() => {"email" : email};

}