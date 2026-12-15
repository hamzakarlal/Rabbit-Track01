class Rabbit {
  final String name;
  final String tagNumber;
  final String breed;
  final String gender;
  final String cageNumber;
  final String dateOfBirth;
  final String imagePath;

  const Rabbit({
    required this.name,
    required this.tagNumber,
    required this.breed,
    required this.gender,
    required this.cageNumber,
    required this.dateOfBirth,
    this.imagePath = 'assets/images/rabbit_white.png',
  });
}

const List<Rabbit> dummyRabbits = [
  Rabbit(
    name: 'Snowy',
    tagNumber: 'RT-001',
    breed: 'New Zealand White',
    gender: 'Female',
    cageNumber: 'A-03',
    dateOfBirth: '12 Mar 2025',
    imagePath: 'assets/images/rabbit_white.png',
  ),
  Rabbit(
    name: 'Coco',
    tagNumber: 'RT-002',
    breed: 'Dutch',
    gender: 'Male',
    cageNumber: 'A-05',
    dateOfBirth: '28 Apr 2025',
    imagePath: 'assets/images/rabbit_dutch.png',
  ),
  Rabbit(
    name: 'Shadow',
    tagNumber: 'RT-003',
    breed: 'Rex',
    gender: 'Male',
    cageNumber: 'B-01',
    dateOfBirth: '10 Jun 2025',
    imagePath: 'assets/images/rabbit_rex.png',
  ),
  Rabbit(
    name: 'Brownie',
    tagNumber: 'RT-004',
    breed: 'Lop',
    gender: 'Female',
    cageNumber: 'B-04',
    dateOfBirth: '22 Jul 2025',
    imagePath: 'assets/images/rabbit_lop.png',
  ),
  Rabbit(
    name: 'Pearl',
    tagNumber: 'RT-005',
    breed: 'Californian',
    gender: 'Female',
    cageNumber: 'B-07',
    dateOfBirth: '05 Sep 2025',
    imagePath: 'assets/images/rabbit_white.png',
  ),
];
