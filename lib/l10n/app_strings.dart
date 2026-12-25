import '../models/visualization_tool.dart';

/// 界面语言。
enum AppLanguage {
  zh('zh'),
  en('en');

  const AppLanguage(this.code);

  /// 持久化用的稳定标识。
  final String code;

  static AppLanguage? fromCode(String? code) {
    if (code == null) return null;
    for (final language in AppLanguage.values) {
      if (language.code == code) return language;
    }
    return null;
  }
}

/// 当前生效的界面语言，由 [SettingsController] 同步到全局。
AppLanguage currentAppLanguage = AppLanguage.zh;

/// 全应用界面文案，支持简体中文与英文。
abstract class AppStrings {
  const AppStrings();

  factory AppStrings.of(AppLanguage language) => switch (language) {
    AppLanguage.zh => const _ZhStrings(),
    AppLanguage.en => const _EnStrings(),
  };

  static const String version = '1.0.0';

  String get appTitle;
  String get appTagline;

  // 导航
  String get navHome;
  String get navLibrary;
  String get navFavorites;
  String get navSettings;

  // 通用
  String get all;
  String get cancel;
  String get confirm;
  String get clear;
  String get close;
  String get retry;
  String get reload;
  String get favoriteAdd;
  String get favoriteRemove;
  String get favoriteAdded;
  String get favoriteRemoved;

  String countTools(int count);
  String countTopics(int count);
  String priorityCount(int count);

  // 首页
  String get homeHeroTitle;
  String homeHeroSubtitle(int count);
  String get searchHint;
  String get browseLibrary;
  String get stageSection;
  String get stagePrimaryDesc;
  String get stageJuniorDesc;
  String get stageSeniorDesc;
  String get stageCollegeDesc;
  String get todayPick;
  String get todayPickHint;
  String get shuffle;
  String get recentSection;
  String get seeAll;
  String get favoriteSection;
  String get noRecent;
  String get noFavoritesHome;
  String get openExperiment;

  // 工具库
  String get libraryTitle;
  String searchResultCount(int count);
  String get sortLabel;
  String get sortRecommended;
  String get sortDifficulty;
  String get sortName;
  String toolSortLabel(String code);
  String get filter;
  String filterWithCount(int count);
  String get filtersTitle;
  String get filterTopic;
  String get filterDifficulty;
  String get filterCognitive;
  String get filterPriority;
  String get clearFilters;
  String get done;
  String get emptyTitle;
  String get emptyHint;
  String get emptyClear;
  String get noFiltersAvailable;

  // 元数据标签
  String priorityLabel(String code);
  String priorityShort(String code);
  String difficultyLabel(String value);
  String cognitiveLabel(String value);
  String topicLabel(String value);
  String stageLabel(GradeStage stage);

  // 实验详情
  String get detailTitle;
  String get startExperiment;
  String get aboutTitle;
  String get aboutInteractionHint;
  String get infoTitle;
  String get infoStage;
  String get infoTopic;
  String get infoDifficulty;
  String get infoCognitive;
  String get infoPriority;
  String get relatedTitle;
  String get noRelated;

  // 收藏页
  String get favoritesTitle;
  String get favoritesSubtitle;
  String favoritesSection(int count);
  String recentsSection(int count);
  String get emptyFavoritesTitle;
  String get emptyFavoritesHint;
  String get emptyRecentsTitle;
  String get emptyRecentsHint;
  String get goLibrary;
  String get clearRecents;
  String get clearFavorites;
  String get clearRecentsTitle;
  String get clearRecentsBody;
  String get clearFavoritesTitle;
  String get clearFavoritesBody;
  String get recentsCleared;
  String get favoritesCleared;

  // 设置页
  String get settingsTitle;
  String get appearanceSection;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get appearanceHint;
  String get languageSection;
  String get languageHint;
  String get languageChinese;
  String get languageEnglish;
  String get dataSection;
  String get dataFavoritesCount;
  String get dataRecentsCount;
  String favoriteCountValue(int count);
  String recentCountValue(int count);
  String get resetAll;
  String get resetAllTitle;
  String get resetAllBody;
  String get resetDone;
  String get aboutSection;
  String get aboutDesc;
  String get aboutSource;
  String get aboutOffline;
  String aboutVersion(String version);
  String get aboutLocalData;

  // 查看器
  String get viewerLoading;
  String get viewerLoadFailed;
  String get externalViewerTitle;
  String get externalViewerHint;
  String get externalViewerOpen;
  String get externalViewerFailed;
  String get externalViewerFile;

  // 系统托盘
  String get trayShowWindow;
  String get trayAppearance;
  String get trayLanguage;
  String get trayQuit;
}

class _ZhStrings extends AppStrings {
  const _ZhStrings();

  @override
  String get appTitle => '数学助手';
  @override
  String get appTagline => '可交互数学可视化实验';

  @override
  String get navHome => '首页';
  @override
  String get navLibrary => '工具库';
  @override
  String get navFavorites => '收藏';
  @override
  String get navSettings => '设置';

  @override
  String get all => '全部';
  @override
  String get cancel => '取消';
  @override
  String get confirm => '确定';
  @override
  String get clear => '清空';
  @override
  String get close => '关闭';
  @override
  String get retry => '重试';
  @override
  String get reload => '重新加载';
  @override
  String get favoriteAdd => '收藏';
  @override
  String get favoriteRemove => '取消收藏';
  @override
  String get favoriteAdded => '已加入收藏';
  @override
  String get favoriteRemoved => '已取消收藏';

  @override
  String countTools(int count) => '$count 个实验';
  @override
  String countTopics(int count) => '$count 个主题';
  @override
  String priorityCount(int count) => '$count 个 A 级';

  @override
  String get homeHeroTitle => '把数学变成可以动手的实验';
  @override
  String homeHeroSubtitle(int count) => '覆盖小学到大学，共 $count 个离线可用的交互可视化工具';
  @override
  String get searchHint => '搜索实验、知识点或主题…';
  @override
  String get browseLibrary => '浏览工具库';
  @override
  String get stageSection => '按学段浏览';
  @override
  String get stagePrimaryDesc => '建立数感与直观模型';
  @override
  String get stageJuniorDesc => '代数、几何与函数入门';
  @override
  String get stageSeniorDesc => '函数、几何与概率统计';
  @override
  String get stageCollegeDesc => '微积分、线性代数与概率论';
  @override
  String get todayPick => '今日推荐';
  @override
  String get todayPickHint => '每天换一组，从优先级 A 的实验中挑选';
  @override
  String get shuffle => '换一批';
  @override
  String get recentSection => '最近使用';
  @override
  String get seeAll => '查看全部';
  @override
  String get favoriteSection => '我的收藏';
  @override
  String get noRecent => '还没有使用记录，去工具库挑一个实验开始吧';
  @override
  String get noFavoritesHome => '收藏的实验会出现在这里';
  @override
  String get openExperiment => '打开实验';

  @override
  String get libraryTitle => '工具库';
  @override
  String searchResultCount(int count) => '找到 $count 个实验';
  @override
  String get sortLabel => '排序';
  @override
  String get sortRecommended => '推荐优先';
  @override
  String get sortDifficulty => '难度从低到高';
  @override
  String get sortName => '按名称排序';
  @override
  String toolSortLabel(String code) => switch (code) {
    'recommended' => sortRecommended,
    'difficulty' => sortDifficulty,
    'name' => sortName,
    _ => code,
  };
  @override
  String get filter => '筛选';
  @override
  String filterWithCount(int count) => count == 0 ? '筛选' : '筛选 · $count';
  @override
  String get filtersTitle => '筛选实验';
  @override
  String get filterTopic => '主题';
  @override
  String get filterDifficulty => '难度';
  @override
  String get filterCognitive => '认知动作';
  @override
  String get filterPriority => '优先级';
  @override
  String get clearFilters => '清除全部筛选';
  @override
  String get done => '完成';
  @override
  String get emptyTitle => '没有找到匹配的实验';
  @override
  String get emptyHint => '试试更换关键词，或清除当前的筛选条件';
  @override
  String get emptyClear => '清除筛选条件';
  @override
  String get noFiltersAvailable => '当前条件下暂无更多筛选项';

  @override
  String priorityLabel(String code) => switch (code) {
    'A' => 'A 级 · 优先推荐',
    'B' => 'B 级 · 常规',
    'C' => 'C 级 · 拓展',
    _ => code,
  };
  @override
  String priorityShort(String code) => '$code 级';
  @override
  String difficultyLabel(String value) => '$value难度';
  @override
  String cognitiveLabel(String value) => value;
  @override
  String topicLabel(String value) => value;
  @override
  String stageLabel(GradeStage stage) => stage.label;

  @override
  String get detailTitle => '实验详情';
  @override
  String get startExperiment => '开始实验';
  @override
  String get aboutTitle => '实验简介';
  @override
  String get aboutInteractionHint => '实验页面内提供滑杆、按钮与画布，可直接拖动或点击体验变化过程。';
  @override
  String get infoTitle => '实验信息';
  @override
  String get infoStage => '学段';
  @override
  String get infoTopic => '主题';
  @override
  String get infoDifficulty => '难度';
  @override
  String get infoCognitive => '认知动作';
  @override
  String get infoPriority => '优先级';
  @override
  String get relatedTitle => '相关实验';
  @override
  String get noRelated => '暂时没有同主题的推荐实验';

  @override
  String get favoritesTitle => '我的收藏';
  @override
  String get favoritesSubtitle => '收藏与最近使用的实验会保存在本机';
  @override
  String favoritesSection(int count) => '已收藏（$count）';
  @override
  String recentsSection(int count) => '最近使用（$count）';
  @override
  String get emptyFavoritesTitle => '还没有收藏实验';
  @override
  String get emptyFavoritesHint => '在实验卡片或详情页点星标，就能在这里快速找到';
  @override
  String get emptyRecentsTitle => '还没有最近使用记录';
  @override
  String get emptyRecentsHint => '打开任意实验后，它会出现在这里方便再次进入';
  @override
  String get goLibrary => '去工具库看看';
  @override
  String get clearRecents => '清空最近使用';
  @override
  String get clearFavorites => '清空收藏';
  @override
  String get clearRecentsTitle => '清空最近使用记录？';
  @override
  String get clearRecentsBody => '只会清空浏览记录，不会影响收藏和设置。';
  @override
  String get clearFavoritesTitle => '清空全部收藏？';
  @override
  String get clearFavoritesBody => '收藏列表会被清空，之后可以重新收藏。';
  @override
  String get recentsCleared => '已清空最近使用记录';
  @override
  String get favoritesCleared => '已清空收藏';

  @override
  String get settingsTitle => '设置';
  @override
  String get appearanceSection => '外观';
  @override
  String get themeSystem => '跟随系统';
  @override
  String get themeLight => '浅色';
  @override
  String get themeDark => '深色';
  @override
  String get appearanceHint => '深色主题适合夜间使用，切换立即生效';
  @override
  String get languageSection => '界面语言';
  @override
  String get languageHint => '切换后界面文字立即更新';
  @override
  String get languageChinese => '简体中文';
  @override
  String get languageEnglish => 'English';
  @override
  String get dataSection => '数据';
  @override
  String get dataFavoritesCount => '已收藏实验';
  @override
  String get dataRecentsCount => '最近使用记录';
  @override
  String favoriteCountValue(int count) => '$count 个';
  @override
  String recentCountValue(int count) => '$count 条';
  @override
  String get resetAll => '重置全部数据';
  @override
  String get resetAllTitle => '重置全部数据？';
  @override
  String get resetAllBody => '将清空收藏、最近使用记录，并把主题恢复为跟随系统、界面语言恢复为简体中文。';
  @override
  String get resetDone => '已重置全部数据';
  @override
  String get aboutSection => '关于';
  @override
  String get aboutDesc => '数学助手是一款面向小学到大学数学学习的可视化实验工具箱，所有实验均离线内置。';
  @override
  String get aboutSource => '数据来源：数学可视化工具（127 个 HTML 交互实验）';
  @override
  String get aboutOffline => '完全离线可用，无需联网';
  @override
  String aboutVersion(String version) => '版本 $version';
  @override
  String get aboutLocalData => '收藏与记录只保存在本机';

  @override
  String get viewerLoading => '正在加载实验…';
  @override
  String get viewerLoadFailed => '实验加载失败';
  @override
  String get externalViewerTitle => '已在独立窗口打开';
  @override
  String get externalViewerHint =>
      'Windows / Linux 桌面端使用系统浏览器窗口运行交互实验，支持鼠标与键盘操作。';
  @override
  String get externalViewerOpen => '再次打开实验窗口';
  @override
  String get externalViewerFailed => '无法自动打开浏览器，请检查系统默认浏览器设置。';
  @override
  String get externalViewerFile => '实验文件已写入临时目录，可在浏览器中手动打开。';

  @override
  String get trayShowWindow => '显示主窗口';
  @override
  String get trayAppearance => '外观';
  @override
  String get trayLanguage => '界面语言';
  @override
  String get trayQuit => '退出';
}

class _EnStrings extends AppStrings {
  const _EnStrings();

  @override
  String get appTitle => 'Math Assistant';
  @override
  String get appTagline => 'Interactive Math Visualization Labs';

  @override
  String get navHome => 'Home';
  @override
  String get navLibrary => 'Library';
  @override
  String get navFavorites => 'Favorites';
  @override
  String get navSettings => 'Settings';

  @override
  String get all => 'All';
  @override
  String get cancel => 'Cancel';
  @override
  String get confirm => 'OK';
  @override
  String get clear => 'Clear';
  @override
  String get close => 'Close';
  @override
  String get retry => 'Retry';
  @override
  String get reload => 'Reload';
  @override
  String get favoriteAdd => 'Favorite';
  @override
  String get favoriteRemove => 'Remove favorite';
  @override
  String get favoriteAdded => 'Added to favorites';
  @override
  String get favoriteRemoved => 'Removed from favorites';

  @override
  String countTools(int count) => '$count experiments';
  @override
  String countTopics(int count) => '$count topics';
  @override
  String priorityCount(int count) => '$count A-tier';

  @override
  String get homeHeroTitle => 'Turn math into hands-on experiments';
  @override
  String homeHeroSubtitle(int count) =>
      'From primary school to college — $count offline interactive visualization tools';
  @override
  String get searchHint => 'Search experiments, concepts, or topics…';
  @override
  String get browseLibrary => 'Browse library';
  @override
  String get stageSection => 'Browse by stage';
  @override
  String get stagePrimaryDesc => 'Build number sense and intuitive models';
  @override
  String get stageJuniorDesc => 'Intro to algebra, geometry, and functions';
  @override
  String get stageSeniorDesc =>
      'Functions, geometry, and probability & statistics';
  @override
  String get stageCollegeDesc => 'Calculus, linear algebra, and probability';
  @override
  String get todayPick => 'Today\'s picks';
  @override
  String get todayPickHint =>
      'A fresh set every day, chosen from priority A experiments';
  @override
  String get shuffle => 'Shuffle';
  @override
  String get recentSection => 'Recently used';
  @override
  String get seeAll => 'See all';
  @override
  String get favoriteSection => 'My favorites';
  @override
  String get noRecent =>
      'No activity yet. Pick an experiment from the library to get started';
  @override
  String get noFavoritesHome => 'Favorited experiments will appear here';
  @override
  String get openExperiment => 'Open experiment';

  @override
  String get libraryTitle => 'Library';
  @override
  String searchResultCount(int count) => '$count experiments found';
  @override
  String get sortLabel => 'Sort';
  @override
  String get sortRecommended => 'Recommended first';
  @override
  String get sortDifficulty => 'Difficulty: low to high';
  @override
  String get sortName => 'Sort by name';
  @override
  String toolSortLabel(String code) => switch (code) {
    'recommended' => sortRecommended,
    'difficulty' => sortDifficulty,
    'name' => sortName,
    _ => code,
  };
  @override
  String get filter => 'Filter';
  @override
  String filterWithCount(int count) =>
      count == 0 ? 'Filter' : 'Filter · $count';
  @override
  String get filtersTitle => 'Filter experiments';
  @override
  String get filterTopic => 'Topic';
  @override
  String get filterDifficulty => 'Difficulty';
  @override
  String get filterCognitive => 'Cognitive action';
  @override
  String get filterPriority => 'Priority';
  @override
  String get clearFilters => 'Clear all filters';
  @override
  String get done => 'Done';
  @override
  String get emptyTitle => 'No matching experiments';
  @override
  String get emptyHint => 'Try different keywords or clear the current filters';
  @override
  String get emptyClear => 'Clear filters';
  @override
  String get noFiltersAvailable =>
      'No more filter options under the current conditions';

  @override
  String priorityLabel(String code) => switch (code) {
    'A' => 'A · Top pick',
    'B' => 'B · Standard',
    'C' => 'C · Extended',
    _ => code,
  };
  @override
  String priorityShort(String code) => '$code tier';
  @override
  String difficultyLabel(String value) => switch (value) {
    '低' => 'Easy',
    '中' => 'Medium',
    '高' => 'Hard',
    _ => value,
  };
  @override
  String cognitiveLabel(String value) => switch (value) {
    '比较' => 'Compare',
    '变换' => 'Transform',
    '分解' => 'Decompose',
    '模拟' => 'Simulate',
    '累积' => 'Accumulate',
    '缩放' => 'Scale',
    '逼近' => 'Approximate',
    '投影' => 'Project',
    _ => value,
  };
  @override
  String topicLabel(String value) => switch (value) {
    '三角函数' => 'Trig functions',
    '三角形' => 'Triangles',
    '不等式' => 'Inequalities',
    '乘法' => 'Multiplication',
    '二项式定理' => 'Binomial theorem',
    '人民币' => 'Renminbi',
    '代数式' => 'Algebraic expressions',
    '优化' => 'Optimization',
    '假设检验' => 'Hypothesis testing',
    '函数' => 'Functions',
    '函数与图像' => 'Functions & graphs',
    '分数' => 'Fractions',
    '加减法' => 'Addition & subtraction',
    '向量' => 'Vectors',
    '周长' => 'Perimeter',
    '图形与几何' => 'Shapes & geometry',
    '图形变换' => 'Transformations',
    '图论' => 'Graph theory',
    '圆' => 'Circles',
    '圆锥曲线' => 'Conic sections',
    '坐标系' => 'Coordinate system',
    '复数' => 'Complex numbers',
    '多元优化' => 'Multivariable optimization',
    '多元微积分' => 'Multivariable calculus',
    '实数' => 'Real numbers',
    '导数' => 'Derivatives',
    '导数应用' => 'Applications of derivatives',
    '小数' => 'Decimals',
    '常微分方程' => 'ODEs',
    '平行线' => 'Parallel lines',
    '微分' => 'Differentiation',
    '微分方程' => 'Differential equations',
    '微积分' => 'Calculus',
    '指数函数' => 'Exponential functions',
    '排列组合' => 'Permutations & combinations',
    '数与运算' => 'Numbers & operations',
    '数值分析' => 'Numerical analysis',
    '数列' => 'Sequences',
    '数列极限' => 'Limits of sequences',
    '数学分析' => 'Mathematical analysis',
    '数轴与绝对值' => 'Number line & absolute value',
    '方程与代数' => 'Equations & algebra',
    '方程组' => 'Systems of equations',
    '时间' => 'Time',
    '有理数' => 'Rational numbers',
    '极坐标' => 'Polar coordinates',
    '极限' => 'Limits',
    '概率' => 'Probability',
    '概率统计' => 'Probability & statistics',
    '概率论' => 'Probability theory',
    '百分数' => 'Percentages',
    '相似三角形' => 'Similar triangles',
    '离散数学' => 'Discrete math',
    '积分' => 'Integration',
    '立体几何' => 'Solid geometry',
    '级数' => 'Series',
    '线性代数' => 'Linear algebra',
    '线性代数/统计' => 'Linear algebra / Statistics',
    '统计' => 'Statistics',
    '统计与图表' => 'Statistics & charts',
    '统计推断' => 'Statistical inference',
    '综合' => 'Comprehensive',
    '规律与代数' => 'Patterns & algebra',
    '角' => 'Angles',
    '解析几何' => 'Analytic geometry',
    '轴对称' => 'Reflection symmetry',
    '逻辑' => 'Logic',
    '除法' => 'Division',
    '集合' => 'Sets',
    '面积' => 'Area',
    _ => value,
  };
  @override
  String stageLabel(GradeStage stage) => switch (stage) {
    GradeStage.primary => 'Primary',
    GradeStage.junior => 'Junior high',
    GradeStage.senior => 'Senior high',
    GradeStage.college => 'College',
  };

  @override
  String get detailTitle => 'Experiment details';
  @override
  String get startExperiment => 'Start experiment';
  @override
  String get aboutTitle => 'About';
  @override
  String get aboutInteractionHint =>
      'The experiment provides sliders, buttons, and a canvas — drag or tap to see how things change.';
  @override
  String get infoTitle => 'Experiment info';
  @override
  String get infoStage => 'Stage';
  @override
  String get infoTopic => 'Topic';
  @override
  String get infoDifficulty => 'Difficulty';
  @override
  String get infoCognitive => 'Cognitive action';
  @override
  String get infoPriority => 'Priority';
  @override
  String get relatedTitle => 'Related experiments';
  @override
  String get noRelated => 'No related experiments in the same topic yet';

  @override
  String get favoritesTitle => 'My favorites';
  @override
  String get favoritesSubtitle =>
      'Favorites and recent experiments are stored on this device';
  @override
  String favoritesSection(int count) => 'Favorites ($count)';
  @override
  String recentsSection(int count) => 'Recent ($count)';
  @override
  String get emptyFavoritesTitle => 'No favorites yet';
  @override
  String get emptyFavoritesHint =>
      'Tap the star on an experiment card or detail page to find it quickly here';
  @override
  String get emptyRecentsTitle => 'No recent experiments';
  @override
  String get emptyRecentsHint =>
      'Open any experiment and it will appear here for quick access';
  @override
  String get goLibrary => 'Browse the library';
  @override
  String get clearRecents => 'Clear recents';
  @override
  String get clearFavorites => 'Clear favorites';
  @override
  String get clearRecentsTitle => 'Clear recent history?';
  @override
  String get clearRecentsBody =>
      'This only clears browsing history and will not affect favorites or settings.';
  @override
  String get clearFavoritesTitle => 'Clear all favorites?';
  @override
  String get clearFavoritesBody =>
      'Your favorites list will be emptied. You can star experiments again later.';
  @override
  String get recentsCleared => 'Recent history cleared';
  @override
  String get favoritesCleared => 'Favorites cleared';

  @override
  String get settingsTitle => 'Settings';
  @override
  String get appearanceSection => 'Appearance';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get appearanceHint =>
      'Dark theme suits night use. Changes take effect immediately.';
  @override
  String get languageSection => 'Language';
  @override
  String get languageHint =>
      'Interface text updates immediately after switching';
  @override
  String get languageChinese => '简体中文';
  @override
  String get languageEnglish => 'English';
  @override
  String get dataSection => 'Data';
  @override
  String get dataFavoritesCount => 'Favorited experiments';
  @override
  String get dataRecentsCount => 'Recent experiments';
  @override
  String favoriteCountValue(int count) => '$count';
  @override
  String recentCountValue(int count) => '$count';
  @override
  String get resetAll => 'Reset all data';
  @override
  String get resetAllTitle => 'Reset all data?';
  @override
  String get resetAllBody =>
      'This clears favorites and recent history, resets appearance to follow the system, and restores Simplified Chinese.';
  @override
  String get resetDone => 'All data reset';
  @override
  String get aboutSection => 'About';
  @override
  String get aboutDesc =>
      'Math Assistant is an interactive visualization toolbox for learning mathematics from primary school through college. All experiments are bundled and work offline.';
  @override
  String get aboutSource =>
      'Data source: Math Visualization Tools (127 interactive HTML experiments)';
  @override
  String get aboutOffline => 'Fully offline — no internet connection required';
  @override
  String aboutVersion(String version) => 'Version $version';
  @override
  String get aboutLocalData =>
      'Favorites and history are stored only on this device';

  @override
  String get viewerLoading => 'Loading experiment…';
  @override
  String get viewerLoadFailed => 'Failed to load experiment';
  @override
  String get externalViewerTitle => 'Opened in a separate window';
  @override
  String get externalViewerHint =>
      'On Windows and Linux desktops, interactive experiments run in a system browser window with mouse and keyboard support.';
  @override
  String get externalViewerOpen => 'Open experiment window again';
  @override
  String get externalViewerFailed =>
      'Could not open the browser automatically. Check your system default browser settings.';
  @override
  String get externalViewerFile =>
      'The experiment file has been written to a temporary directory and can be opened manually in a browser.';

  @override
  String get trayShowWindow => 'Show main window';
  @override
  String get trayAppearance => 'Appearance';
  @override
  String get trayLanguage => 'Interface language';
  @override
  String get trayQuit => 'Quit';
}

/// 全局文案入口，随当前界面语言变化。
AppStrings get t => AppStrings.of(currentAppLanguage);
