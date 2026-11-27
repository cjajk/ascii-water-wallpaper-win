# ASCII 水面壁纸 · Windows 桌面版

把一块活的 ASCII 水面做成 **Windows 真正的桌面壁纸**：水纹在图标底下流动，锦鲤成群游过，时间用字符浮在屏幕中央。不是播放器，不是视频，而是挂在桌面层上的一个 WebView2 窗口。鼠标划过水面会起涟漪，点一下鱼群惊散。

> 与 `dsh-ascii-water-wallpaper`（DSH 桌面壳插件）同源，但这是独立的 Windows 原生实现：一个 exe + 一个 html 就能跑。

## 直接体验

不用装东西，先在浏览器全屏看效果（F11 全屏）：

- 壁纸页面：<https://aka.doubaocdn.com/s/VJK8FOROAU>
- 效果预览图：<https://aka.doubaocdn.com/s/Zq3WMiJ6ok>

## 安装

1. 解压发布包，进入 `bin` 目录，双击 `ASCII水面壁纸.exe`。
2. 壁纸立刻铺满桌面，不抢焦点、不进 Alt+Tab、任务栏不显示。
3. 托盘菜单：重载页面 / 切换时钟（关 / 时:分 / 时:分:秒）/ 退出。
4. 命令行 `ASCII水面壁纸.exe --stop` 也可以退出。

系统要求：Windows 10/11 x64。WebView2 Runtime 一般系统自带，缺失时装一次 Evergreen Runtime 即可。

## 交互

| 操作 | 效果 |
| --- | --- |
| 移动光标 | 拖出涟漪带，水面时钟的字被拨开 |
| 单击 | 冲击涟漪 + 鱼群惊散 |
| 长按 320 ms | 投饵（最多 3 颗） |
| 长按后拖动 | 引鱼，鱼群绕光标游 |
| 光标静止 | 呼吸式小涟漪 |

只在桌面空白处响应，光标落在应用窗口或图标上时不产生涟漪。

## 性能

在 2560×1600 / 150% 缩放、16 逻辑核的机器上实测（单核百分比）：

| 状态 | 帧率 | CPU |
| --- | --- | --- |
| 深度空闲 | 12 | 26% |
| 静止 | 30 | 44% |
| 交互 | 60 | 77% |

关键取舍：三角函数换成 2048 项 LUT；水纹每层颜色串预计算；`drawWater` 从 7.67 ms 压到 5.13 ms，整帧 12.59 ms 降到 8.93 ms；关闭 Chromium 原生遮挡计算以解除 60 Hz 全屏合成；省电三档（前台全屏暂停、60 秒无操作降 12 帧、电池供电 20 帧）。

## 它是怎么挂上去的

```
FindWindow("Progman", "Program Manager")
  → FindWindowEx(progman, "WorkerW")
  → SetParent(自己的窗口)
  → SetWindowPos(HWND_BOTTOM)
```

几个必须踩对的坑：

- 挂载目标是 `Progman` 的直接子 `WorkerW`，不能是那些 `vis=0` 的隐藏 WorkerW，挂上去什么都不显示。
- 窗口要清掉 `WS_CHILD`、加 `WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW`，否则会抢焦点或浮在图标上面。
- 进程开头必须 `SetProcessDpiAwarenessContext(-4)`，否则 150% 缩放下窗口只有 1707×1067，壁纸缩在左上角一块。
- 光标坐标换算：`GetCursorPos` → `ScreenToClient` → 除以 DPI 缩放，才等于页面里的 CSS 坐标。
- 单实例 Mutex 必须挂在静态字段上。写成局部变量会被 GC 回收，锁失效，两个进程同时跑，耗电翻倍。

有的 Win11 版本会把 `SHELLDLL_DefView` 和 `WorkerW` 一起塞进 `Progman` 里，此时 DefView 的壁纸会盖住 WorkerW，需要按版本判断挂载目标。

## 编译

需要 .NET Framework 4.0 的 `csc.exe`（系统自带）+ 三个 WebView2 DLL（见发布包 `bin`）：

```powershell
.\build.ps1
```

## 目录

```
bin/            ASCII水面壁纸.exe + WebView2 DLL
wallpaper.html  水纹 / 锦鲤 / 水面时钟页面
src/            壳的 C# 源码（桌面挂载、托盘、省电档位）
build.ps1       一键编译
```

## License

MIT
