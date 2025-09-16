import 'dart:convert';

import 'package:flutter/material.dart';

class DynamicField {
  final String name;
  final String inputType;
  final Map<String, dynamic>? options;

  DynamicField({required this.name, required this.inputType, this.options});

  factory DynamicField.fromJson(Map<String, dynamic> json) {
    final validation = json['validations']?.firstWhere(
      (v) =>
          v['validation_type'] == 'inclusion' && v['validation_value'] != null,
      orElse: () => null,
    );
    return DynamicField(
      name: json['field_name'],
      inputType: validation?['input_type'] ?? 'input',
      options: validation != null
          ? Map<String, String>.from(
              jsonDecode(validation['validation_value'])['in'])
          : null,
    );
  }
}

Widget buildDynamicForm(List<DynamicField> fields) {
  return Column(
    children: fields.map((field) {
      if (field.inputType == 'select' && field.options != null) {
        return DropdownButtonFormField<String>(
          decoration: InputDecoration(labelText: field.name),
          items: field.options!.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (val) {},
        );
      } else {
        return TextFormField(
          decoration: InputDecoration(labelText: field.name),
        );
      }
    }).toList(),
  );
}
