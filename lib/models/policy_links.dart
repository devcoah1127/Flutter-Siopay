class PolicyLinkResponse {
  bool? status;
  String? message;
  List<PolicyLinks>? data;

  PolicyLinkResponse({this.status, this.message, this.data});

  PolicyLinkResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <PolicyLinks>[];
      json['data'].forEach((v) {
        data?.add(new PolicyLinks.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PolicyLinks {
  int? id;
  String? menu;
  String? title;
  String? description;

  PolicyLinks({this.id, this.menu, this.title, this.description});

  PolicyLinks.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    menu = json['menu'];
    title = json['title'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['menu'] = this.menu;
    data['title'] = this.title;
    data['description'] = this.description;
    return data;
  }
}
