# Flutter 性能优化指南

## 目录
1. [渲染性能](#渲染性能)
2. [构建优化](#构建优化)
3. [列表性能](#列表性能)
4. [内存管理](#内存管理)
5. [性能分析工具](#性能分析工具)
6. [检查清单](#检查清单)

---

## 渲染性能

### const 构造函数

Flutter 框架在 Element 树 diff 时会跳过 `const` Widget，这是最低成本也是最重要的优化。

```dart
// const 子 Widget — 父 Widget 重建时不会重建
class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppHeader(),        // const — 永不重建
        const SizedBox(height: 16), // const — 永不重建
        DynamicContent(data: _data), // 非 const — 按需重建
      ],
    );
  }
}
```

**规则：** 启用 `prefer_const_constructors` 和 `prefer_const_declarations` lint 规则。

### RepaintBoundary

当一个 Widget 频繁重绘但其周围内容不变时，用 `RepaintBoundary` 隔离绘制区域。

```dart
// 动画 Widget 频繁重绘，用 RepaintBoundary 防止影响父级
RepaintBoundary(
  child: AnimatedProgressBar(value: _progress),
)
```

**注意：** 不要滥用 `RepaintBoundary`，每个边界都会创建额外的 Layer，占用 GPU 内存。只在 DevTools 确认存在不必要的重绘时才添加。

### 避免不必要的重建

```dart
// 用 select 精确监听，只在需要的字段变化时重建
final userName = ref.watch(
  userProvider.select((user) => user.name),
);

// Bloc 中使用 buildWhen 控制重建条件
BlocBuilder<UserBloc, UserState>(
  buildWhen: (prev, curr) => prev.name != curr.name,
  builder: (context, state) => Text(state.name),
)
```

---

## 构建优化

### Widget 拆分

将大型 `build()` 方法拆分为多个小 Widget 类（而非方法），让 Flutter 框架能独立重建各部分。

```dart
// 正确：拆分为独立 Widget 类，各自管理重建
class UserProfile extends StatelessWidget {
  const UserProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        UserAvatar(),   // 独立 Widget，头像变化不影响名字
        UserName(),     // 独立 Widget，名字变化不影响头像
        UserBio(),
      ],
    );
  }
}

// 错误：用方法拆分，父 Widget 重建时全部重建
class UserProfile extends StatelessWidget {
  Widget _buildAvatar() => ...;  // 不会独立重建
  Widget _buildName() => ...;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [_buildAvatar(), _buildName()],
    );
  }
}
```

### 避免在 build 中创建对象

```dart
// 错误：每次 build 都创建新的 BoxDecoration
Widget build(BuildContext context) {
  return Container(
    decoration: BoxDecoration(  // 每次重建都分配新对象
      borderRadius: BorderRadius.circular(8),
    ),
  );
}

// 正确：提取为常量或 static
static final _decoration = BoxDecoration(
  borderRadius: BorderRadius.circular(8),
);

Widget build(BuildContext context) {
  return Container(decoration: _decoration);
}
```

---

## 列表性能

### 长列表必须使用懒加载

```dart
// 正确：ListView.builder 按需构建可见项
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemTile(item: items[index]),
)

// 正确：Sliver 组合复杂布局
CustomScrollView(
  slivers: [
    const SliverAppBar(title: Text('Items')),
    SliverList.builder(
      itemCount: items.length,
      delegate: SliverChildBuilderDelegate(
        (context, index) => ItemTile(item: items[index]),
      ),
    ),
  ],
)

// 错误：Column + map 一次性构建所有项
Column(
  children: items.map((item) => ItemTile(item: item)).toList(),
)
```

### itemExtent 优化

如果列表项高度固定，指定 `itemExtent` 可以跳过布局计算。

```dart
ListView.builder(
  itemCount: items.length,
  itemExtent: 72.0,  // 固定高度 — 滚动性能提升
  itemBuilder: (context, index) => ItemTile(item: items[index]),
)
```

### 图片优化

```dart
// 使用 cached_network_image 避免重复下载
CachedNetworkImage(
  imageUrl: item.imageUrl,
  placeholder: (_, __) => const ShimmerPlaceholder(),
  errorWidget: (_, __, ___) => const Icon(Icons.error),
  memCacheWidth: 200,  // 限制内存中的图片尺寸
)
```

---

## 内存管理

### Controller 释放

```dart
class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _textCtrl;
  late final ScrollController _scrollCtrl;
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController();
    _scrollCtrl = ScrollController();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }
}
```

### 避免内存泄漏

```dart
// Riverpod：使用 ref.onDispose 清理
@riverpod
class WebSocketConnection extends _$WebSocketConnection {
  @override
  Stream<Message> build() {
    final channel = WebSocketChannel.connect(Uri.parse(wsUrl));

    ref.onDispose(() {
      channel.sink.close();  // Provider 被回收时关闭连接
    });

    return channel.stream.map((data) => Message.fromJson(data));
  }
}
```

---

## 性能分析工具

### Flutter DevTools

```bash
# 启动 DevTools
flutter run --profile  # 性能分析必须用 profile 模式，不是 debug

# 打开 DevTools
flutter pub global activate devtools
dart devtools
```

### 关键检查项

1. **Widget Rebuild Tracker** — 查看哪些 Widget 不必要地重建
2. **Timeline View** — 检查是否有超过 16ms 的帧（60fps 基准）
3. **Memory View** — 监控 Dart 堆和原生内存
4. **Network View** — 检查请求耗时和并发

### 编程式检测

```dart
// 在 debug 模式下检测过度重建
import 'package:flutter/rendering.dart';

void main() {
  debugProfileBuildsEnabled = true;  // 记录 build 耗时
  debugRepaintRainbowEnabled = true; // 可视化重绘区域
  runApp(const MyApp());
}
```

---

## 检查清单

### 编码阶段
- [ ] 所有无状态子 Widget 使用 `const` 构造
- [ ] 长列表使用 `ListView.builder` / `SliverList.builder`
- [ ] Controller 在 `dispose()` 中释放
- [ ] `ref.watch()` 使用 `select` 精确监听
- [ ] 图片使用 `cached_network_image` + 限制 `memCacheWidth`

### 审查阶段
- [ ] `build()` 方法没有副作用（网络请求、存储写入）
- [ ] 没有在 `build()` 中创建非 const 的固定对象
- [ ] 大型 Widget 已拆分为独立 Widget 类（非方法拆分）
- [ ] `analysis_options.yaml` 启用 `prefer_const_constructors`

### 发布阶段
- [ ] Profile 模式下 Timeline 无明显掉帧
- [ ] DevTools Memory 无持续增长
- [ ] APK/IPA 包体大小在预算内
- [ ] 冷启动时间可接受（Android < 3s，iOS < 2s）
