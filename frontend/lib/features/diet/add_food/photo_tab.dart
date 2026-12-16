import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../database/database_service.dart';
import '../../../database/meal_photo_db.dart';
import '../theme/diet_palette.dart';
import 'sheet_style.dart';

/// 分頁三：從相簿選照片附在這一餐。
/// 照片會複製一份到 App 自己的資料夾(使用者從相簿刪掉原圖也不會不見)，資料庫只記路徑。
class PhotoTab extends StatefulWidget {
  const PhotoTab({super.key, required this.dateKey, required this.mealTitle, required this.onChanged});

  final String dateKey;
  final String mealTitle;
  final VoidCallback onChanged;

  @override
  State<PhotoTab> createState() {
    return _PhotoTabState();
  }
}

class _PhotoTabState extends State<PhotoTab> {
  final ImagePicker _picker = ImagePicker();
  List<MealPhoto> _photos = <MealPhoto>[];
  bool _loading = true;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// 讀出這天這一餐的照片
  Future<void> _load() async {
    final List<MealPhoto> all = await DatabaseService.instance.getMealPhotosByDate(widget.dateKey);
    final List<MealPhoto> mine = <MealPhoto>[];
    for (final MealPhoto photo in all) {
      if (photo.mealTitle == widget.mealTitle) {
        mine.add(photo);
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _photos = mine;
      _loading = false;
    });
  }

  /// 打開相簿選一張照片 → 複製到 App 資料夾 → 存路徑進資料庫
  Future<void> _pickFromGallery() async {
    setState(() {
      _picking = true;
    });
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600, // 縮小一點，省手機空間
        imageQuality: 85,
      );
      if (picked == null) {
        return; // 使用者沒選就關掉相簿
      }

      final Directory docs = await getApplicationDocumentsDirectory();
      final Directory folder = Directory(p.join(docs.path, 'meal_photos'));
      if (!folder.existsSync()) {
        await folder.create(recursive: true);
      }
      String extension = p.extension(picked.path);
      if (extension.isEmpty) {
        extension = '.jpg';
      }
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}$extension';
      final String savedPath = p.join(folder.path, fileName);
      await picked.saveTo(savedPath);

      await DatabaseService.instance.insertMealPhoto(widget.dateKey, widget.mealTitle, savedPath);
      widget.onChanged();
      await _load();
      if (mounted) {
        showSheetMessage(context, '已加入照片到${widget.mealTitle}');
      }
    } catch (e) {
      debugPrint('選照片失敗: $e');
      if (mounted) {
        showSheetMessage(context, '無法讀取相簿，請確認 App 有相簿權限');
      }
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
        });
      }
    }
  }

  /// 刪除照片：先確認，再刪資料庫紀錄和照片檔
  Future<void> _delete(MealPhoto photo) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: DietPalette.card,
          title: const Text('刪除這張照片？', style: TextStyle(color: DietPalette.textPrimary, fontSize: 18)),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('取消', style: TextStyle(color: DietPalette.textSecondary)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: FilledButton.styleFrom(backgroundColor: DietPalette.warning),
              child: const Text('刪除'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }

    await DatabaseService.instance.deleteMealPhoto(photo.id);
    final File file = File(photo.path);
    if (file.existsSync()) {
      await file.delete();
    }
    widget.onChanged();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SheetPrimaryButton(
            label: '從相簿選擇照片',
            icon: Icons.add_photo_alternate_outlined,
            busy: _picking,
            onPressed: _pickFromGallery,
          ),
          const SizedBox(height: 20),
          Expanded(child: _buildPhotos()),
        ],
      ),
    );
  }

  Widget _buildPhotos() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: DietPalette.accent));
    }

    if (_photos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.photo_outlined, color: DietPalette.textMuted, size: 48),
            SizedBox(height: 12),
            Text('這一餐還沒有照片', style: TextStyle(color: DietPalette.textMuted, fontSize: 15)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: _photos.length,
      itemBuilder: (BuildContext context, int index) {
        final MealPhoto photo = _photos[index];
        return Stack(
          key: ValueKey<int>(photo.id),
          fit: StackFit.expand,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(photo.path),
                fit: BoxFit.cover,
                cacheWidth: 400,
                errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                  return Container(
                    color: DietPalette.background,
                    child: const Icon(Icons.broken_image_outlined, color: DietPalette.textMuted),
                  );
                },
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: IconButton(
                tooltip: '刪除照片',
                onPressed: () {
                  _delete(photo);
                },
                style: IconButton.styleFrom(backgroundColor: Colors.black54, minimumSize: const Size(36, 36)),
                icon: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ],
        );
      },
    );
  }
}
