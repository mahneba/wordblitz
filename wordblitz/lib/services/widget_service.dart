import 'package:home_widget/home_widget.dart';
import 'package:wordblitz/data/db/database.dart';

class WidgetService {
  static const _appGroupId = 'com.wordblitz.app';
  static const _widgetName = 'WordWidgetProvider';

  /// Call once at app startup before any updateWidget calls.
  static Future<void> init() async {
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> updateWidget(WordPair word) async {
    await HomeWidget.saveWidgetData<String>('term', word.term);
    await HomeWidget.saveWidgetData<String>('definition', word.definition);
    await HomeWidget.updateWidget(
      androidName: _widgetName,
    );
  }
}
