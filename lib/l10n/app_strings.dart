/// 全应用中文界面文案，集中放在这里，方便统一修改或后续接入多语言。
class AppStrings {
  const AppStrings();

  static const String version = '1.0.0';

  String get appTitle => '数学助手';
  String get appTagline => '可交互数学可视化实验';

  // 导航
  String get navHome => '首页';
  String get navLibrary => '工具库';
  String get navFavorites => '收藏';
  String get navSettings => '设置';

  // 通用
  String get all => '全部';
  String get cancel => '取消';
  String get confirm => '确定';
  String get clear => '清空';
  String get close => '关闭';
  String get retry => '重试';
  String get reload => '重新加载';
  String get favoriteAdd => '收藏';
  String get favoriteRemove => '取消收藏';
  String get favoriteAdded => '已加入收藏';
  String get favoriteRemoved => '已取消收藏';

  String countTools(int count) => '$count 个实验';
  String countTopics(int count) => '$count 个主题';

  // 首页
  String get homeHeroTitle => '把数学变成可以动手的实验';
  String homeHeroSubtitle(int count) =>
      '覆盖小学到大学，共 $count 个离线可用的交互可视化工具';
  String get searchHint => '搜索实验、知识点或主题…';
  String get browseLibrary => '浏览工具库';
  String get stageSection => '按学段浏览';
  String get stagePrimaryDesc => '建立数感与直观模型';
  String get stageJuniorDesc => '代数、几何与函数入门';
  String get stageSeniorDesc => '函数、几何与概率统计';
  String get stageCollegeDesc => '微积分、线性代数与概率论';
  String get todayPick => '今日推荐';
  String get todayPickHint => '每天换一组，从优先级 A 的实验中挑选';
  String get shuffle => '换一批';
  String get recentSection => '最近使用';
  String get seeAll => '查看全部';
  String get favoriteSection => '我的收藏';
  String get noRecent => '还没有使用记录，去工具库挑一个实验开始吧';
  String get noFavoritesHome => '收藏的实验会出现在这里';
  String get openExperiment => '打开实验';

  // 工具库
  String get libraryTitle => '工具库';
  String searchResultCount(int count) => '找到 $count 个实验';
  String get sortLabel => '排序';
  String get sortRecommended => '推荐优先';
  String get sortDifficulty => '难度从低到高';
  String get sortName => '按名称排序';
  String get filter => '筛选';
  String filterWithCount(int count) => count == 0 ? '筛选' : '筛选 · $count';
  String get filtersTitle => '筛选实验';
  String get filterTopic => '主题';
  String get filterDifficulty => '难度';
  String get filterCognitive => '认知动作';
  String get filterPriority => '优先级';
  String get clearFilters => '清除全部筛选';
  String get done => '完成';
  String get emptyTitle => '没有找到匹配的实验';
  String get emptyHint => '试试更换关键词，或清除当前的筛选条件';
  String get emptyClear => '清除筛选条件';
  String get noFiltersAvailable => '当前条件下暂无更多筛选项';

  // 元数据标签
  String priorityLabel(String code) => switch (code) {
    'A' => 'A 级 · 优先推荐',
    'B' => 'B 级 · 常规',
    'C' => 'C 级 · 拓展',
    _ => code,
  };
  String priorityShort(String code) => '$code 级';
  String difficultyLabel(String value) => '$value难度';

  // 实验详情
  String get startExperiment => '开始实验';
  String get aboutTitle => '实验简介';
  String get infoTitle => '实验信息';
  String get infoStage => '学段';
  String get infoTopic => '主题';
  String get infoDifficulty => '难度';
  String get infoCognitive => '认知动作';
  String get infoPriority => '优先级';
  String get infoFile => '源文件';
  String get relatedTitle => '相关实验';
  String get noRelated => '暂时没有同主题的推荐实验';

  // 收藏页
  String get favoritesTitle => '我的收藏';
  String get favoritesSubtitle => '收藏与最近使用的实验会保存在本机';
  String favoritesSection(int count) => '已收藏（$count）';
  String recentsSection(int count) => '最近使用（$count）';
  String get emptyFavoritesTitle => '还没有收藏实验';
  String get emptyFavoritesHint => '在实验卡片或详情页点星标，就能在这里快速找到';
  String get emptyRecentsTitle => '还没有最近使用记录';
  String get emptyRecentsHint => '打开任意实验后，它会出现在这里方便再次进入';
  String get goLibrary => '去工具库看看';
  String get clearRecents => '清空最近使用';
  String get clearFavorites => '清空收藏';
  String get clearRecentsTitle => '清空最近使用记录？';
  String get clearRecentsBody => '只会清空浏览记录，不会影响收藏和设置。';
  String get clearFavoritesTitle => '清空全部收藏？';
  String get clearFavoritesBody => '收藏列表会被清空，之后可以重新收藏。';
  String get recentsCleared => '已清空最近使用记录';
  String get favoritesCleared => '已清空收藏';

  // 设置页
  String get settingsTitle => '设置';
  String get appearanceSection => '外观';
  String get themeSystem => '跟随系统';
  String get themeLight => '浅色';
  String get themeDark => '深色';
  String get appearanceHint => '深色主题适合夜间使用，切换立即生效';
  String get dataSection => '数据';
  String get dataFavoritesCount => '已收藏实验';
  String get dataRecentsCount => '最近使用记录';
  String get resetAll => '重置全部数据';
  String get resetAllTitle => '重置全部数据？';
  String get resetAllBody => '将清空收藏、最近使用记录，并把主题恢复为跟随系统。';
  String get resetDone => '已重置全部数据';
  String get aboutSection => '关于';
  String get aboutDesc => '数学助手是一款面向小学到大学数学学习的可视化实验工具箱，所有实验均离线内置。';
  String get aboutSource => '数据来源：数学可视化工具（127 个 HTML 交互实验）';
  String get aboutOffline => '完全离线可用，无需联网';
  String aboutVersion(String version) => '版本 $version';
  String get aboutLocalData => '收藏与记录只保存在本机';

  // 查看器
  String get viewerLoading => '正在加载实验…';
  String get viewerLoadFailed => '实验加载失败';
  String get externalViewerTitle => '已在独立窗口打开';
  String get externalViewerHint =>
      'Windows / Linux 桌面端使用系统浏览器窗口运行交互实验，支持鼠标与键盘操作。';
  String get externalViewerOpen => '再次打开实验窗口';
  String get externalViewerFailed => '无法自动打开浏览器，请检查系统默认浏览器设置。';
  String get externalViewerFile => '实验文件已写入临时目录，可在浏览器中手动打开。';
}

/// 全局文案入口，与 free-clac 的 `t` 保持一致的使用方式。
const AppStrings t = AppStrings();
