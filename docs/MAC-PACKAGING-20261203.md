# SNKWZ Game Recorder V0.1 Mac 封装验收

2026-12-03（日本时间），Apple Silicon、macOS 26.2 (25C56)、macOS SDK 15.4、Apple Swift 6.1。

- 从 `ps5模拟器/SNKWZ-Game-Recorder` 执行 `bash scripts/build-macos.sh`。原生 Release 构建通过。编译器报告设备枚举 API 弃用及 SwiftUI Binding 的 Sendable 警告。
- 交付包为同级目录的 `ps5模拟器/SNKWZ Game Recorder.app`。交付副本通过严格本机临时签名校验、ARM64 架构和 Info.plist 检查。RNNoise 许可证与源码随附许可证相同。最低系统为 macOS 14。
- 通过交付包的模拟模式启动，预览显示实测 60.0 FPS，界面完成开始、停止和保存。样片位于 `~/Movies/SNKWZ/SNKWZ-模拟_2026-12-03_22-08-11_AC04A6BC.mp4`。
- 使用 `tests/inspect-mp4.swift` 读取样片。时长 4.2 秒，H.264 视频 1920 × 1080，轨道帧率约 59.29 FPS，48 kHz 双声道 AAC，报告的音视频轨道起止差为 0.0 秒。
- RNNoise C 回归及故障回退通过，脉冲主响应位于第 960 个采样点。
- `xcrun swift test` 在导入 XCTest 时停止。本机 Command Line Tools 缺少 XCTest。
- GC553G2 及 PS5 实机采集、真实声音和长录同步待验证。

## 真实设备启动闪退修复

- 旧版的 22:08:33、22:10:19、22:10:21 三份崩溃报告均指向 `AudioNormalizer.convert(_:) → AVAudioPCMBuffer.init`。本机 AVerMedia Live Gamer Ultra 2.1 音频输入报告四声道。Core Media 的 PCM 格式描述未提供可用于构造该 AVAudioFormat 的声道布局。
- 从 PCM 流描述构造可失败的 AVAudioFormat 初始化，对多声道提供离散布局并取前两个声道用于立体声输出。单声道继续复制到左右两路。
- 原生合成测试覆盖无声道标签的 1、2、4 声道 48 kHz PCM。检查四声道保留前两个声道，及输入切换时转换器重建。运行命令如下。

  ```sh
  bash scripts/build-macos.sh
  recorder_bin="$(xcrun swift build -c release --arch arm64 --show-bin-path)"
  xcrun swiftc -I "$recorder_bin/Modules" \
    "$recorder_bin/RecorderCore.build/RecordingPolicy.swift.o" \
    src/App/AudioCapture.swift tests/check-pcm-input.swift -o build/check-pcm-input
  build/check-pcm-input
  ```

- 覆盖顶层交付包后签名校验通过。签名更新后用户重新授予摄像头和麦克风权限。正常模式识别 Live Gamer Ultra 2.1 的视频和音频，预览实测约 30 FPS。成功启动、停止并保存 2.19 秒实机 MP4，1920 × 1080 H.264，轨道约 29.75 FPS，48 kHz 双声道 AAC。样本路径为 `~/Movies/SNKWZ/SNKWZ_2026-12-03_22-12-01_D1BE5AE7.mp4`。应用保持运行，未发现新崩溃报告。试录期间音频电平为零，带声音的 HDMI 内容和长时同步仍待检验。

## 应用图标

加入 `AppIcon.icns`，包含 16 至 512 点及 Retina 规格。打包脚本在签名前安装资源。顶层交付包通过严格签名、图标声明和 ICNS 解包检查。
