import 'package:ds_material/ds_material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('material tier exports the shared catalog', () {
    expect(DsVisualLook.material, DsVisualLook.material);
    expect(const DsStatusChip(label: 'Ready'), isA<DsStatusChip>());
  });
}
