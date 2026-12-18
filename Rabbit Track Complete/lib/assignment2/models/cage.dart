class Cage {
  final String id;
  final String cageNumber;
  final int stories;
  final String storyDescription;
  final String imagePath;
  final String status;
  final int capacity;
  final List<String> assignedRabbits;
  final String dimensions;

  const Cage({
    required this.id,
    required this.cageNumber,
    required this.stories,
    required this.storyDescription,
    required this.imagePath,
    required this.status,
    required this.capacity,
    required this.assignedRabbits,
    required this.dimensions,
  });

  Cage copyWith({
    String? id,
    String? cageNumber,
    int? stories,
    String? storyDescription,
    String? imagePath,
    String? status,
    int? capacity,
    List<String>? assignedRabbits,
    String? dimensions,
  }) {
    return Cage(
      id: id ?? this.id,
      cageNumber: cageNumber ?? this.cageNumber,
      stories: stories ?? this.stories,
      storyDescription: storyDescription ?? this.storyDescription,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      capacity: capacity ?? this.capacity,
      assignedRabbits: assignedRabbits ?? this.assignedRabbits,
      dimensions: dimensions ?? this.dimensions,
    );
  }
}

const List<Cage> initialCages = [
  Cage(
    id: 'c1',
    cageNumber: 'A-03',
    stories: 2,
    storyDescription: '2-Story hutch with upper nesting loft and ground ramp',
    imagePath: 'assets/images/cage_hutch.jpg',
    status: 'Occupied',
    capacity: 2,
    assignedRabbits: ['Snowy (RT-001)'],
    dimensions: '140 x 65 x 100 cm',
  ),
  Cage(
    id: 'c2',
    cageNumber: 'A-05',
    stories: 3,
    storyDescription: '3-Story luxury condo with wooden ramps and feeding tier',
    imagePath: 'assets/images/cage_condo.jpg',
    status: 'Occupied',
    capacity: 3,
    assignedRabbits: ['Coco (RT-002)'],
    dimensions: '120 x 70 x 135 cm',
  ),
  Cage(
    id: 'c3',
    cageNumber: 'B-01',
    stories: 2,
    storyDescription: '2-Story outdoor wooden hutch with weatherproof green roof',
    imagePath: 'assets/images/cage_hutch.jpg',
    status: 'Occupied',
    capacity: 2,
    assignedRabbits: ['Shadow (RT-003)'],
    dimensions: '140 x 65 x 100 cm',
  ),
  Cage(
    id: 'c4',
    cageNumber: 'B-04',
    stories: 3,
    storyDescription: '3-Story indoor timber condo with soft bedding & exercise run',
    imagePath: 'assets/images/cage_condo.jpg',
    status: 'Occupied',
    capacity: 3,
    assignedRabbits: ['Brownie (RT-004)'],
    dimensions: '120 x 70 x 135 cm',
  ),
  Cage(
    id: 'c5',
    cageNumber: 'B-07',
    stories: 2,
    storyDescription: '2-Story breeding enclosure with private quiet partition',
    imagePath: 'assets/images/cage_hutch.jpg',
    status: 'Occupied',
    capacity: 2,
    assignedRabbits: ['Pearl (RT-005)'],
    dimensions: '135 x 65 x 95 cm',
  ),
  Cage(
    id: 'c6',
    cageNumber: 'A-01',
    stories: 1,
    storyDescription: '1-Story ground-level observation & recovery cage',
    imagePath: 'assets/images/cage_hutch.jpg',
    status: 'Available',
    capacity: 1,
    assignedRabbits: [],
    dimensions: '100 x 60 x 70 cm',
  ),
  Cage(
    id: 'c7',
    cageNumber: 'A-02',
    stories: 2,
    storyDescription: '2-Story double tier unit freshly cleaned and prepped',
    imagePath: 'assets/images/cage_condo.jpg',
    status: 'Available',
    capacity: 2,
    assignedRabbits: [],
    dimensions: '125 x 65 x 110 cm',
  ),
  Cage(
    id: 'c8',
    cageNumber: 'B-02',
    stories: 2,
    storyDescription: '2-Story wooden hutch undergoing routine sanitation',
    imagePath: 'assets/images/cage_hutch.jpg',
    status: 'Cleaning',
    capacity: 2,
    assignedRabbits: [],
    dimensions: '140 x 65 x 100 cm',
  ),
];
