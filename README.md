# SNKWZ Game Recorder V0.1

[English](README.md) | [简体中文](README_CN.md)

A single-window recording application designed for the Mac mini M2 Pro and USB HDMI capture cards. The interface is in Simplified Chinese and features live preview, game audio monitoring, microphone testing, independent volume and mute controls, local real-time microphone noise reduction, and MP4 recording.

## Running on Mac

Requires Apple Silicon, macOS 14 or later, and the macOS SDK included with Xcode 15 or later. Open a native ARM64 terminal, navigate to the project directory, and run:

```sh
xcodebuild -version
bash scripts/build-macos.sh
bash scripts/run-macos.sh
```

The build output is `build/SNKWZ Game Recorder.app`. The scripts verify the ARM64 architecture and code signature. Local ad hoc signing is used by default, and the generated application can be launched by double-clicking it. If an instance is already running, the run command activates that instance. To restart in a different mode, quit the application from the menu first.

If no capture card is available, run the following command or enable “Simulation Mode” (模拟模式) in the upper-right corner of the window.

```sh
bash scripts/run-macos.sh --simulate
```

Simulation mode uses a dynamic test pattern, a 440 Hz simulated game audio signal, and a 660 Hz simulated microphone signal containing noise and keypress impulses. These signals go through native encoding and MP4 file writing. An orange simulation indicator appears in the window, and the filename contains “模拟” (Simulation).

## Recording

1. Connect the game console and capture card. When launching in real capture mode for the first time, grant camera and microphone permissions. If permissions were previously denied, enable them under **System Settings → Privacy & Security**, then click **Refresh** (刷新).
2. Select the capture device and recording format. **Device Format** (设备格式) displays the capabilities reported by the device, while the recording dropdown offers the formats supported by V0.1. **Measured FPS** (实测 FPS) is calculated from incoming video timestamps.
3. Check the game audio and microphone level meters. If HDMI audio cannot be matched automatically, manually select an input under **Game Audio** (游戏音频). Click **Test** (测试) to measure the microphone's peak level over three seconds. Audio monitoring uses the current macOS sound output device.
4. Confirm the save location and click **Start Recording** (开始录制). The default directory is `~/Movies/SNKWZ`. After stopping, allow the file to finalize, then locate the finished recording in Finder. If a selected device is disconnected during recording, the application attempts to save the content received so far. A new recording can be started after reconnecting the device.

The default recording target is 1920 × 1080 at 60 FPS, using Apple hardware-accelerated H.264 encoding at 20 Mbps in an MP4 container, with a mixed stereo AAC audio track at 48 kHz and 320 kbps. If 1080p at 60 FPS is unavailable, the fallback is indicated. A frame rate of 59.94 FPS is preserved as 59.94 FPS. Actual bitrate varies depending on the encoder and source content.

## Microphone Noise Reduction

**Standard Noise Reduction** (标准降噪) is enabled by default. Other available modes are Off, Light, and Strong. The AI noise reduction toggle allows quick switching between Off and the last-used mode. The noise gate and automatic volume controls can be adjusted independently. Automatic volume enables voice compression and moderate makeup gain, while the limiter controls microphone peaks. Original game audio retains its own volume, mute, monitoring, and mixing signal path.

Click **Test** (测试) in the microphone section, then speak continuously while operating a keyboard or controller for approximately three seconds. Use **Original Audio** (原始声音) and **Noise-Reduced Audio** (降噪声音) to listen to the same input before and after processing. Comparison clips are retained in memory. Playback is suspended during recording to prevent the microphone from picking up the playback audio. The microphone level meter displays the output after processing, gain adjustment, and muting.

RNNoise and its model are bundled with the source code and application. Both building and running the application can be done offline. Synthetic audio tests passed on Windows, covering 480-sample processing, 960-sample latency alignment, four output modes, noise gating, compression, limiting, and fallback in the event of a noise reduction engine error. Voice naturalness, keypress noise suppression, and 30-minute audio/video synchronization remain to be verified on actual Mac hardware.

## Validation Status

- Successfully built, signed, and launched on Apple Silicon running macOS 26.2. Supports macOS 14 or later.
- Both simulated recording and short recordings using an actual AVerMedia Live Gamer Ultra 2.1 capture card produced 1080p H.264 MP4 files with 48 kHz stereo AAC audio.
- RNNoise C regression tests and synthetic mono, stereo, and four-channel PCM tests passed. Swift XCTest requires a full Xcode installation. See the hardware test checklist for long-duration audio/video synchronization and hardware coverage.

[Development and Build Guide](docs/DEVELOPMENT.md) · [Mac Packaging and Retesting](docs/MAC-PACKAGING-20261203.md) · [Hardware Test Checklist](docs/HARDWARE-TEST.md) · [Open-Source Dependencies](docs/OPEN-SOURCE.md)
