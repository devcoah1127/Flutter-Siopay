
class Country {

  int id;
  String name;
  String code;

  Country({
    required this.id,
    required this.name,
    required this.code
  });

  factory Country.fromJsn(Map jsn) => Country(
      id: jsn['id'],
      name: jsn['country_name'],
      code: jsn['country_alpha2code']
  );

  @override
  bool operator ==(Object other) => other is Country && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(name, id);

}