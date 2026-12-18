import 'package:flutter_test/flutter_test.dart';
import 'package:rabbit_track/models/cage_model.dart';

void main() {
  test('housing records accept blank and numeric string fields', () {
    final cage = CageModel.fromMap({
      'type': 'Indoor Condo Hutch',
      'capacity': '',
      'stories': '3',
      'occupied': '1',
      'assignedRabbits': ['Snowy', null],
    }, 'condo-a');
    expect(cage.capacity, 2);
    expect(cage.stories, 3);
    expect(cage.occupied, 1);
    expect(cage.assignedRabbits, ['Snowy']);
  });

  test('housing records retain numeric values and handle missing fields', () {
    final cage = CageModel.fromMap({'capacity': 4, 'occupied': 2}, 'hutch-a');
    expect(cage.capacity, 4);
    expect(cage.occupied, 2);
    expect(cage.stories, 2);
  });
}
