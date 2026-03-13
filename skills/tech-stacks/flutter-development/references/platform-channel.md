# Platform Channel 原生通信指南

## 目录
1. [核心概念](#核心概念)
2. [MethodChannel（方法调用）](#methodchannel方法调用)
3. [EventChannel（事件流）](#eventchannel事件流)
4. [Pigeon（类型安全代码生成）](#pigeon类型安全代码生成)
5. [最佳实践](#最佳实践)
6. [常见陷阱](#常见陷阱)

---

## 核心概念

Platform Channel 是 Flutter 与原生平台（Android/iOS）通信的桥梁。三种 Channel 类型：

| 类型 | 用途 | 通信方向 |
|------|------|----------|
| MethodChannel | 一次性方法调用 | 双向（Flutter ↔ Native） |
| EventChannel | 持续事件流 | Native → Flutter |
| BasicMessageChannel | 自定义编解码消息 | 双向 |

### 何时使用 Platform Channel

| 场景 | 推荐方案 |
|------|----------|
| 调用原生 SDK（支付、地图） | MethodChannel 或已有 Plugin |
| 持续监听传感器数据 | EventChannel |
| 复杂双向通信 | Pigeon（类型安全代码生成） |
| 有成熟 Flutter 插件 | 直接用插件，不自己写 Channel |

---

## MethodChannel（方法调用）

### Flutter 侧

```dart
import 'package:flutter/services.dart';

class BatteryService {
  static const _channel = MethodChannel('com.example.app/battery');

  /// 获取当前电量百分比
  Future<int> getBatteryLevel() async {
    try {
      final int level = await _channel.invokeMethod('getBatteryLevel');
      return level;
    } on PlatformException catch (e) {
      throw BatteryException('Failed to get battery level: ${e.message}');
    }
  }

  /// 带参数的调用
  Future<bool> setBrightness(double level) async {
    final result = await _channel.invokeMethod<bool>(
      'setBrightness',
      {'level': level},
    );
    return result ?? false;
  }
}
```

### Android 侧 (Kotlin)

```kotlin
class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.app/battery"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBatteryLevel" -> {
                        val level = getBatteryLevel()
                        if (level != -1) {
                            result.success(level)
                        } else {
                            result.error("UNAVAILABLE", "Battery level not available", null)
                        }
                    }
                    "setBrightness" -> {
                        val level = call.argument<Double>("level") ?: 0.5
                        // 设置亮度...
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun getBatteryLevel(): Int {
        val batteryManager = getSystemService(BATTERY_SERVICE) as BatteryManager
        return batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }
}
```

### iOS 侧 (Swift)

```swift
@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(
            name: "com.example.app/battery",
            binaryMessenger: controller.binaryMessenger
        )

        channel.setMethodCallHandler { (call, result) in
            switch call.method {
            case "getBatteryLevel":
                let device = UIDevice.current
                device.isBatteryMonitoringEnabled = true
                let level = Int(device.batteryLevel * 100)
                if level >= 0 {
                    result(level)
                } else {
                    result(FlutterError(
                        code: "UNAVAILABLE",
                        message: "Battery level not available",
                        details: nil
                    ))
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
```

---

## EventChannel（事件流）

适用于原生平台持续向 Flutter 推送数据（传感器、蓝牙、位置更新）。

### Flutter 侧

```dart
class AccelerometerService {
  static const _channel = EventChannel('com.example.app/accelerometer');

  /// 返回加速度数据流
  Stream<AccelerometerData> get accelerometerStream {
    return _channel.receiveBroadcastStream().map((event) {
      final map = Map<String, double>.from(event as Map);
      return AccelerometerData(
        x: map['x']!,
        y: map['y']!,
        z: map['z']!,
      );
    });
  }
}

// 在 Widget 中使用
StreamBuilder<AccelerometerData>(
  stream: AccelerometerService().accelerometerStream,
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final data = snapshot.data!;
      return Text('X: ${data.x}, Y: ${data.y}, Z: ${data.z}');
    }
    return const CircularProgressIndicator();
  },
)
```

### Android 侧 (Kotlin)

```kotlin
class AccelerometerPlugin(private val context: Context) :
    EventChannel.StreamHandler {

    private var sensorManager: SensorManager? = null
    private var listener: SensorEventListener? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        val accelerometer = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

        listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent?) {
                event?.let {
                    events?.success(mapOf(
                        "x" to it.values[0].toDouble(),
                        "y" to it.values[1].toDouble(),
                        "z" to it.values[2].toDouble()
                    ))
                }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }

        sensorManager?.registerListener(
            listener, accelerometer, SensorManager.SENSOR_DELAY_UI
        )
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(listener)
        listener = null
    }
}
```

---

## Pigeon（类型安全代码生成）

对于复杂的 Channel 通信，推荐使用 Pigeon 自动生成类型安全的接口代码，避免手写字符串匹配。

```yaml
# pubspec.yaml
dev_dependencies:
  pigeon: ^17.0.0
```

### 定义接口

```dart
// pigeons/battery_api.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/src/platform/battery_api.g.dart',
  kotlinOut: 'android/app/src/main/kotlin/com/example/BatteryApi.g.kt',
  swiftOut: 'ios/Runner/BatteryApi.g.swift',
))

class BatteryInfo {
  final int level;
  final bool isCharging;
  BatteryInfo({required this.level, required this.isCharging});
}

@HostApi()
abstract class BatteryHostApi {
  BatteryInfo getBatteryInfo();
}
```

```bash
dart run pigeon --input pigeons/battery_api.dart
```

---

## 最佳实践

1. **Channel 名称使用反向域名** — 如 `com.example.app/battery`，避免与其他插件冲突
2. **错误处理** — 原生侧始终用 `result.error()` 返回有意义的错误码和消息
3. **线程安全** — Android 的 Channel 回调在主线程，耗时操作需切到后台线程再通过 `result.success()` 返回
4. **优先用现有插件** — 在 [pub.dev](https://pub.dev) 搜索，多数常见需求都有成熟插件
5. **使用 Pigeon** — 超过 2 个方法的 Channel，用 Pigeon 生成类型安全代码

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| Channel 名称拼写不一致 | 方法调用无响应 | 常量定义 Channel 名称 |
| 原生侧忘记处理 `notImplemented` | 调用无响应，无错误提示 | `else -> result.notImplemented()` |
| EventChannel 忘记 `onCancel` 释放 | 传感器/监听器持续运行，耗电 | 在 `onCancel` 中取消注册 |
| 在原生侧阻塞主线程 | UI 卡顿或 ANR | 耗时操作切到后台线程 |
| 传递不支持的类型 | 编解码异常 | 只传递 Platform Channel 支持的基本类型 |
