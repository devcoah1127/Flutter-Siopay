class Ad {

  int id;
  String image;
  String link;

  Ad({required this.id, required this.image, required this.link});

  factory Ad.fromJsn(Map<String, dynamic> jsn) => Ad(
    id: jsn['id'],
    image: jsn['image'],
    link: jsn['link'],
  );

}