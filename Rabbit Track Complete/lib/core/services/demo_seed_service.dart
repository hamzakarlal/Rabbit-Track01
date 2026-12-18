import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/breeding_model.dart';
import '../../models/cage_model.dart';
import '../../models/feeding_model.dart';
import '../../models/health_model.dart';
import '../../models/inventory_model.dart';
import '../../models/rabbit_model.dart';
import '../../models/sale_model.dart';
import '../constants/app_constants.dart';

/// Seeds realistic, interconnected dummy data across all farm subcollections
/// using deterministic IDs so repeated calls preserve existing records.
class DemoSeedService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<int> seedFarmData(String farmId) async {
    final farmRef = _db.collection(AppConstants.farmsCollection).doc(farmId);
    final now = DateTime.now();
    final records =
        <DocumentReference<Map<String, dynamic>>, Map<String, dynamic>>{};

    // 2. Rabbits (includes all 5 Assignment 2 rabbits + 3 more for full herd coverage)
    final rabbits = <String, RabbitModel>{
      'demo_rt_001': RabbitModel(
        id: 'demo_rt_001',
        farmId: farmId,
        earTag: 'RT-001',
        name: 'Snowy',
        gender: RabbitGender.female,
        breed: 'New Zealand White',
        color: 'White',
        dateOfBirth: DateTime(2025, 3, 12),
        weight: 3.85,
        status: RabbitStatus.pregnant,
        photoUrl: 'assets/images/rabbit_white.png',
        cageNumber: 'A-03',
        farmSection: 'Section A',
        source: 'Home Bred',
        notes: 'Calm, healthy breeding doe. Expecting litter soon; nesting box prepped with fresh straw.',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
      'demo_rt_002': RabbitModel(
        id: 'demo_rt_002',
        farmId: farmId,
        earTag: 'RT-002',
        name: 'Coco',
        gender: RabbitGender.male,
        breed: 'Dutch',
        color: 'Black & White',
        dateOfBirth: DateTime(2025, 4, 28),
        weight: 2.65,
        status: RabbitStatus.active,
        photoUrl: 'assets/images/rabbit_dutch.png',
        cageNumber: 'A-05',
        farmSection: 'Section A',
        source: 'Purchased',
        purchaseCost: 4500,
        purchaseDate: DateTime(2025, 7, 15),
        notes: 'Coco is healthy and active, with a good appetite and calm temperament. Refresh straw bedding every 3 days.',
        createdAt: now.subtract(const Duration(days: 55)),
        updatedAt: now,
      ),
      'demo_rt_003': RabbitModel(
        id: 'demo_rt_003',
        farmId: farmId,
        earTag: 'RT-003',
        name: 'Shadow',
        gender: RabbitGender.male,
        breed: 'Rex',
        color: 'Gray',
        dateOfBirth: DateTime(2025, 6, 10),
        weight: 3.40,
        status: RabbitStatus.active,
        photoUrl: 'assets/images/rabbit_rex.png',
        cageNumber: 'B-01',
        farmSection: 'Section B',
        source: 'Home Bred',
        notes: 'Velvety dense coat, prime breeding buck.',
        createdAt: now.subtract(const Duration(days: 48)),
        updatedAt: now,
      ),
      'demo_rt_004': RabbitModel(
        id: 'demo_rt_004',
        farmId: farmId,
        earTag: 'RT-004',
        name: 'Brownie',
        gender: RabbitGender.female,
        breed: 'Holland Lop',
        color: 'Brown',
        dateOfBirth: DateTime(2025, 7, 22),
        weight: 2.15,
        status: RabbitStatus.active,
        photoUrl: 'assets/images/rabbit_lop.png',
        cageNumber: 'B-04',
        farmSection: 'Section B',
        source: 'Purchased',
        purchaseCost: 6200,
        purchaseDate: DateTime(2025, 10, 5),
        notes: 'Friendly lop doe, excellent mothering record.',
        createdAt: now.subtract(const Duration(days: 40)),
        updatedAt: now,
      ),
      'demo_rt_005': RabbitModel(
        id: 'demo_rt_005',
        farmId: farmId,
        earTag: 'RT-005',
        name: 'Pearl',
        gender: RabbitGender.female,
        breed: 'Californian',
        color: 'White',
        dateOfBirth: DateTime(2025, 9, 5),
        weight: 3.25,
        status: RabbitStatus.pregnant,
        photoUrl: 'assets/images/rabbit_white.png',
        cageNumber: 'B-07',
        farmSection: 'Section B',
        source: 'Home Bred',
        notes: 'Second gestation; monitor calcium & fresh greens daily.',
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now,
      ),
      'demo_rt_006': RabbitModel(
        id: 'demo_rt_006',
        farmId: farmId,
        earTag: 'RT-006',
        name: 'Oreo',
        gender: RabbitGender.male,
        breed: 'Dutch',
        color: 'Spotted',
        dateOfBirth: DateTime(2026, 2, 14),
        weight: 2.40,
        status: RabbitStatus.active,
        photoUrl: 'assets/images/rabbit_dutch.png',
        cageNumber: 'A-02',
        farmSection: 'Section A',
        fatherId: 'demo_rt_002',
        fatherTag: 'RT-002',
        motherId: 'demo_rt_001',
        motherTag: 'RT-001',
        source: 'Home Bred',
        notes: 'Fast-growing kit from Snowy × Coco litter.',
        createdAt: now.subtract(const Duration(days: 22)),
        updatedAt: now,
      ),
      'demo_rt_007': RabbitModel(
        id: 'demo_rt_007',
        farmId: farmId,
        earTag: 'RT-007',
        name: 'Rusty',
        gender: RabbitGender.male,
        breed: 'Rex',
        color: 'Fawn',
        dateOfBirth: DateTime(2025, 11, 18),
        weight: 2.90,
        status: RabbitStatus.sick,
        photoUrl: 'assets/images/rabbit_rex.png',
        cageNumber: 'A-01',
        farmSection: 'Quarantine',
        source: 'Home Bred',
        notes: 'Under mild snuffles observation in recovery cage A-01.',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
      'demo_rt_008': RabbitModel(
        id: 'demo_rt_008',
        farmId: farmId,
        earTag: 'RT-008',
        name: 'Clover',
        gender: RabbitGender.female,
        breed: 'New Zealand White',
        color: 'White',
        dateOfBirth: DateTime(2026, 1, 10),
        weight: 3.10,
        status: RabbitStatus.sold,
        photoUrl: 'assets/images/rabbit_white.png',
        cageNumber: 'B-02',
        farmSection: 'Section B',
        source: 'Home Bred',
        notes: 'Sold to Highland Rabbitry as breeding stock.',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
    };

    for (final entry in rabbits.entries) {
      records[farmRef
          .collection(AppConstants.rabbitsCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 3. Cages (matches Assignment 2's 8 cages + keeps condo-a enriched)
    final cages = <String, CageModel>{
      'demo_cage_a03': CageModel(
        id: 'demo_cage_a03',
        farmId: farmId,
        name: 'Cage A-03',
        cageNumber: 'A-03',
        type: 'Outdoor Wooden Hutch',
        stories: 2,
        storyDescription:
            '2-Story hutch with upper nesting loft and ground ramp',
        dimensions: '140 x 65 x 100 cm',
        section: 'A',
        capacity: 2,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_hutch.jpg',
        assignedRabbits: ['Snowy (RT-001)'],
        notes: 'Nest box installed for upcoming kindling.',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
      'demo_cage_a05': CageModel(
        id: 'demo_cage_a05',
        farmId: farmId,
        name: 'Cage A-05',
        cageNumber: 'A-05',
        type: 'Indoor Condo Hutch',
        stories: 3,
        storyDescription:
            '3-Story luxury condo with wooden ramps and feeding tier',
        dimensions: '120 x 70 x 135 cm',
        section: 'A',
        capacity: 3,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_condo.jpg',
        assignedRabbits: ['Coco (RT-002)'],
        notes: 'Primary stud buck enclosure.',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now,
      ),
      'demo_cage_b01': CageModel(
        id: 'demo_cage_b01',
        farmId: farmId,
        name: 'Cage B-01',
        cageNumber: 'B-01',
        type: 'Outdoor Wooden Hutch',
        stories: 2,
        storyDescription:
            '2-Story outdoor wooden hutch with weatherproof green roof',
        dimensions: '140 x 65 x 100 cm',
        section: 'B',
        capacity: 2,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_hutch.jpg',
        assignedRabbits: ['Shadow (RT-003)'],
        createdAt: now.subtract(const Duration(days: 55)),
        updatedAt: now,
      ),
      'demo_cage_b04': CageModel(
        id: 'demo_cage_b04',
        farmId: farmId,
        name: 'Cage B-04',
        cageNumber: 'B-04',
        type: 'Indoor Condo Hutch',
        stories: 3,
        storyDescription:
            '3-Story indoor timber condo with soft bedding & exercise run',
        dimensions: '120 x 70 x 135 cm',
        section: 'B',
        capacity: 3,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_condo.jpg',
        assignedRabbits: ['Brownie (RT-004)'],
        createdAt: now.subtract(const Duration(days: 50)),
        updatedAt: now,
      ),
      'demo_cage_b07': CageModel(
        id: 'demo_cage_b07',
        farmId: farmId,
        name: 'Cage B-07',
        cageNumber: 'B-07',
        type: 'Outdoor Wooden Hutch',
        stories: 2,
        storyDescription:
            '2-Story breeding enclosure with private quiet partition',
        dimensions: '135 x 65 x 95 cm',
        section: 'B',
        capacity: 2,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_hutch.jpg',
        assignedRabbits: ['Pearl (RT-005)'],
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now,
      ),
      'demo_cage_a01': CageModel(
        id: 'demo_cage_a01',
        farmId: farmId,
        name: 'Cage A-01',
        cageNumber: 'A-01',
        type: 'Recovery Hutch',
        stories: 1,
        storyDescription: '1-Story ground-level observation & recovery cage',
        dimensions: '100 x 60 x 70 cm',
        section: 'Quarantine',
        capacity: 1,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_hutch.jpg',
        assignedRabbits: ['Rusty (RT-007)'],
        notes: 'Isolation unit for mild respiratory check.',
        createdAt: now.subtract(const Duration(days: 40)),
        updatedAt: now,
      ),
      'demo_cage_a02': CageModel(
        id: 'demo_cage_a02',
        farmId: farmId,
        name: 'Cage A-02',
        cageNumber: 'A-02',
        type: 'Indoor Condo Hutch',
        stories: 2,
        storyDescription:
            '2-Story double tier unit freshly cleaned and prepped',
        dimensions: '125 x 65 x 110 cm',
        section: 'A',
        capacity: 2,
        occupied: 1,
        status: 'Occupied',
        imagePath: 'assets/images/cage_condo.jpg',
        assignedRabbits: ['Oreo (RT-006)'],
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now,
      ),
      'demo_cage_b02': CageModel(
        id: 'demo_cage_b02',
        farmId: farmId,
        name: 'Cage B-02',
        cageNumber: 'B-02',
        type: 'Outdoor Wooden Hutch',
        stories: 2,
        storyDescription: '2-Story wooden hutch undergoing routine sanitation',
        dimensions: '140 x 65 x 100 cm',
        section: 'B',
        capacity: 2,
        occupied: 0,
        status: 'Cleaning',
        imagePath: 'assets/images/cage_hutch.jpg',
        assignedRabbits: [],
        notes: 'Sanitized after Clover transfer; ready tomorrow.',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
    };

    for (final entry in cages.entries) {
      records[farmRef.collection(AppConstants.cagesCollection).doc(entry.key)] =
          entry.value.toMap();
    }

    // 4. Breeding records
    final breedings = <String, BreedingModel>{
      'demo_breed_001': BreedingModel(
        id: 'demo_breed_001',
        farmId: farmId,
        buckId: 'demo_rt_002',
        buckTag: 'RT-002',
        doeId: 'demo_rt_001',
        doeTag: 'RT-001',
        breedingDate: now.subtract(const Duration(days: 24)),
        expectedKindlingDate: now.add(const Duration(days: 7)),
        status: BreedingStatus.active,
        numberOfAttempts: 2,
        breedingMethod: 'Natural',
        notes: 'Snowy × Coco confirmed pregnant on palpation.',
        createdAt: now.subtract(const Duration(days: 24)),
        updatedAt: now,
      ),
      'demo_breed_002': BreedingModel(
        id: 'demo_breed_002',
        farmId: farmId,
        buckId: 'demo_rt_003',
        buckTag: 'RT-003',
        doeId: 'demo_rt_005',
        doeTag: 'RT-005',
        breedingDate: now.subtract(const Duration(days: 15)),
        expectedKindlingDate: now.add(const Duration(days: 16)),
        status: BreedingStatus.active,
        numberOfAttempts: 1,
        breedingMethod: 'Controlled',
        notes: 'Pearl × Shadow — smooth pairing.',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
      'demo_breed_003': BreedingModel(
        id: 'demo_breed_003',
        farmId: farmId,
        buckId: 'demo_rt_002',
        buckTag: 'RT-002',
        doeId: 'demo_rt_004',
        doeTag: 'RT-004',
        breedingDate: now.subtract(const Duration(days: 65)),
        expectedKindlingDate: now.subtract(const Duration(days: 34)),
        actualKindlingDate: now.subtract(const Duration(days: 33)),
        status: BreedingStatus.successful,
        numberOfAttempts: 1,
        breedingMethod: 'Natural',
        notes: 'Healthy litter of 6 kits.',
        createdAt: now.subtract(const Duration(days: 65)),
        updatedAt: now.subtract(const Duration(days: 33)),
      ),
      'demo_breed_004': BreedingModel(
        id: 'demo_breed_004',
        farmId: farmId,
        buckId: 'demo_rt_003',
        buckTag: 'RT-003',
        doeId: 'demo_rt_001',
        doeTag: 'RT-001',
        breedingDate: now.subtract(const Duration(days: 105)),
        expectedKindlingDate: now.subtract(const Duration(days: 74)),
        actualKindlingDate: now.subtract(const Duration(days: 74)),
        status: BreedingStatus.successful,
        numberOfAttempts: 2,
        breedingMethod: 'Natural',
        notes: 'Strong first litter of 8 kits.',
        createdAt: now.subtract(const Duration(days: 105)),
        updatedAt: now.subtract(const Duration(days: 74)),
      ),
    };

    for (final entry in breedings.entries) {
      records[farmRef
          .collection(AppConstants.breedingCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 5. Kindling records
    final kindlings = <String, KindlingModel>{
      'demo_kind_001': KindlingModel(
        id: 'demo_kind_001',
        farmId: farmId,
        breedingId: 'demo_breed_003',
        doeId: 'demo_rt_004',
        doeTag: 'RT-004',
        buckId: 'demo_rt_002',
        buckTag: 'RT-002',
        kindlingDate: now.subtract(const Duration(days: 33)),
        expectedDate: now.subtract(const Duration(days: 34)),
        totalKits: 6,
        liveKits: 6,
        stillbornKits: 0,
        maleKits: 3,
        femaleKits: 3,
        nestCondition: 'Excellent',
        motherCondition: 'Good',
        notes: 'Brownie pulled plenty of fur; all 6 kits thriving.',
        createdAt: now.subtract(const Duration(days: 33)),
        updatedAt: now,
      ),
      'demo_kind_002': KindlingModel(
        id: 'demo_kind_002',
        farmId: farmId,
        breedingId: 'demo_breed_004',
        doeId: 'demo_rt_001',
        doeTag: 'RT-001',
        buckId: 'demo_rt_003',
        buckTag: 'RT-003',
        kindlingDate: now.subtract(const Duration(days: 74)),
        expectedDate: now.subtract(const Duration(days: 74)),
        totalKits: 8,
        liveKits: 7,
        stillbornKits: 1,
        maleKits: 4,
        femaleKits: 3,
        nestCondition: 'Good',
        motherCondition: 'Excellent',
        notes: '7 kits weaned cleanly at 6 weeks.',
        createdAt: now.subtract(const Duration(days: 74)),
        updatedAt: now,
      ),
    };

    for (final entry in kindlings.entries) {
      records[farmRef
          .collection(AppConstants.kindlingsCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 6. Health records
    final healthRecords = <String, HealthRecordModel>{
      'demo_health_001': HealthRecordModel(
        id: 'demo_health_001',
        farmId: farmId,
        rabbitId: 'demo_rt_007',
        rabbitTag: 'RT-007',
        date: now.subtract(const Duration(days: 2)),
        symptoms: 'Sneezing, Runny nose',
        diagnosis: 'Mild upper respiratory irritation',
        treatment: 'Isolated in Cage A-01 + antibiotic drops',
        medicine: 'Enrofloxacin Oral',
        dosage: '0.3 ml twice daily',
        veterinarian: 'Dr. Kamran Tariq',
        treatmentStartDate: now.subtract(const Duration(days: 2)),
        status: HealthStatus.underTreatment,
        cost: 1200,
        notes: 'Appetite improving; monitor breathing for 5 days.',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      'demo_health_002': HealthRecordModel(
        id: 'demo_health_002',
        farmId: farmId,
        rabbitId: 'demo_rt_002',
        rabbitTag: 'RT-002',
        date: now.subtract(const Duration(days: 18)),
        symptoms: 'None (Routine Checkup)',
        diagnosis: 'Healthy weight & clear eyes',
        treatment: 'Nail trim & vitamin supplement',
        medicine: 'Multi-Vitamin Drops',
        veterinarian: 'Dr. Kamran Tariq',
        status: HealthStatus.healthy,
        cost: 500,
        notes: 'Passed pre-breeding checkup.',
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now,
      ),
      'demo_health_003': HealthRecordModel(
        id: 'demo_health_003',
        farmId: farmId,
        rabbitId: 'demo_rt_004',
        rabbitTag: 'RT-004',
        date: now.subtract(const Duration(days: 38)),
        symptoms: 'Mild ear scratching',
        diagnosis: 'Early ear mite prevention',
        treatment: 'Topical ivermectin drop',
        medicine: 'Ivermectin 1%',
        dosage: '0.1 ml single dose',
        veterinarian: 'Dr. Kamran Tariq',
        status: HealthStatus.recovered,
        cost: 650,
        notes: 'Completely cleared after 7 days.',
        createdAt: now.subtract(const Duration(days: 38)),
        updatedAt: now,
      ),
    };

    for (final entry in healthRecords.entries) {
      records[farmRef
          .collection(AppConstants.healthRecordsCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 7. Vaccinations (3 upcoming in next 7 days + 3 completed!)
    final vaccinations = <String, VaccinationModel>{
      'demo_vac_001': VaccinationModel(
        id: 'demo_vac_001',
        farmId: farmId,
        rabbitId: 'demo_rt_001',
        rabbitTag: 'RT-001',
        vaccineName: 'RHDV2 Booster',
        dateAdministered: now.subtract(const Duration(days: 175)),
        nextVaccinationDate: now.add(const Duration(days: 2)),
        dose: '0.5 ml SC',
        veterinarian: 'Dr. Kamran Tariq',
        batchNumber: 'RHD-2026-A1',
        cost: 600,
        notes: 'Scheduled booster for Snowy (RT-001)',
        createdAt: now.subtract(const Duration(days: 175)),
        updatedAt: now,
      ),
      'demo_vac_002': VaccinationModel(
        id: 'demo_vac_002',
        farmId: farmId,
        rabbitId: 'demo_rt_003',
        rabbitTag: 'RT-003',
        vaccineName: 'Myxomatosis Vaccine',
        dateAdministered: now.subtract(const Duration(days: 170)),
        nextVaccinationDate: now.add(const Duration(days: 4)),
        dose: '0.5 ml SC',
        veterinarian: 'Dr. Kamran Tariq',
        batchNumber: 'MYX-2026-B4',
        cost: 550,
        notes: 'Upcoming seasonal booster for Shadow (RT-003)',
        createdAt: now.subtract(const Duration(days: 170)),
        updatedAt: now,
      ),
      'demo_vac_003': VaccinationModel(
        id: 'demo_vac_003',
        farmId: farmId,
        rabbitId: 'demo_rt_004',
        rabbitTag: 'RT-004',
        vaccineName: 'RHDV Booster',
        dateAdministered: now.subtract(const Duration(days: 165)),
        nextVaccinationDate: now.add(const Duration(days: 6)),
        dose: '0.5 ml SC',
        veterinarian: 'Dr. Kamran Tariq',
        batchNumber: 'RHD-2026-A9',
        cost: 600,
        notes: 'Due this week for Brownie (RT-004)',
        createdAt: now.subtract(const Duration(days: 165)),
        updatedAt: now,
      ),
      'demo_vac_004': VaccinationModel(
        id: 'demo_vac_004',
        farmId: farmId,
        rabbitId: 'demo_rt_002',
        rabbitTag: 'RT-002',
        vaccineName: 'Myxomatosis Vaccine',
        dateAdministered: now.subtract(const Duration(days: 20)),
        nextVaccinationDate: now.add(const Duration(days: 160)),
        dose: '0.5 ml SC',
        veterinarian: 'Dr. Kamran Tariq',
        batchNumber: 'MYX-2026-C2',
        cost: 550,
        notes: '[COMPLETED] Administered smoothly to Coco (RT-002)',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      'demo_vac_005': VaccinationModel(
        id: 'demo_vac_005',
        farmId: farmId,
        rabbitId: 'demo_rt_005',
        rabbitTag: 'RT-005',
        vaccineName: 'Primary RHDV',
        dateAdministered: now.subtract(const Duration(days: 35)),
        nextVaccinationDate: now.add(const Duration(days: 145)),
        dose: '0.5 ml SC',
        veterinarian: 'Dr. Kamran Tariq',
        batchNumber: 'RHD-2026-C8',
        cost: 600,
        notes: '[COMPLETED] Completed primary dose for Pearl (RT-005)',
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now,
      ),
    };

    for (final entry in vaccinations.entries) {
      records[farmRef
          .collection(AppConstants.vaccinationsCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 8. Feeding logs
    final feedings = <String, FeedingModel>{
      'demo_feed_001': FeedingModel(
        id: 'demo_feed_001',
        farmId: farmId,
        feedType: FeedType.pellets,
        feedName: 'High-Protein Grower Pellets',
        quantity: 6.5,
        unit: 'kg',
        costPerUnit: 180,
        totalCost: 1170,
        feedingDate: now.subtract(const Duration(days: 1)),
        numberOfRabbits: 7,
        group: 'All Active Herd',
        notes: 'Morning & evening ration',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
      'demo_feed_002': FeedingModel(
        id: 'demo_feed_002',
        farmId: farmId,
        feedType: FeedType.hay,
        feedName: 'Fresh Timothy & Lucerne Hay',
        quantity: 10.0,
        unit: 'kg',
        costPerUnit: 95,
        totalCost: 950,
        feedingDate: now.subtract(const Duration(days: 2)),
        numberOfRabbits: 7,
        group: 'Section A & B',
        notes: 'Unlimited roughage racks refilled',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      'demo_feed_003': FeedingModel(
        id: 'demo_feed_003',
        farmId: farmId,
        feedType: FeedType.greens,
        feedName: 'Fresh Coriander, Spinach & Carrot Tops',
        quantity: 3.0,
        unit: 'kg',
        costPerUnit: 120,
        totalCost: 360,
        feedingDate: now.subtract(const Duration(days: 4)),
        numberOfRabbits: 7,
        group: 'Pregnant Does & Bucks',
        notes: 'Washed & air-dried greens',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),
      'demo_feed_004': FeedingModel(
        id: 'demo_feed_004',
        farmId: farmId,
        feedType: FeedType.supplements,
        feedName: 'Electrolyte & Calcium Tonic',
        quantity: 0.5,
        unit: 'kg',
        costPerUnit: 900,
        totalCost: 450,
        feedingDate: now.subtract(const Duration(days: 6)),
        numberOfRabbits: 2,
        group: 'Expecting Does (RT-001, RT-005)',
        notes: 'Mixed in clean drinking water',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now,
      ),
    };

    for (final entry in feedings.entries) {
      records[farmRef
          .collection(AppConstants.feedingCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 9. Expenses (this month & last month for rich reports)
    final expenses = <String, ExpenseModel>{
      'demo_exp_001': ExpenseModel(
        id: 'demo_exp_001',
        farmId: farmId,
        date: now.subtract(const Duration(days: 2)),
        category: ExpenseCategory.feed,
        description: '50kg Rabbit Pellet Bags (2x)',
        amount: 8400,
        paymentMethod: 'Cash',
        notes: 'Abbottabad Feed Mill',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ),
      'demo_exp_002': ExpenseModel(
        id: 'demo_exp_002',
        farmId: farmId,
        date: now.subtract(const Duration(days: 5)),
        category: ExpenseCategory.medicine,
        description: 'Vet visit, antibiotics & vitamin vials',
        amount: 2350,
        paymentMethod: 'Mobile Money',
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now,
      ),
      'demo_exp_003': ExpenseModel(
        id: 'demo_exp_003',
        farmId: farmId,
        date: now.subtract(const Duration(days: 9)),
        category: ExpenseCategory.vaccination,
        description: 'RHDV2 & Myxomatosis vaccine batch',
        amount: 3200,
        paymentMethod: 'Cash',
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now,
      ),
      'demo_exp_004': ExpenseModel(
        id: 'demo_exp_004',
        farmId: farmId,
        date: now.subtract(const Duration(days: 12)),
        category: ExpenseCategory.electricity,
        description: 'Farm ventilation & lighting bill',
        amount: 2800,
        paymentMethod: 'Bank Transfer',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now,
      ),
      'demo_exp_005': ExpenseModel(
        id: 'demo_exp_005',
        farmId: farmId,
        date: now.subtract(const Duration(days: 35)),
        category: ExpenseCategory.cages,
        description: 'Timber & wire mesh hutch repairs',
        amount: 6500,
        paymentMethod: 'Cash',
        createdAt: now.subtract(const Duration(days: 35)),
        updatedAt: now,
      ),
      'demo_exp_006': ExpenseModel(
        id: 'demo_exp_006',
        farmId: farmId,
        date: now.subtract(const Duration(days: 40)),
        category: ExpenseCategory.feed,
        description: 'Baled Timothy Hay (120kg)',
        amount: 7200,
        paymentMethod: 'Cash',
        createdAt: now.subtract(const Duration(days: 40)),
        updatedAt: now,
      ),
    };

    for (final entry in expenses.entries) {
      records[farmRef
          .collection(AppConstants.expensesCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 10. Inventory (with 2 low-stock items to activate dashboard alert)
    final inventory = <String, InventoryItemModel>{
      'demo_inv_001': InventoryItemModel(
        id: 'demo_inv_001',
        farmId: farmId,
        name: 'Grower Rabbit Pellets',
        category: InventoryCategory.feed,
        quantity: 68,
        unit: 'kg',
        purchasePrice: 180,
        supplier: 'Abbottabad Agro Feeds',
        purchaseDate: now.subtract(const Duration(days: 4)),
        minimumStockLevel: 25,
        location: 'Dry Store Room',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),
      'demo_inv_002': InventoryItemModel(
        id: 'demo_inv_002',
        farmId: farmId,
        name: 'Timothy Hay Bales',
        category: InventoryCategory.feed,
        quantity: 14,
        unit: 'kg',
        purchasePrice: 95,
        supplier: 'Hazara Forage Co.',
        purchaseDate: now.subtract(const Duration(days: 15)),
        minimumStockLevel: 20, // Low stock!
        location: 'Hay Loft',
        notes: 'Reorder before weekend',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
      'demo_inv_003': InventoryItemModel(
        id: 'demo_inv_003',
        farmId: farmId,
        name: 'RHDV2 Vaccine Vials',
        category: InventoryCategory.vaccines,
        quantity: 4,
        unit: 'vials',
        purchasePrice: 600,
        supplier: 'VetCare Supply',
        purchaseDate: now.subtract(const Duration(days: 10)),
        expiryDate: now.add(const Duration(days: 22)), // Expiring soon!
        minimumStockLevel: 5, // Low stock!
        location: 'Cold Fridge',
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
      ),
      'demo_inv_004': InventoryItemModel(
        id: 'demo_inv_004',
        farmId: farmId,
        name: 'Sipper Water Bottles (500ml)',
        category: InventoryCategory.waterBottles,
        quantity: 16,
        unit: 'pieces',
        purchasePrice: 320,
        supplier: 'FarmTech PK',
        minimumStockLevel: 4,
        location: 'Equipment Shelf',
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
      ),
      'demo_inv_005': InventoryItemModel(
        id: 'demo_inv_005',
        farmId: farmId,
        name: 'Pine Nest Boxes',
        category: InventoryCategory.nestBoxes,
        quantity: 5,
        unit: 'pieces',
        purchasePrice: 1100,
        supplier: 'Local Carpenter',
        minimumStockLevel: 2,
        location: 'Section A Rack',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      'demo_inv_006': InventoryItemModel(
        id: 'demo_inv_006',
        farmId: farmId,
        name: 'Cage Disinfectant Spray',
        category: InventoryCategory.cleaningSupplies,
        quantity: 3.5,
        unit: 'L',
        purchasePrice: 750,
        supplier: 'VetCare Supply',
        minimumStockLevel: 1.5,
        location: 'Utility Cabinet',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now,
      ),
    };

    for (final entry in inventory.entries) {
      records[farmRef
          .collection(AppConstants.inventoryCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // 11. Sales (healthy positive profit across this month & last month)
    final sales = <String, SaleModel>{
      'demo_sale_001': SaleModel(
        id: 'demo_sale_001',
        farmId: farmId,
        rabbitId: 'demo_rt_008',
        rabbitTag: 'RT-008',
        rabbitIds: ['demo_rt_008'],
        rabbitTags: ['RT-008'],
        customerName: 'Usman Qureshi',
        customerPhone: '+92 300 8412290',
        saleDate: now.subtract(const Duration(days: 3)),
        weight: 3.1,
        pricePerKg: 2600,
        totalPrice: 8060,
        saleType: SaleType.breeding,
        paymentMethod: PaymentMethod.bankTransfer,
        paymentStatus: PaymentStatus.paid,
        notes: 'Delivered to Mansehra Breeding Center.',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
      ),
      'demo_sale_002': SaleModel(
        id: 'demo_sale_002',
        farmId: farmId,
        rabbitIds: [],
        rabbitTags: ['Litter-B04-1', 'Litter-B04-2', 'Litter-B04-3'],
        customerName: 'Bilal Ahmad',
        customerPhone: '+92 333 9120045',
        saleDate: now.subtract(const Duration(days: 7)),
        totalPrice: 12600,
        saleType: SaleType.kits,
        paymentMethod: PaymentMethod.cash,
        paymentStatus: PaymentStatus.paid,
        notes: '3 weaned Holland Lop × Dutch kits @ PKR 4,200 each.',
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now,
      ),
      'demo_sale_003': SaleModel(
        id: 'demo_sale_003',
        farmId: farmId,
        rabbitIds: [],
        rabbitTags: ['Batch-Meat-02'],
        customerName: 'Green Crest Kitchen',
        customerPhone: '+92 345 6011900',
        saleDate: now.subtract(const Duration(days: 11)),
        weight: 9.5,
        pricePerKg: 1450,
        totalPrice: 13775,
        saleType: SaleType.meat,
        paymentMethod: PaymentMethod.mobileMoney,
        paymentStatus: PaymentStatus.pending,
        notes: 'Invoice due on Friday.',
        createdAt: now.subtract(const Duration(days: 11)),
        updatedAt: now,
      ),
      'demo_sale_004': SaleModel(
        id: 'demo_sale_004',
        farmId: farmId,
        rabbitIds: [],
        rabbitTags: [
          'Litter-A03-1',
          'Litter-A03-2',
          'Litter-A03-3',
          'Litter-A03-4',
        ],
        customerName: 'Tariq Mehmood',
        customerPhone: '+92 321 4458821',
        saleDate: now.subtract(const Duration(days: 34)),
        totalPrice: 19200,
        saleType: SaleType.bulk,
        paymentMethod: PaymentMethod.cash,
        paymentStatus: PaymentStatus.paid,
        notes: '4 young New Zealand White × Rex growers.',
        createdAt: now.subtract(const Duration(days: 34)),
        updatedAt: now.subtract(const Duration(days: 34)),
      ),
    };

    for (final entry in sales.entries) {
      records[farmRef.collection(AppConstants.salesCollection).doc(entry.key)] =
          entry.value.toMap();
    }

    // 12. Notifications
    final notifications = <String, NotificationModel>{
      'demo_notif_001': NotificationModel(
        id: 'demo_notif_001',
        farmId: farmId,
        title: 'Vaccination Due in 2 Days',
        body:
            'Snowy (RT-001) is due for RHDV2 Booster. Prepare cold-chain vial.',
        type: NotificationType.vaccination,
        referenceId: 'demo_vac_001',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      'demo_notif_002': NotificationModel(
        id: 'demo_notif_002',
        farmId: farmId,
        title: 'Expected Kindling Soon',
        body: 'Snowy (RT-001) × Coco (RT-002) expected kindling in 7 days.',
        type: NotificationType.kindling,
        referenceId: 'demo_breed_001',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      'demo_notif_003': NotificationModel(
        id: 'demo_notif_003',
        farmId: farmId,
        title: 'Low Inventory Alert',
        body: 'Timothy Hay Bales (14 kg) and RHDV2 Vaccine Vials (4 vials) are below minimum level.',
        type: NotificationType.lowInventory,
        referenceId: 'demo_inv_002',
        isRead: false,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      'demo_notif_004': NotificationModel(
        id: 'demo_notif_004',
        farmId: farmId,
        title: 'Health Check Follow-up',
        body: 'Rusty (RT-007) antibiotic treatment day 3 — verify appetite & nasal clarity.',
        type: NotificationType.healthFollowup,
        referenceId: 'demo_health_001',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 12)),
      ),
      'demo_notif_005': NotificationModel(
        id: 'demo_notif_005',
        farmId: farmId,
        title: 'Sale Recorded — PKR 8,060',
        body: 'Clover (RT-008) sold to Usman Qureshi (Paid via Bank Transfer).',
        type: NotificationType.sale,
        referenceId: 'demo_sale_001',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    };

    for (final entry in notifications.entries) {
      records[farmRef
          .collection(AppConstants.notificationsCollection)
          .doc(entry.key)] = entry.value
          .toMap();
    }

    // Each group is committed independently. Existing records are left intact,
    // including changes made since the first sample load.
    var created = 0;
    final entries = records.entries.toList();
    for (var start = 0; start < entries.length; start += 10) {
      final end = start + 10 < entries.length ? start + 10 : entries.length;
      final group = entries.sublist(start, end);
      created += await _db.runTransaction<int>((transaction) async {
        final snapshots = await Future.wait(
          group.map((entry) => transaction.get(entry.key)),
        );
        var added = 0;
        for (var i = 0; i < group.length; i++) {
          if (snapshots[i].exists) continue;
          transaction.set(group[i].key, group[i].value);
          added++;
        }
        return added;
      });
    }
    await farmRef.set({
      'seededDemoAt': Timestamp.fromDate(now),
    }, SetOptions(merge: true));
    return created;
  }
}
