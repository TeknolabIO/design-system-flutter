import 'package:ds_mix/ds_mix.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mix tier exports the shared catalog', () {
    expect(DsVisualLook.mix, DsVisualLook.mix);
    expect(const DsStatusChip(label: 'Ready'), isA<DsStatusChip>());
  });
}
