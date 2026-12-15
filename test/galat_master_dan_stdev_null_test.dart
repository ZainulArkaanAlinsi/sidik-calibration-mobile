import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/calibration_detail.dart';

Map<String, dynamic> _titik({
  Object? uc,
  Object? k,
  Object? stdev,
  List<Map<String, dynamic>> komponen = const [],
}) => {
  'titik_ke': 1,
  'titik_ukur': 4.01,
  'rata_rata': 4.02,
  'ketidakpastian_diperluas': 0.05,
  'ketidakpastian_gabungan': uc,
  'faktor_cakupan_k': k,
  'standar_deviasi': stdev,
  'type_b_components': komponen,
};

void main() {
  MeasurementResult t(Map<String, dynamic> j) => MeasurementResult.fromJson(j);

  test('uc/k null tanpa penanda server = galat master (pola Timer #REF!)', () {
    expect(t(_titik()).adaGalatMaster, isTrue);
  });

  test('uc/k null dengan penanda ada_di_master:false = bukan galat', () {
    final x = t(
      _titik(
        komponen: [
          {
            'sumber': 'mesin',
            'k_ada_di_master': false,
            'uc_ada_di_master': false,
          },
        ],
      ),
    );
    expect(x.adaGalatMaster, isFalse);
    expect(x.ketidakpastianGabungan, isNull);
  });

  test('hanya k yang ditandai tak ada: uc null tetap galat', () {
    final x = t(
      _titik(
        komponen: [
          {'sumber': 'mesin', 'k_ada_di_master': false},
        ],
      ),
    );
    expect(x.adaGalatMaster, isTrue);
  });

  test('U95 null tetap galat master walau penanda ada', () {
    final j = _titik(
      uc: 0.1,
      k: 2.0,
      komponen: [
        {'sumber': 'mesin', 'k_ada_di_master': false},
      ],
    )..['ketidakpastian_diperluas'] = null;
    expect(t(j).adaGalatMaster, isTrue);
  });

  test('standar_deviasi null tetap null, bukan 0; maxStdev mengabaikannya', () {
    expect(t(_titik(stdev: null)).standarDeviasi, isNull);
    expect(t(_titik(stdev: 0.3)).standarDeviasi, 0.3);
  });
}
