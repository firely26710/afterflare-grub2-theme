<div align="center">

# Firefly·Afterflare | 流萤·末光

**GRUB2 / Ventoy 启动主题 · 16:9 + 16:10 · 1080p / 2K**

《崩坏：星穹铁道》流萤·末光 · 非官方同人主题

</div>

> **图片来源说明**：本主题的人物、背景等美术素材**基于《崩坏：星穹铁道》官方图片修改**（对齐、抠图、合成等），并非官方发布。角色与原始美术的版权归米哈游 / HoYoverse 等原权利人所有；详见 [ARTWORK-NOTICE.md](ARTWORK-NOTICE.md)。本仓库与米哈游 / HoYoverse 没有关联。

![Firefly·Afterflare 1080p 预览](previews/preview-1080p.png)

## 特性

- **四套分辨率**：16:9 为 1920×1080 / 2560×1440；16:10 为 1920×1200 / 2560×1600。普通 GRUB2 与 Ventoy 都有 16:10 主题；16:10 使用单独准备的背景，保持 16:9 原画比例，只在底部延伸水面，**人物不会被拉伸**。
- **GRUB2 + Ventoy**：普通 GRUB2 用 `theme.txt`，Ventoy 用 `theme-ventoy.txt`。
- **9 项可见菜单**：一屏显示 9 项；条目超过 9 个时自动出现滚动条。
- **中英双语动态倒计时**：`Booting in %d s` + `%d 秒后自动启动`（GRUB 标准 `__timeout__` 标签）；没有设置 timeout 时自动隐藏。
- **星辉选中条**：由 `source/selection-original.png` 做九宫格，左端带 ▶，右端带星芒；选中 / 未选中文字基线对齐。
- **子菜单、帮助窗、命令行终端**：统一使用深蓝玻璃面板 `terminal_*.png`。
- **字体**：Orbitron + MiSans，转为 GRUB PF2 位图字库（Menu 30/40、Small 22/29/18/24、Orbitron 24/32）。
- **Ventoy 底部统一**：`@VTOY_HOTKEY_TIP@` 热键提示与 Ventoy 版本信息同色、同基线；位置设置写在 `theme-ventoy.txt` 第一行的 `ventoy_left_top_color: "@43%@95%@#8dd6f2@"`，不需要写进 `ventoy.json`。
- **人物修复与新字标**：人物使用官方 2560×1440 原图对齐后整人合成回原背景；右下角使用 1909×824 透明字标。

## 下载

- **推荐**：[GitHub Releases 最新版](https://github.com/firely26710/FireflyAfterflare-grub2-theme/releases/latest)
  - `afterflare-1080p.zip` — 1080p 主题（内含 1920×1200 的 16:10 别名）
  - `afterflare-2k.zip` — 2K 主题（内含 2560×1600 的 16:10 别名）
  - `afterflare-all.zip` — 两套主题 + 预览 + 配置 + 许可 + 安装脚本
- 也可以直接 clone：

~~~bash
git clone https://github.com/firely26710/FireflyAfterflare-grub2-theme.git
~~~

## 安装

### 推荐：交互式安装脚本

两个脚本都会先显示操作摘要并请求确认，修改之前自动备份配置文件。

**Windows（Ventoy U 盘）**：双击 `install.bat`，或在 PowerShell 中运行：

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
~~~

**Linux（Ventoy U 盘 / 本机 GRUB2）**：

~~~bash
sudo bash install.sh
~~~

两个脚本的 Ventoy 菜单都有：

- `1` 自动适配 — 同时安装 16:9（1080p / 2K）和 16:10（1200p / 1600p），由 `resolution_fit` 按屏幕分辨率自动选择
- `2` 只启用 1920×1080（16:9）
- `3` 只启用 2560×1440（16:9）
- `4` 只启用 1920×1200（16:10）
- `5` 只启用 2560×1600（16:10）

Linux 的「本机 GRUB2」菜单还提供 `1920×1200（16:10）` 与 `2560×1600（16:10）`，分别使用 `theme-grub-1920x1200.txt` / `theme-grub-2560x1600.txt` 和 `configs/grub-1200p-snippet.cfg` / `grub-1600p-snippet.cfg`。

Windows 也支持非交互参数：

~~~powershell
powershell -File .\install.ps1 -VentoyRoot "H:\" -Mode auto -Yes
# -Mode 可为 auto / 1080p / 2k / 1200p / 1600p
~~~

- Ventoy 安装只替换 `ventoy.json` 的 `theme` 对象，`control`、`menu_class` 等其他字段保持；原文件备份为 `ventoy.json.afterflare.bak-时间`。
- Linux 菜单 2 用于本机 GRUB2：自动检测 `/boot/grub` 或 `/boot/grub2`，备份并更新 `/etc/default/grub` 与 `/etc/grub.d/40_custom`，然后执行 `update-grub` / `grub2-mkconfig`（需要 `python3`）。
- 脚本不会上传任何东西，也不会改动你的其他主题或 `ventoy.json` 里的其他插件。

### 手动安装：Ventoy

1. 把 `afterflare-1080p` 和 `afterflare-2k` 两个文件夹复制到 U 盘第一分区的 `/ventoy/theme/` 下。
2. 按分辨率把对应的配置作为 `/ventoy/ventoy.json` 的 `theme` 对象（已有 `ventoy.json` 时只合并 `theme`，不要出现两个 `theme` 键；路径需按你的实际目录调整）：

   | 配置 | 用途 | gfxmode |
   |---|---|---|
   | `configs/ventoy-auto.json` | 自动适配：1080p / 2K / 1920×1200 / 2560×1600 | `max` |
   | `configs/ventoy-1080p.json` | 1920×1080（16:9） | `1920x1080` |
   | `configs/ventoy-2k.json` | 2560×1440（16:9） | `2560x1440` |
   | `configs/ventoy-1200p.json` | 1920×1200（16:10） | `1920x1200` |
   | `configs/ventoy-1600p.json` | 2560×1600（16:10） | `2560x1600` |

3. 重启进入 Ventoy。

> 一定要用 `theme-ventoy.txt`；`theme.txt` 是普通 GRUB2 用的，底部烘焙了 Enter/e/c/Tab 提示。只改主题文件而不写 `ventoy.json` 的 `theme` 项，Ventoy 不会启用它。

### 手动安装：普通 GRUB2（Ubuntu / Debian 为例）

1. 复制主题：

~~~bash
sudo mkdir -p /boot/grub/themes
sudo cp -r afterflare-1080p /boot/grub/themes/
~~~

2. 在 `/etc/default/grub` 中加入：

~~~text
GRUB_THEME="/boot/grub/themes/afterflare-1080p/theme.txt"
GRUB_GFXMODE="1920x1080,auto"
~~~

3. 把 `configs/grub-1080p-snippet.cfg` 的内容附加到 `/etc/grub.d/40_custom`（自带的 `exec tail -n +3 $0` 之后）；它包含 `loadfont` 和 `set theme=...`。然后运行 `sudo update-grub` 并重启。2K 版换成 `afterflare-2k` 和 `configs/grub-2k-snippet.cfg`，`GRUB_GFXMODE` 改为 `2560x1440,auto`。
   16:10：1920×1200 用 `afterflare-1080p/theme-grub-1920x1200.txt`、`configs/grub-1200p-snippet.cfg`、`GRUB_GFXMODE="1920x1200,auto"`；2560×1600 用 `afterflare-2k/theme-grub-2560x1600.txt`、`configs/grub-1600p-snippet.cfg`、`GRUB_GFXMODE="2560x1600,auto"`。

> **GRUB2 的 PF2 字体必须手动加载。** 先用 `loadfont` 加载该分辨率 `fonts/` 下的 4 个 PF2（`menu30/40`、`small22/29`、`orbitron24/32`、`small18/24`），再 `set theme`。上述片段已经写好。
>
> 16:10 的普通 GRUB2 入口是 `theme-grub-1920x1200.txt` / `theme-grub-2560x1600.txt`，背景是 `background-1920x1200.png` / `background-2560x1600.png`（底部烘焙 GRUB 的 Enter/e/c/Tab 提示）。不要拿 Ventoy 的 `theme-1920x1200.txt` / `theme-2560x1600.txt` 给 GRUB2 用。

## 验证（QEMU）

- QEMU 11.1.4 + OVMF：GNU GRUB 2.14 UEFI 1920×1080 实际启动主题，菜单、选中条、字体、动态倒计时、方向键切换均正常。
- QEMU 11.1.4（BIOS）+ Ventoy 1.1.19 1920×1080：`theme-ventoy.txt` 加载、`@VTOY_HOTKEY_TIP@` 显示、选中条与字体正常。
- QEMU 11.1.4 + OVMF：GNU GRUB 2.14 UEFI 下 1920×1200 / 2560×1600 的 **GRUB2 16:10 主题**实测通过（`theme-grub-1920x1200.txt` / `theme-grub-2560x1600.txt`）：16:10 背景、菜单字体、双语倒计时、烘焙的 GRUB 底部提示正常，人物无拉伸。
- 2026-12-25 用安装脚本 auto 模式更新 U 盘后，在 UEFI QEMU（OVMF，64 MB VGA）中分别以 `gfxmode=2560x1600` 与 `1920x1200` 实测：`resolution_fit` 分别命中 `theme-2560x1600.txt` / `theme-1920x1200.txt`；16:10 新背景人物比例正常，热键提示贴底并与 Ventoy 版本信息同基线。
- 实测中修复的兼容点：GRUB 全局属性（`terminal-border` 等）必须加引号；Ventoy 的 `ventoy_left_top_color` 百分比必须写整数（当前 `43%@95%@`）。

### Ventoy 16:10 实测截图（更新后的 U 盘）

<p align="center">
  <a href="previews/qemu-ventoy-2560x1600-actual.png"><img src="previews/qemu-ventoy-2560x1600-actual.png" width="49%" alt="Ventoy 2560x1600 UEFI QEMU 实测"></a>
  <a href="previews/qemu-ventoy-1920x1200-actual.png"><img src="previews/qemu-ventoy-1920x1200-actual.png" width="49%" alt="Ventoy 1920x1200 UEFI QEMU 实测"></a>
</p>

左：2560×1600 ｜ 右：1920×1200（Ventoy UEFI、16:10 新背景、更新后的 U 盘；为停住 10 秒倒计时，截图前按过一次方向键，因此画面中不显示倒计时文字）。

### GRUB2 16:10 实测截图（UEFI）

<p align="center">
  <a href="previews/qemu-grub-1920x1200-actual.png"><img src="previews/qemu-grub-1920x1200-actual.png" width="49%" alt="GRUB2 1920x1200 UEFI QEMU 实测"></a>
  <a href="previews/qemu-grub-2560x1600-actual.png"><img src="previews/qemu-grub-2560x1600-actual.png" width="49%" alt="GRUB2 2560x1600 UEFI QEMU 实测"></a>
</p>

左：1920×1200 ｜ 右：2560×1600（GNU GRUB 2.14 UEFI + `theme-grub-*.txt` 与 16:10 GRUB 背景；底部 Enter / e / c / Tab 提示是烘焙在背景里的，顶部倒计时由 GRUB 动态显示）。

更多预览与验证图在 `previews/`：`preview-1080p.png`、`preview-2k.png`、`preview-1080p-ventoy-zh.png`、`preview-1080p-ventoy-en.png`、`preview-2k-ventoy-en.png`、`preview-1080p-scroll.png`、`preview-1080p-help.png`，以及 `qemu-grub-1080p-actual.png`、`qemu-grub-1080p-selection.png`、`qemu-grub-1920x1200-actual.png`、`qemu-grub-2560x1600-actual.png`、`qemu-ventoy-1080p-actual.png`、`qemu-ventoy-1920x1200-actual.png`、`qemu-ventoy-2560x1600-actual.png`。

## 仓库结构

~~~text
.
├─ afterflare-1080p/     # 1920×1080 主题 + 1920×1200 的 16:10 资源
├─ afterflare-2k/        # 2560×1440 主题 + 2560×1600 的 16:10 资源
├─ configs/              # Ventoy JSON（auto / 1080p / 2K / 1200p / 1600p）与 GRUB 片段
├─ previews/             # 预览图与 QEMU 实机验证截图
├─ source/               # 原始素材：背景、官方原图、选中条、透明字标
├─ licenses/             # Orbitron OFL 与 MiSans 许可
├─ install.sh            # Linux 交互式安装脚本（Ventoy / GRUB2）
├─ install.ps1           # Windows 交互式 Ventoy 安装脚本
├─ install.bat           # Windows 双击入口
├─ ARTWORK-NOTICE.md     # 图片来源与版权说明
├─ README.md
├─ LICENSE               # MIT（主题配置与文案；字体/美术除外）
└─ .gitignore            # _work/ 与 dist/ 不入库
~~~

每个分辨率文件夹含：`theme.txt` / `theme-ventoy.txt`、背景图、`select_*.png` / `item_*.png` 九宫格选中条、`scrollbar_*.png`、`terminal_*.png`、`fonts/*.pf2`、字体许可副本。普通 GRUB2 的 16:10 入口是 `theme-grub-1920x1200.txt` / `theme-grub-2560x1600.txt`，背景是 `background-1920x1200.png` / `background-2560x1600.png`（底部烘焙 GRUB 提示）；Ventoy 的 16:10 入口是 `theme-1920x1200.txt` / `theme-2560x1600.txt`，背景是 `background-ventoy-1920x1200.png` / `background-ventoy-2560x1600.png`。

## 注意事项 / FAQ

- **16:10**：Ventoy 通过 `resolution_fit` 按路径中的 `WxH` 匹配 `theme-1920x1200.txt` / `theme-2560x1600.txt`；普通 GRUB2 在安装菜单里选 1920×1200（16:10）或 2560×1600（16:10），或手动用 `theme-grub-*.txt`。其他分辨率可在 Ventoy 的 F5 → Theme Select 里手动选一个最接近的布局。
- **热键提示位置**：Ventoy 热键标签 `top = "94%+1"`（相对高度）；16:10 和普通 16:9 下都贴底。Ventoy 版本信息的位置和颜色由 `theme-ventoy.txt` 第一条 `ventoy_left_top_color` 设置——`ventoy.json` 里不要再写 `ventoy_left` / `ventoy_top` / `ventoy_color`。
- **倒计时不显示？** 需要 `set timeout=N`；两条 `id = "__timeout__"` 标签初始 `visible=false`，没有 timeout 是正常隐藏。Ventoy 默认没有 timeout。
- **滚动条什么时候出现？** 一屏 9 项；总数多于 9 时出现。1080p `height=630`、2K `height=846`。
- **缺字或方框？** 先确认该分辨率的 4 个 PF2 已用 `loadfont` 加载，再 `set theme=...`。
- **`theme.txt` 与 `theme-ventoy.txt` 都要改**：调整字号或位置时两份配置对应修改。
- **官方原图只用于人物修复**：`source/official-original-2560x1440.webp` 是对齐、抠图用的参考原图，不是整幅背景；`source/background-original.png` 才是主题底图。16:10 背景由它底部延伸得到。
- **帮助窗示例**：`preview-1080p-help.png` 的文字是示意，实际帮助由 GRUB 显示。
- 角色与原始美术素材版权归米哈游等原权利人所有；本主题为非官方同人作品，请勿商用再分发。

## 字体与许可

- **Orbitron** — © 2018 The Orbitron Project Authors，SIL Open Font License 1.1；见 `licenses/OFL-Orbitron.txt`。
- **MiSans** — © Xiaomi（北京小米移动软件有限公司），《MiSans 字体知识产权许可协议》免费商用；见 `licenses/MiSans-license.pdf`，官方页面：<https://hyperos.mi.com/font>。本主题使用了转换为 GRUB PF2 的 MiSans 位图字库。
- 主题配置、文案与仓库内的原创部分：MIT，见 `LICENSE`。字体与角色 / 美术素材按各自许可及权利归属。
- 本仓库不是米哈游 / HoYoverse 官方项目；完整素材来源见 [ARTWORK-NOTICE.md](ARTWORK-NOTICE.md)。

## English

**Firefly·Afterflare | 流萤·末光** is an unofficial fan theme for GRUB2 and Ventoy, based on *Honkai: Star Rail*. It includes four resolution variants: 1920×1080 and 2560×1440 (16:9), plus 1920×1200 and 2560×1600 (16:10, both GRUB2 and Ventoy). The 16:10 backgrounds preserve the 16:9 artwork without stretching the character. The menu shows 9 items with scrolling, a bilingual timeout label, Orbitron + MiSans PF2 fonts, and a unified Ventoy hotkey/version-info footer. Install with `install.ps1` (Windows) or `install.sh` (Linux), or manually with the configs in `configs/`. See English-friendly filenames in `previews/` and [ARTWORK-NOTICE.md](ARTWORK-NOTICE.md) for image credits.

## Credits

- Character / original artwork: 《崩坏：星穹铁道》 流萤·末光 — miHoYo / HoYoverse. Theme artwork is modified from official artwork; unofficial fan work.
- Fonts: The Orbitron Project Authors (SIL OFL 1.1) · Xiaomi MiSans.
- Built with Python, Pillow, fontTools, FreeType and rembg; validated on QEMU with GNU GRUB 2.14 UEFI and Ventoy 1.1.19 BIOS/UEFI.
