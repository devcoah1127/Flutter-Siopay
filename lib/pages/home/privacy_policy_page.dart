import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/policy_links.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/services/localization_service.dart';

class PrivacyPolicyPage extends StatefulWidget {
  final String? title;
  const PrivacyPolicyPage({Key? key, this.title}) : super(key: key);

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  PolicyLinkResponse? response;
  String? htmlToShow;
  String? title;
  NetworkResult result = NetworkResult.loading('');
  String? _currentLanguage;

  @override
  void initState() {
    super.initState();
    getPolicy();
  }

  getPolicy() async {
    try {
      // setState(() {
      //   result = NetworkResult.loading('');
      // });
      var resultPolicy = await transferService.getPolicy();
      // result = NetworkResult.success(resultPolicy);

      if (resultPolicy is SuccessState) {
        response = resultPolicy.value;
        if (widget.title != null && response?.data != null) {
          final match = response!.data!.firstWhere(
            (item) => item.menu?.toLowerCase() == widget.title!.toLowerCase(),
            orElse: () => PolicyLinks(title: '', description: ''),
          );
          if (match.menu != null && match.menu!.isNotEmpty) {
            htmlToShow = match.description;
            title = match.title;
          } else {
            htmlToShow = null;
          }
        }
        setState(() {
          result = NetworkResult.success(resultPolicy);
        });
      } else {
        if (mounted) {
          setState(() {
            result = NetworkResult.error('Failed to load policy');
          });
        }
      }
    } catch (e) {
      setState(() {
        result = NetworkResult.error('Failed to load policy');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            title: Text(title ?? "",
                style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white,
            foregroundColor: Theme.of(context).primaryColor,
            elevation: 0,
            iconTheme: IconThemeData(color: Theme.of(context).primaryColor),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: htmlToShow != null && htmlToShow!.isNotEmpty
                ? Html(data: htmlToShow)
                : htmlToShow == null
                    ? Center(child: CircularProgressIndicator())
                    : Center(child: Text('No policy found for this title.')),
          ),
        );
      },
    );
  }
}
