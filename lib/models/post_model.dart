class Post {
  final int? id;
  final String title;
  final String body;

  Post({this.id, required this.title, required this.body});

  // Converte JSON para Objeto
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
    );
  }

  // Converte Objeto para JSON (para o POST)
  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'userId': 1, // Exigido pela API do JSONPlaceholder
  };
}