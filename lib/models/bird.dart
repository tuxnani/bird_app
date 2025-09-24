/// Bird model class that represents a bird with its properties
/// This class contains all the information needed to display a bird in the app
class Bird {
  /// English name of the bird
  final String name;
  
  /// Telugu name of the bird (displayed prominently in the app)
  final String teluguName;
  
  /// Path to the bird's image file in assets folder
  final String imagePath;
  
  /// URL link to learn more about the bird (opens in browser)
  final String infoUrl;
  
  /// Scientific name of the bird (optional)
  final String? scientificName;
  
  /// Brief description of the bird (optional)
  final String? description;
  
  /// Habitat information (optional)
  final String? habitat;
  
  /// Whether this bird is marked as favorite by user
  bool isFavorite;

  /// Constructor for creating a Bird object
  Bird({
    required this.name,
    required this.teluguName,
    required this.imagePath,
    required this.infoUrl,
    this.scientificName,
    this.description,
    this.habitat,
    this.isFavorite = false,
  });

  /// Convert Bird object to JSON (useful for saving data)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'teluguName': teluguName,
      'imagePath': imagePath,
      'infoUrl': infoUrl,
      'scientificName': scientificName,
      'description': description,
      'habitat': habitat,
      'isFavorite': isFavorite,
    };
  }

  /// Create Bird object from JSON (useful for loading saved data)
  factory Bird.fromJson(Map<String, dynamic> json) {
    return Bird(
      name: json['name'] ?? '',
      teluguName: json['teluguName'] ?? '',
      imagePath: json['imagePath'] ?? '',
      infoUrl: json['infoUrl'] ?? '',
      scientificName: json['scientificName'],
      description: json['description'],
      habitat: json['habitat'],
      isFavorite: json['isFavorite'] ?? false,
    );
  }

  /// Create a copy of this bird with some properties changed
  Bird copyWith({
    String? name,
    String? teluguName,
    String? imagePath,
    String? infoUrl,
    String? scientificName,
    String? description,
    String? habitat,
    bool? isFavorite,
  }) {
    return Bird(
      name: name ?? this.name,
      teluguName: teluguName ?? this.teluguName,
      imagePath: imagePath ?? this.imagePath,
      infoUrl: infoUrl ?? this.infoUrl,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      habitat: habitat ?? this.habitat,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// String representation of the bird (for debugging)
  @override
  String toString() {
    return 'Bird(name: $name, teluguName: $teluguName, scientificName: $scientificName)';
  }

  /// Check if two birds are equal
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Bird &&
        other.name == name &&
        other.teluguName == teluguName &&
        other.imagePath == imagePath;
  }

  /// Hash code for the bird (used in sets and maps)
  @override
  int get hashCode {
    return name.hashCode ^ teluguName.hashCode ^ imagePath.hashCode;
  }
}

/// Function that returns a list of sample birds for the app
/// You can modify this list to add more birds or change existing ones
List<Bird> getBirds() {
  return [
    Bird(
      name: 'Peacock',
      teluguName: 'నెమలి',
      scientificName: 'Pavo cristatus',
      imagePath: 'images/peacock.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Indian_peafowl',
      description: 'The Indian peafowl is the national bird of India. Males have beautiful iridescent tail feathers.',
      habitat: 'Forests, grasslands, and cultivated areas',
    ),
    
    Bird(
      name: 'House Sparrow',
      teluguName: 'పిచ్చుక',
      scientificName: 'Passer domesticus',
      imagePath: 'images/sparrow.png',
      infoUrl: 'https://en.wikipedia.org/wiki/House_sparrow',
      description: 'Small, common bird found in urban and rural areas. Known for their chirping sounds.',
      habitat: 'Urban areas, villages, and agricultural fields',
    ),
    
    Bird(
      name: 'House Crow',
      teluguName: 'కాకి',
      scientificName: 'Corvus splendens',
      imagePath: 'images/crow.png',
      infoUrl: 'https://en.wikipedia.org/wiki/House_crow',
      description: 'Intelligent black bird known for problem-solving abilities and adaptability.',
      habitat: 'Urban areas, towns, and villages',
    ),
    
    Bird(
      name: 'Brahminy Kite',
      teluguName: 'గద్ద',
      scientificName: 'Haliastur indus',
      imagePath: 'images/eagle.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Brahminy_kite',
      description: 'A medium-sized bird of prey with distinctive white head and breast.',
      habitat: 'Wetlands, coasts, and near water bodies',
    ),
    
    Bird(
      name: 'Rose-ringed Parakeet',
      teluguName: 'చిలుక',
      scientificName: 'Psittacula krameri',
      imagePath: 'images/parrot.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Rose-ringed_parakeet',
      description: 'Bright green parrot with a distinctive rose-colored ring around the neck in males.',
      habitat: 'Forests, parks, gardens, and urban areas',
    ),
    
    Bird(
      name: 'Indian Robin',
      teluguName: 'పొద్దు పిట్ట',
      scientificName: 'Copsychus fulicatus',
      imagePath: 'images/robin.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Indian_robin',
      description: 'Small bird with black and brown plumage, known for its melodious song.',
      habitat: 'Open scrub, grasslands, and rocky areas',
    ),
    
    Bird(
      name: 'Common Myna',
      teluguName: 'సారిక',
      scientificName: 'Acridotheres tristis',
      imagePath: 'images/myna.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Common_myna',
      description: 'Brown bird with black head and yellow patches, excellent at mimicking sounds.',
      habitat: 'Urban areas, parks, and open woodlands',
    ),
    
    Bird(
      name: 'White-throated Kingfisher',
      teluguName: 'లకుముకి',
      scientificName: 'Halcyon smyrnensis',
      imagePath: 'images/kingfisher.png',
      infoUrl: 'https://en.wikipedia.org/wiki/White-throated_kingfisher',
      description: 'Colorful bird with bright blue wings and back, white throat and breast.',
      habitat: 'Near water bodies, wetlands, and mangroves',
    ),
    
    Bird(
      name: 'Red-vented Bulbul',
      teluguName: 'బుల్ బుల్',
      scientificName: 'Pycnonotus cafer',
      imagePath: 'images/bulbul.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Red-vented_bulbul',
      description: 'Medium-sized songbird with distinctive red patch under the tail.',
      habitat: 'Gardens, parks, and open woodlands',
    ),
    
    Bird(
      name: 'Oriental Magpie-Robin',
      teluguName: 'దయాల పక్షి',
      scientificName: 'Copsychus saularis',
      imagePath: 'images/magpie_robin.png',
      infoUrl: 'https://en.wikipedia.org/wiki/Oriental_magpie-robin',
      description: 'Black and white bird known for its beautiful songs and mimicking abilities.',
      habitat: 'Gardens, parks, and wooded areas',
    ),
  ];
}

/// Function to get birds filtered by habitat
List<Bird> getBirdsByHabitat(String habitat) {
  final allBirds = getBirds();
  return allBirds.where((bird) => 
    bird.habitat?.toLowerCase().contains(habitat.toLowerCase()) ?? false
  ).toList();
}

/// Function to get favorite birds only
List<Bird> getFavoriteBirds() {
  final allBirds = getBirds();
  return allBirds.where((bird) => bird.isFavorite).toList();
}

/// Function to search birds by name (English or Telugu)
List<Bird> searchBirds(String query) {
  if (query.isEmpty) return getBirds();
  
  final allBirds = getBirds();
  final lowerQuery = query.toLowerCase();
  
  return allBirds.where((bird) =>
    bird.name.toLowerCase().contains(lowerQuery) ||
    bird.teluguName.contains(query) ||
    (bird.scientificName?.toLowerCase().contains(lowerQuery) ?? false)
  ).toList();
}

/// Enum for different bird categories (if you want to categorize birds)
enum BirdCategory {
  songbird,
  raptor,
  waterbird,
  gamebird,
  seabird,
}

/// Extension on BirdCategory to get Telugu names
extension BirdCategoryExtension on BirdCategory {
  String get teluguName {
    switch (this) {
      case BirdCategory.songbird:
        return 'పాటల పక్షి';
      case BirdCategory.raptor:
        return 'వేట పక్షి';
      case BirdCategory.waterbird:
        return 'నీటి పక్షి';
      case BirdCategory.gamebird:
        return 'ఆట పక్షి';
      case BirdCategory.seabird:
        return 'సముద్ర పక్షి';
    }
  }
  
  String get englishName {
    switch (this) {
      case BirdCategory.songbird:
        return 'Songbird';
      case BirdCategory.raptor:
        return 'Bird of Prey';
      case BirdCategory.waterbird:
        return 'Waterbird';
      case BirdCategory.gamebird:
        return 'Gamebird';
      case BirdCategory.seabird:
        return 'Seabird';
    }
  }
}