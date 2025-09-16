import 'dart:convert';

import 'package:siopay/models/user.dart';

class SignInReturn {
  final String token;
  final UserDetails userDetails;

  SignInReturn({required this.token, required this.userDetails});

  factory SignInReturn.fromRawJson(String str) =>
      SignInReturn.fromJson(json.decode(str));

  factory SignInReturn.fromJson(Map<String, dynamic> jsn) => SignInReturn(
      token: jsn['access_token'],
      userDetails: UserDetails.fromJson(jsn['user']));
}
