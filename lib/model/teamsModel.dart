class Team {
  final int id;
  final String name;
  final String description;
  final String? image;
 
  Team({
    required this.id,
    required this.name,
   required this.description,
    this.image,
   
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      image: json['image'],
     
    );
  }
}

