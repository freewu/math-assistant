import 'package:flutter/widgets.dart';

/// 配色版本号，每次明暗切换自增。
///
/// 全应用颜色通过 `AppColors` 全局入口读取；已经压栈的路由不会自动随根节点
/// 重建，因此需要监听的页面（尤其是详情页、运行页）在版本号变化时主动重建。
final ValueNotifier<int> appAppearanceRevision = ValueNotifier<int>(0);

/// 让页面在配色切换后真正重建一次。
mixin AppAppearanceAware<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    appAppearanceRevision.addListener(_onAppearanceChanged);
  }

  void _onAppearanceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    appAppearanceRevision.removeListener(_onAppearanceChanged);
    super.dispose();
  }
}
