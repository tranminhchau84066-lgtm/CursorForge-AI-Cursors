# CursorForge AI · 五合一 17 枚多 DPI 动态鼠标光标套装（v3.0）

一套完整收录 **大肥鱼（DeepSeek 蓝鲸女仆）**、**千问大小姐（Qwen 青花云金汉服）**、**GPT（银紫水晶龙娘）**、**Kimi（月白纯银哥特少女）** 与 **克劳德（Claude 维多利亚学者）** 的 Windows 10/11 桌面鼠标光标全套装。v3.0 新增 **「人物图像一键开关」**：一键开启保留 Q 版人物装饰，一键关闭立即切换为同画风、同配色的纯净版指针，不影响正常使用。

> **素材来源**：本套光标的角色造型与设计参考自抖音创作者 **@沫言.** 的图文作品《当把 AI 形象融入鼠标光标，你将会得到 Deepseek/Claude/GPT/Grok/Kimi/千问的鼠标光标插件！》（[原作品链接](https://v.douyin.com/-5lPKAah9H8/)，发布于 2026-12-27）。本仓库为粉丝向复刻，仅供个人学习交流与桌面美化，与原作者无关；详见文末「素材来源与版权说明」。

- 📦 **开箱即用安装包下载（推荐）**：前往 [Releases v3.0.0](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/tag/v3.0.0) 直接下载五合一总包或任意单角色独立小包（旧版 [v2.0.0](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/tag/v2.0.0) 仍可下载）
- 🌐 **在线实机交互预览与 8× 热点工坊**：[点击在线试用手感、切换人物图像与动静预览](https://tranminhchau84066-lgtm.github.io/CursorForge-AI-Cursors/)

![五套光标人物开关前后对照总览](docs/posters/00_overview_before_after.png)

---

## v3.0 新增：人物图像一键开关

- **一键开启人物图像**：保留原版 10 枚 Q 版人物装饰光标 + 7 枚功能指针（17 个完整槽位 × 动/静双版本）。
- **一键关闭人物图像（纯净指针版）**：10 个含人物槽位立即切换为同画风、同配色、零人物残留的纯净版指针（纯净主箭头、主题问号、徽章加载环、星盘加载动画、纯净 I 型光标、主题钢笔、纯净禁止圈、向上箭头、主题纹章图钉、剪影人员光标）；其余 7 个本来无人物的功能指针（精确选择、四向/垂直/水平/对角缩放、链接选择）继续无缝保留，不影响日常操作。
- **三个切换入口**：桌面可视化控制中心顶部的「一键开启人物图像 / 一键关闭人物图像（纯净指针版）」按钮；根目录双击 `01_一键开启人物图像.bat` / `02_一键关闭人物图像_纯净指针版.bat`；离线工坊 HTML 顶部同样内置开关。切换时自动保留当前角色、光标大小与 17 项动/静偏好。
- **纯净版同样完整**：10 个纯净槽位同样有静态 `.cur` 与动态 `.ani` 双版本、32–128px 多 DPI；Web CSS 附带 `cursors_pure.css`，macOS `.cape` 附带 `*_Pure.cape`。

---

## 核心亮点

- **五位 AI 角色 × 17 个完整 Windows 10/11 光标槽位 × 动/静双版本 = 170 枚含人物光标 + 50 枚纯净指针替换 = 270 枚原生光标**
  完整覆盖正常选择、帮助选择、后台运行、加载中、精确选择、文本选择、手写输入、不可用、四向/垂直/水平/对角缩放、候选选择、链接选择，以及 Windows 10/11 扩展的位置选择（`Pin`）与人员选择（`Person`）。
- **实时调节光标大小（32px – 128px 多 DPI 清晰适配）**
  内置原生 Windows 桌面图形配置中心，滑块或快捷档位（32 / 48 / 64 / 80 / 96 / 128px）点击 0.1 秒实时生效，放大不糊，深浅壁纸皆清透。
- **每个状态单独配置动态（`.ani`）或静态（`.cur`）**
  全部 17 个状态均同时内置多帧物理动效 `.ani` 与多 DPI 静态 `.cur`，既可一键套用「视频默认（4 动 13 静）」「全部动态（17 动）」「全部静态（17 静）」，也可逐项单独勾选开关并自动记住偏好。
- **零 EXE · 免管理员 · 永久快照无损还原**
  全部切换与控制中心均由系统内置 PowerShell 5.1 + 原生 WPF 编写，不含任何 `.exe` 可执行文件，所有源码（[`scripts/CursorForge_Manager.ps1`](scripts/CursorForge_Manager.ps1)、[`scripts/CursorForge_GUI.ps1`](scripts/CursorForge_GUI.ps1)）完全公开可查；首次安装自动永久备份原始光标与原始大小，并把指针复制到 `%LOCALAPPDATA%\CursorForge_AI\`，移走或删掉下载文件夹也不会失效。
- **附赠跨平台与进阶工具**
  每套均附带单文件 **离线 8× 热点校准工坊（HTML）**（支持人物开关预览、像素级精调热点并离线导出多 DPI `.cur`）、**Web CSS 网页光标包**（含人物版 + 纯净版）与 **macOS Mousecape `.cape` 光标包**（含人物版 + 纯净版），以及含人物、纯净指针两张 1920×1080 展示画报。

---

## 一键下载（v3.0.0 开箱即用压缩包）

| 分发包 | 包含内容 | 直接下载 |
| --- | --- | --- |
| **五合一全套开箱总包（推荐）** | 全部 5 位角色 270 枚光标 + 五合一人物开关控制中心 + 一键开关批处理 + 离线工坊 + 全部画报/Web/macOS | [下载五合一总包 (101.7 MB)](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/download/v3.0.0/CursorForge-AI-5in1-FullSuite-v3.0.zip) |
| **01 大肥鱼（DeepSeek 蓝鲸女仆）** | 含人物版 + 纯净指针版全套 + 独立控制中心 + 一键开关脚本 + 离线工坊 + Web/macOS | [下载大肥鱼独立包 (19.2 MB)](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/download/v3.0.0/CursorForge-01-DeepSeek-v3.0.zip) |
| **02 千问大小姐（Qwen 青花云金汉服）** | 含人物版 + 纯净指针版全套 + 独立控制中心 + 一键开关脚本 + 离线工坊 + Web/macOS | [下载千问独立包 (19.5 MB)](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/download/v3.0.0/CursorForge-02-Qwen-v3.0.zip) |
| **03 GPT（银紫水晶龙娘）** | 含人物版 + 纯净指针版全套 + 独立控制中心 + 一键开关脚本 + 离线工坊 + Web/macOS | [下载 GPT 独立包 (18.4 MB)](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/download/v3.0.0/CursorForge-03-GPT-v3.0.zip) |
| **04 Kimi（月白纯银哥特少女）** | 含人物版 + 纯净指针版全套 + 独立控制中心 + 一键开关脚本 + 离线工坊 + Web/macOS | [下载 Kimi 独立包 (18.7 MB)](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/download/v3.0.0/CursorForge-04-Kimi-v3.0.zip) |
| **05 克劳德（Claude 维多利亚学者）** | 含人物版 + 纯净指针版全套 + 独立控制中心 + 一键开关脚本 + 离线工坊 + Web/macOS | [下载克劳德独立包 (17.6 MB)](https://github.com/tranminhchau84066-lgtm/CursorForge-AI-Cursors/releases/download/v3.0.0/CursorForge-05-Claude-v3.0.zip) |

---

## 新手 3 步使用指南（Windows 10 / 11）

1. **先解压压缩包**：下载 `.zip` 后，右键点击并选择「全部解压缩」（请勿直接在压缩包预览窗口中双击 `.bat`）。
2. **开启或关闭人物图像**：
   - 双击 **`00_五合一光标控制中心_人物开关与大小动静.bat`**（单角色独立包则双击 `00_可视化配置中心_xxx_人物开关与动静.bat`），在窗口顶部点击「一键开启人物图像」或「一键关闭人物图像（纯净指针版）」，1 秒生效；同一窗口里还可以切换角色、拖动滑块调大小（32–128px）、逐项配置「动态 ANI / 静态 CUR」；
   - 或直接双击 **`01_一键开启人物图像.bat`** / **`02_一键关闭人物图像_纯净指针版.bat`**，不开窗口也能 1 秒切换。
3. **随时一键还原**：点击控制中心里的「一键还原原始光标与大小」，或双击 **`03_一键还原_原始光标.bat`**，即可从永久快照无损恢复首次安装前的光标与大小。

> **安全提示**：首次双击 `.bat` 时若 Windows SmartScreen 弹出「Windows 已保护你的电脑」蓝色窗口，这是因为本工具为免费开源脚本未购买商业签名。点击「更多信息」→「仍要运行」即可。本仓库不含任何 `.exe`，所有脚本均可用记事本打开查看完整代码。

---

## 全五套光标展示（含人物版 / 纯净指针版）

### 01 · 大肥鱼（DeepSeek Blue Whale Maid）
![大肥鱼含人物展示画报](docs/posters/01_deepseek_on.png)
![大肥鱼纯净指针展示画报](docs/posters/01_deepseek_pure.png)

### 02 · 千问大小姐（Qwen Porcelain Hanfu）
![千问大小姐含人物展示画报](docs/posters/02_qwen_on.png)
![千问大小姐纯净指针展示画报](docs/posters/02_qwen_pure.png)

### 03 · GPT（Silver Crystal Dragon）
![GPT 含人物展示画报](docs/posters/03_gpt_on.png)
![GPT 纯净指针展示画报](docs/posters/03_gpt_pure.png)

### 04 · Kimi（Moonlit Silver Gothic）
![Kimi 含人物展示画报](docs/posters/04_kimi_on.png)
![Kimi 纯净指针展示画报](docs/posters/04_kimi_pure.png)

### 05 · 克劳德（Claude Victorian Scholar）
![克劳德含人物展示画报](docs/posters/05_claude_on.png)
![克劳德纯净指针展示画报](docs/posters/05_claude_pure.png)

---

## 目录结构说明

```text
CursorForge-AI-Cursors/
├── 00_五合一光标控制中心_人物开关与大小动静.bat   # 零 EXE 原生图形控制中心入口（人物开关 + 大小 + 动静）
├── 01_一键开启人物图像.bat                        # 1 秒开启当前角色的人物图像
├── 02_一键关闭人物图像_纯净指针版.bat             # 1 秒关闭人物图像，切为纯净指针版
├── 03_一键还原_原始光标.bat                       # 永久快照一键还原
├── 00_离线8倍热点校准工坊_与全套预览.html         # 单文件离线 8x 热点校准与人物开关预览工坊
├── 00_必读_新手3步使用指南.txt
├── 00_五套光标人物开关前后对照总览.png
├── scripts/
│   ├── CursorForge_Manager.ps1                    # Win32 SPI_SETCURSORSIZE / SPI_SETCURSORS 切换与快照引擎
│   └── CursorForge_GUI.ps1                        # 原生 WPF 桌面可视化配置界面
├── docs/                                          # GitHub Pages 在线预览页与展示画报
├── 01_大肥鱼_DeepSeek_蓝鲸女仆/                   # 含人物版 cursors/animated + static、纯净版 cursors/pure_animated + pure_static、web、macos
├── 02_千问大小姐_Qwen_青花云金汉服/
├── 03_GPT_银紫水晶龙娘/
├── 04_Kimi_月白纯银哥特/
└── 05_克劳德_Claude_维多利亚学者/
```

每套角色目录内包含：含人物版 17 枚静态 `.cur` + 17 枚动态 `.ani`，纯净指针版 10 枚静态 `.cur` + 10 枚动态 `.ani`，`web/`（`cursors.css` + `cursors_pure.css`），`macos/`（含人物版与 `*_Pure.cape`），`scripts/`（本套的 Manager + GUI），以及单套控制中心、一键开关脚本、离线工坊和两张 1920×1080 画报。

---

## 素材来源与版权说明

- **素材来源**：本套光标的角色造型、指针构图与展示设计均来源于抖音创作者 **@沫言.** 的图文作品《当把 AI 形象融入鼠标光标，你将会得到 Deepseek/Claude/GPT/Grok/Kimi/千问的鼠标光标插件！》（发布于 2026-12-27，原作品链接：<https://v.douyin.com/-5lPKAah9H8/>）。
- **制作方式**：20 枚核心动效指针（正常选择、文本选择、不可用、加载中）为对照原作品造型重新绘制的原画；部分静态指针与 4 枚环绕徽章直接提取自原作品的高清展示图；v3.0 的纯净指针版是在原素材基础上去人物化重建的版本。
- **许可范围**：`scripts/` 下的脚本与工具代码采用 MIT License 开源（见 [LICENSE](LICENSE)）；`.cur` / `.ani` / `.cape` / Web CSS 光标成品与展示画报等美术素材**不适用 MIT 许可**，版权归原作者 **@沫言.** 所有。
- 本仓库为非商业的粉丝向复刻与学习交流项目，与原作者无任何关联，请勿将美术素材用于商业用途。如原作者认为本仓库内容不妥，请联系删除。
