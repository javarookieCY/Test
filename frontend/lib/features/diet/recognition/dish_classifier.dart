import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

import 'dish_names_zh.dart';

/// 一個辨識結果
class DishGuess {
  const DishGuess({required this.name, required this.confidence, required this.searchable});

  /// 有中文對照就是中文，沒有就是模型的英文菜名
  final String name;

  /// 模型有多確定，0 ~ 1
  final double confidence;

  /// true = 有中文對照，可以拿去搜尋 food_ref
  final bool searchable;
}

/// 在手機上辨識照片裡是哪一道菜(不用網路、不用後端)。
///
/// 模型：Google AIY vision classifier food_V1
/// (https://tfhub.dev/google/lite-model/aiy/vision/classifier/food_V1/1)
/// - MobileNet V1，輸入 192×192 的 RGB 照片，輸出 2,024 個分數：
///   第 0 個是「背景(不是食物)」，其餘是 2,023 道菜。
/// - 一張照片只給一個答案(整張照片最像哪道菜)，不會分出好幾樣、也不估克數。
/// - 授權條款請到 Kaggle 的模型頁確認後再正式上架。
class DishClassifier {
  DishClassifier._(this._interpreter, this._labels, this._inputSize);

  static const String modelAsset = 'assets/models/food_v1.tflite';
  static const String labelsAsset = 'assets/models/food_v1_labels.txt';

  final Interpreter _interpreter;
  final List<String> _labels;
  final int _inputSize;

  static Future<DishClassifier>? _shared;

  /// 模型有 21 MB，第一次用到才載入，之後整個 App 共用同一個。
  /// 載入失敗會清掉，下次呼叫再試一次。
  static Future<DishClassifier> shared() {
    return _shared ??= _load().catchError((Object error, StackTrace stackTrace) {
      _shared = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  static Future<DishClassifier> _load() async {
    final Interpreter interpreter = await Interpreter.fromAsset(modelAsset);
    final List<String> labels = parseLabels(await rootBundle.loadString(labelsAsset));

    final Tensor input = interpreter.getInputTensor(0);
    final Tensor output = interpreter.getOutputTensor(0);
    // 這支模型輸入輸出都是 uint8；換成別的模型要改前處理，這裡先擋下來
    if (input.type != TensorType.uint8 || output.type != TensorType.uint8) {
      interpreter.close();
      throw StateError('模型格式不符：輸入 ${input.type}、輸出 ${output.type}');
    }
    if (labels.length != output.shape.last) {
      interpreter.close();
      throw StateError('標籤有 ${labels.length} 個，模型輸出 ${output.shape.last} 個，對不起來');
    }
    return DishClassifier._(interpreter, labels, input.shape[1]); // shape = [1, 192, 192, 3]
  }

  /// 辨識一張照片(jpg / png…的原始檔案內容)，回傳最可能的幾道菜，最像的排前面。
  /// 回傳空的 = 看不出是哪道菜。
  Future<List<DishGuess>> classify(Uint8List imageBytes, {int maxResults = 3}) async {
    final Uint8List input = await _prepareInBackground(imageBytes, _inputSize);

    final Tensor outputTensor = _interpreter.getOutputTensor(0);
    final Uint8List output = Uint8List(outputTensor.numBytes());
    _interpreter.run(input, output);

    // 輸出是 0~255 的整數，換回 0~1 的分數：(值 - zeroPoint) × scale
    final QuantizationParams params = outputTensor.params;
    final List<double> scores = <double>[];
    for (final int value in output) {
      scores.add((value - params.zeroPoint) * params.scale);
    }
    return rankDishes(scores, _labels, maxResults: maxResults);
  }

  /// 解碼、裁切、縮圖比較花時間(大照片要零點幾秒)，丟到另一個 isolate 做，畫面才不會卡。
  /// 寫成 static：closure 不會帶到 this(Interpreter 不能傳到別的 isolate)。
  static Future<Uint8List> _prepareInBackground(Uint8List imageBytes, int size) {
    return Isolate.run(() {
      return prepareDishInput(imageBytes, size);
    });
  }
}

/// 把標籤檔拆成一行一個；行的順序就是模型輸出的順序，所以中間不能刪行
List<String> parseLabels(String text) {
  final List<String> labels = <String>[];
  for (final String line in text.split('\n')) {
    labels.add(line.trim());
  }
  while (labels.isNotEmpty && labels.last.isEmpty) {
    labels.removeLast(); // 檔案最後的換行
  }
  return labels;
}

/// 把照片轉成模型要的格式：
/// 依照 EXIF 轉正 → 從中間裁成正方形 → 縮成 size×size → 每個像素 R、G、B 三個 0~255 的數字。
/// 讀不出圖片會丟 FormatException。
Uint8List prepareDishInput(Uint8List imageBytes, int size) {
  final img.Image? decoded = img.decodeImage(imageBytes);
  if (decoded == null) {
    throw const FormatException('讀不出這張圖片');
  }
  final img.Image upright = img.bakeOrientation(decoded);

  // 先裁再縮：一起做的 copyResizeCropSquare 在裁切邊緣會混到裁掉的顏色
  final int side = math.min(upright.width, upright.height);
  final img.Image square = img.copyCrop(
    upright,
    x: (upright.width - side) ~/ 2,
    y: (upright.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final img.Image resized = img.copyResize(
    square,
    width: size,
    height: size,
    interpolation: img.Interpolation.average,
  );

  // 16 位元的 PNG、灰階、有透明度的圖，一律轉成 8 位元 RGB
  final img.Image rgb = resized.convert(format: img.Format.uint8, numChannels: 3);
  return rgb.getBytes(order: img.ChannelOrder.rgb);
}

/// 從模型的分數挑出前幾名。
/// [scores] 第 0 個是背景，其餘跟 [labels] 一一對應。
/// 對到同一個中文名的分數會加起來；低於 [minConfidence] 的不顯示。
/// 背景分數比最像的菜還高，就當作看不出來，回傳空的。
List<DishGuess> rankDishes(
  List<double> scores,
  List<String> labels, {
  int maxResults = 3,
  double minConfidence = 0.05,
}) {
  final Map<String, double> scoreByName = <String, double>{};
  final Set<String> searchableNames = <String>{};
  for (int i = 1; i < scores.length; i++) {
    final String? chinese = kDishChineseNames[labels[i]];
    final String name = chinese ?? labels[i];
    scoreByName[name] = (scoreByName[name] ?? 0) + scores[i];
    if (chinese != null) {
      searchableNames.add(name);
    }
  }

  final List<MapEntry<String, double>> ranked = scoreByName.entries.toList();
  ranked.sort((MapEntry<String, double> a, MapEntry<String, double> b) {
    return b.value.compareTo(a.value);
  });
  if (ranked.isEmpty || scores[0] >= ranked.first.value) {
    return <DishGuess>[];
  }

  final List<DishGuess> guesses = <DishGuess>[];
  for (final MapEntry<String, double> entry in ranked.take(maxResults)) {
    if (entry.value < minConfidence) {
      break;
    }
    guesses.add(
      DishGuess(name: entry.key, confidence: entry.value, searchable: searchableNames.contains(entry.key)),
    );
  }
  return guesses;
}
