import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_application_1/features/diet/recognition/dish_classifier.dart';
import 'package:flutter_application_1/features/diet/recognition/dish_names_zh.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<String> modelLabels = parseLabels(File('assets/models/food_v1_labels.txt').readAsStringSync());

  group('標籤檔', () {
    test('2,024 個，第 0 個是背景', () {
      expect(modelLabels.length, 2024);
      expect(modelLabels.first, '__background__');
      expect(modelLabels[1], 'Chaudin');
    });

    test('Windows 換行 (\\r\\n) 和檔尾換行都不影響', () {
      expect(parseLabels('__background__\r\nWhite rice\r\n'), <String>['__background__', 'White rice']);
    });

    test('中文對照表的英文，每個都要在模型標籤裡(打錯字就永遠對不到)', () {
      final Set<String> all = modelLabels.toSet();
      final List<String> missing = <String>[];
      for (final String english in kDishChineseNames.keys) {
        if (!all.contains(english)) {
          missing.add(english);
        }
      }
      expect(missing, isEmpty);
    });
  });

  group('rankDishes 挑前幾名', () {
    // 假的小模型：背景 + 4 道菜
    const List<String> labels = <String>['__background__', 'Fried rice', 'Yangzhou fried rice', 'Bento', 'Pilaf'];

    test('同一個中文名的分數加起來，由高到低排', () {
      final List<DishGuess> guesses = rankDishes(<double>[0.0, 0.3, 0.2, 0.4, 0.1], labels);
      expect(guesses.map((DishGuess g) => g.name).toList(), <String>['炒飯', '便當', 'Pilaf']);
      expect(guesses.first.confidence, closeTo(0.5, 1e-9));
    });

    test('沒有中文對照的顯示英文、不能搜尋', () {
      final List<DishGuess> guesses = rankDishes(<double>[0.0, 0.0, 0.0, 0.1, 0.9], labels);
      expect(guesses.first.name, 'Pilaf');
      expect(guesses.first.searchable, isFalse);
      expect(guesses[1].searchable, isTrue);
    });

    test('背景分數最高 → 看不出來，回傳空的', () {
      expect(rankDishes(<double>[0.7, 0.1, 0.1, 0.05, 0.05], labels), isEmpty);
    });

    test('太低的分數不顯示、最多 maxResults 個', () {
      final List<DishGuess> guesses = rankDishes(<double>[0.0, 0.6, 0.0, 0.36, 0.04], labels, maxResults: 1);
      expect(guesses.length, 1);
      expect(rankDishes(<double>[0.0, 0.6, 0.0, 0.36, 0.04], labels).length, 2); // Pilaf 4% < 5%
    });
  });

  group('prepareDishInput 照片前處理', () {
    test('從中間裁正方形、縮成 size×size、只留 RGB', () {
      // 300×100：左紅、中綠、右藍。從中間裁正方形應該只剩綠色
      final img.Image source = img.Image(width: 300, height: 100);
      for (int y = 0; y < 100; y++) {
        for (int x = 0; x < 300; x++) {
          if (x < 100) {
            source.setPixelRgb(x, y, 255, 0, 0);
          } else if (x < 200) {
            source.setPixelRgb(x, y, 0, 255, 0);
          } else {
            source.setPixelRgb(x, y, 0, 0, 255);
          }
        }
      }
      final Uint8List input = prepareDishInput(img.encodePng(source), 192);

      expect(input.length, 192 * 192 * 3);
      for (int i = 0; i < input.length; i += 3) {
        expect(<int>[input[i], input[i + 1], input[i + 2]], <int>[0, 255, 0]);
      }
    });

    test('有透明度的 PNG 也轉成 3 個顏色', () {
      final img.Image rgba = img.Image(width: 50, height: 50, numChannels: 4);
      img.fill(rgba, color: img.ColorRgba8(10, 20, 30, 128));
      final Uint8List input = prepareDishInput(img.encodePng(rgba), 192);
      expect(input.length, 192 * 192 * 3);
    });

    test('不是圖片 → FormatException', () {
      expect(() => prepareDishInput(Uint8List.fromList(<int>[1, 2, 3, 4]), 192), throwsFormatException);
    });
  });

  test('真的載入模型跑一次(檢查 assets 和原生函式庫有接好)', () async {
    final DishClassifier classifier = await DishClassifier.shared();
    final img.Image gray = img.Image(width: 400, height: 300);
    img.fill(gray, color: img.ColorRgb8(128, 128, 128));

    final List<DishGuess> guesses = await classifier.classify(img.encodeJpg(gray));

    expect(guesses.length, lessThanOrEqualTo(3));
    for (final DishGuess guess in guesses) {
      expect(guess.confidence, inInclusiveRange(0.05, 1.0));
    }
    expect(identical(await DishClassifier.shared(), classifier), isTrue); // 第二次不會重新載入
  });
}
