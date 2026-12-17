// 照片辨識的檢查頁：確認 flutter_litert 套件和食物模型能不能正常運作。
// 跟 App 本身分開，不會動到資料庫。單獨執行：
//
//   flutter run -t lib/dish_model_check.dart -d windows
//   (或接上手機，把 -d windows 拿掉)
//
// 打開後會自動跑 4 項檢查，全部通過再用「從相簿選照片」實際辨識。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'features/diet/recognition/dish_classifier.dart';

void main() {
  runApp(const DishModelCheckApp());
}

class DishModelCheckApp extends StatelessWidget {
  const DishModelCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '照片辨識檢查',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: _CheckColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: _CheckColors.accent, surface: _CheckColors.surface),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: _CheckColors.background,
          foregroundColor: _CheckColors.textPrimary,
        ),
      ),
      home: const DishModelCheckPage(),
    );
  }
}

abstract final class _CheckColors {
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF1D4ED8);
  static const Color pass = Color(0xFF047857);
  static const Color fail = Color(0xFFB91C1C);
}

const List<FontFeature> _tabular = <FontFeature>[FontFeature.tabularFigures()];

enum CheckState { waiting, running, passed, failed }

/// 一項檢查的狀態
class CheckItem {
  CheckItem(this.title);

  final String title;
  CheckState state = CheckState.waiting;
  String detail = '';
}

class DishModelCheckPage extends StatefulWidget {
  const DishModelCheckPage({super.key});

  @override
  State<DishModelCheckPage> createState() {
    return _DishModelCheckPageState();
  }
}

class _DishModelCheckPageState extends State<DishModelCheckPage> {
  final CheckItem _runtimeCheck = CheckItem('1. 載入 LiteRT 執行環境(原生函式庫)');
  final CheckItem _modelCheck = CheckItem('2. 讀取模型檔');
  final CheckItem _labelCheck = CheckItem('3. 讀取標籤檔');
  final CheckItem _inferenceCheck = CheckItem('4. 試跑一次辨識');

  final ImagePicker _picker = ImagePicker();
  DishClassifier? _classifier; // 4 項都通過才有值
  bool _classifying = false;
  Uint8List? _photo;
  List<DishGuess> _guesses = <DishGuess>[];
  int? _photoMs;
  String? _photoError;

  List<CheckItem> get _checks => <CheckItem>[_runtimeCheck, _modelCheck, _labelCheck, _inferenceCheck];

  @override
  void initState() {
    super.initState();
    _runChecks();
  }

  /// 依序跑 4 項檢查；有一項失敗就停下來，後面的不跑
  Future<void> _runChecks() async {
    int outputCount = 0;

    // 1. 原生函式庫：拿得到版本號，代表 .dll / .so 有載入成功
    final bool runtimeOk = await _step(_runtimeCheck, () async {
      return 'TensorFlow Lite ${Interpreter.version}';
    });
    if (!runtimeOk) {
      return;
    }

    // 2. 模型檔：直接用套件的 Interpreter 打開，看輸入輸出長什麼樣子
    final bool modelOk = await _step(_modelCheck, () async {
      final Stopwatch watch = Stopwatch()..start();
      final Interpreter interpreter = await Interpreter.fromAsset(DishClassifier.modelAsset);
      try {
        final Tensor input = interpreter.getInputTensor(0);
        final Tensor output = interpreter.getOutputTensor(0);
        outputCount = output.shape.last;
        return '輸入 ${input.shape} ${input.type}\n'
            '輸出 ${output.shape} ${output.type}\n'
            '花了 ${watch.elapsedMilliseconds} ms';
      } finally {
        interpreter.close(); // 只是檢查，關掉；第 4 項會用正式的 DishClassifier
      }
    });
    if (!modelOk) {
      return;
    }

    // 3. 標籤檔：數量要跟模型輸出一樣，不然菜名會全部對錯位置
    final bool labelOk = await _step(_labelCheck, () async {
      final List<String> labels = parseLabels(await rootBundle.loadString(DishClassifier.labelsAsset));
      if (labels.length != outputCount) {
        throw StateError('標籤有 ${labels.length} 個，模型輸出 $outputCount 個，對不起來');
      }
      return '${labels.length} 個，第 0 個是「${labels.first}」';
    });
    if (!labelOk) {
      return;
    }

    // 4. 推論：用一張灰色假圖跑完整流程(前處理 → 模型 → 排名)，只看會不會出錯
    late DishClassifier classifier;
    final bool inferenceOk = await _step(_inferenceCheck, () async {
      final Stopwatch watch = Stopwatch()..start();
      classifier = await DishClassifier.shared();
      final img.Image gray = img.Image(width: 400, height: 300);
      img.fill(gray, color: img.ColorRgb8(128, 128, 128));
      await classifier.classify(img.encodeJpg(gray));
      return '成功，花了 ${watch.elapsedMilliseconds} ms(灰色假圖，結果不重要)';
    });
    if (!inferenceOk || !mounted) {
      return;
    }
    setState(() {
      _classifier = classifier;
    });
  }

  /// 跑一項檢查：成功把回傳的說明顯示出來，失敗顯示錯誤訊息
  Future<bool> _step(CheckItem item, Future<String> Function() action) async {
    setState(() {
      item.state = CheckState.running;
    });
    try {
      final String detail = await action();
      if (!mounted) {
        return false;
      }
      setState(() {
        item.state = CheckState.passed;
        item.detail = detail;
      });
      return true;
    } catch (e) {
      debugPrint('${item.title} 失敗: $e');
      if (mounted) {
        setState(() {
          item.state = CheckState.failed;
          item.detail = '$e';
        });
      }
      return false;
    }
  }

  Future<void> _pickAndClassify() async {
    final DishClassifier? classifier = _classifier;
    if (classifier == null) {
      return;
    }
    setState(() {
      _classifying = true;
      _photoError = null;
    });
    try {
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
      if (picked == null) {
        return;
      }
      final Uint8List bytes = await picked.readAsBytes();
      final Stopwatch watch = Stopwatch()..start();
      final List<DishGuess> guesses = await classifier.classify(bytes, maxResults: 5);
      if (!mounted) {
        return;
      }
      setState(() {
        _photo = bytes;
        _guesses = guesses;
        _photoMs = watch.elapsedMilliseconds;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _photoError = '$e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _classifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = <Widget>[
      const Text(
        '照片辨識檢查',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: _CheckColors.textPrimary),
      ),
      const SizedBox(height: 8),
      const Text(
        'flutter_litert + Google AIY food_V1 模型',
        style: TextStyle(fontSize: 15, height: 1.5, color: _CheckColors.textSecondary),
      ),
      const SizedBox(height: 32),
      const _SectionHeader('套件檢查'),
      const SizedBox(height: 8),
    ];
    for (final CheckItem item in _checks) {
      children.add(_CheckRow(item: item));
      children.add(const Divider(height: 1, thickness: 1, color: _CheckColors.border));
    }

    children.add(const SizedBox(height: 32));
    children.add(const _SectionHeader('用照片測試'));
    children.add(const SizedBox(height: 12));
    children.add(_buildPhotoSection());

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(24, 32, 24, 32), children: children),
      ),
    );
  }

  Widget _buildPhotoSection() {
    final List<Widget> children = <Widget>[];

    Widget icon = const Icon(Icons.photo_library_outlined, size: 18);
    VoidCallback? onPressed = _pickAndClassify;
    if (_classifier == null) {
      onPressed = null; // 檢查還沒全部通過
    }
    if (_classifying) {
      icon = const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2));
      onPressed = null;
    }
    children.add(
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: icon,
          label: const Text('從相簿選照片'),
          style: FilledButton.styleFrom(
            backgroundColor: _CheckColors.accent,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),
      ),
    );

    if (_classifier == null) {
      children.add(const SizedBox(height: 8));
      children.add(
        const Text('上面 4 項都通過才能用', style: TextStyle(fontSize: 13, color: _CheckColors.textSecondary)),
      );
    }

    final String? error = _photoError;
    if (error != null) {
      children.add(const SizedBox(height: 12));
      children.add(
        Text(error, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _CheckColors.fail)),
      );
    }

    final Uint8List? photo = _photo;
    if (photo != null) {
      children.add(const SizedBox(height: 16));
      children.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 220,
            color: _CheckColors.border,
            alignment: Alignment.center,
            child: Image.memory(photo, fit: BoxFit.contain),
          ),
        ),
      );
      children.add(const SizedBox(height: 12));
      children.add(
        Text(
          '辨識花了 $_photoMs ms',
          style: const TextStyle(fontSize: 13, color: _CheckColors.textSecondary, fontFeatures: _tabular),
        ),
      );
      children.add(const SizedBox(height: 8));
      if (_guesses.isEmpty) {
        children.add(const Text('看不出是哪道菜(背景分數最高，或每一道都低於 5%)'));
      }
      for (final DishGuess guess in _guesses) {
        children.add(_GuessRow(guess: guess));
        children.add(const Divider(height: 1, thickness: 1, color: _CheckColors.border));
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: _CheckColors.textSecondary,
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.item});

  final CheckItem item;

  @override
  Widget build(BuildContext context) {
    Widget status;
    switch (item.state) {
      case CheckState.waiting:
        status = const Icon(Icons.radio_button_unchecked, size: 20, color: _CheckColors.border);
      case CheckState.running:
        status = const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2));
      case CheckState.passed:
        status = const Icon(Icons.check_circle, size: 20, color: _CheckColors.pass);
      case CheckState.failed:
        status = const Icon(Icons.error, size: 20, color: _CheckColors.fail);
    }

    final List<Widget> texts = <Widget>[
      Text(
        item.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 15, color: _CheckColors.textPrimary),
      ),
    ];
    if (item.detail.isNotEmpty) {
      Color detailColor = _CheckColors.textSecondary;
      if (item.state == CheckState.failed) {
        detailColor = _CheckColors.fail;
      }
      texts.add(const SizedBox(height: 4));
      texts.add(
        Text(
          item.detail,
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, height: 1.5, color: detailColor, fontFeatures: _tabular),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 20, height: 20, child: Center(child: status)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: texts),
          ),
        ],
      ),
    );
  }
}

class _GuessRow extends StatelessWidget {
  const _GuessRow({required this.guess});

  final DishGuess guess;

  @override
  Widget build(BuildContext context) {
    String note = '對照表沒有，App 裡不能點';
    if (guess.searchable) {
      note = '可以拿去搜尋 food_ref';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  guess.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, color: _CheckColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(note, style: const TextStyle(fontSize: 12, color: _CheckColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${(guess.confidence * 100).toStringAsFixed(1)}%',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _CheckColors.textPrimary,
              fontFeatures: _tabular,
            ),
          ),
        ],
      ),
    );
  }
}
