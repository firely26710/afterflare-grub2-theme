<div align="center">

# Firefly·Afterflare | 流萤·末光

**GRUB2 / Ventoy 启动主题 · 1920×1080 + 2560×1440**

**16:10 适配：1920×1200 / 2560×1600（单独背景，人物不拉伸）**

《崩坏：星穹铁道》流萤·末光（Firefly · Afterflare）非官方同人主题

</div>

> **图片来源说明**：本主题的人物、背景等美术素材**基于《崩坏：星穹铁道》官方图片修改**（对齐、抠图、合成等），并非官方发布，版权归米哈游 / HoYoverse 等原权利人所有。详见 [ARTWORK-NOTICE.md](ARTWORK-NOTICE.md)。

![Afterflare 1080p 预览](previews/preview-1080p.png)

## 特性

- **双分辨率 + 16:10**：1920×1080 与 2560×1440 独立渲染（2K 版不是把 1080p 简单拉大）；另提供 16:10 的 1920×1200 / 2560×1600（使用专门的 16:10 背景，只在底部延伸水面，人物不拉伸）。
- **双平台**：普通 GRUB2 用 `theme.txt`，Ventoy 用 `theme-ventoy.txt`。
- **人物修复（官方原图）**：用 2560×1440 官方原图经 SIFT + ECC 对齐、isnet-anime 整人抠图后，替换回原背景里的人物（含头发、服装与光翼）；原背景构图保持不变，不是把整个背景换成官方图。
- **右下角新字标**：换成用户重新抠的 1909×824 透明 PNG（无损原图，已存为 `source/wordmark-cutout.png`）；右边距 66、底对齐 y=1075，使用 440px 宽并加贴字形的柔和阴影。
- **9 项可见菜单**：一屏显示 9 项；条目超过 9 个时自动出现滚动条。
- **中英双语动态倒计时**：`Booting in %d s · %d 秒后自动启动`，用 GRUB 标准 `__timeout__` 标签；没有 timeout 时自动隐藏。
- **星辉选中条**：由 `source/selection-original.png` 做九宫格，左端带 ▶，右端带星芒；选中/未选中文字基线对齐。
- **子菜单、帮助窗、命令行终端**：深蓝玻璃面板 `terminal_*.png`。
- **字体**：Orbitron + MiSans，转成 GRUB PF2 位图字库（Menu 30/40、Small 22/29、Small 18/24、Orbitron 24/32）。
- **Ventoy 底部统一**：`@VTOY_HOTKEY_TIP@` 热键提示与 Ventoy 版本信息同色同基线；位置与颜色写在 `theme-ventoy.txt` 第一行的 `ventoy_left_top_color: "@43%@95%@#8dd6f2@"`，不需要写进 `ventoy.json`。
- **Ventoy 兼容性修正**：`ventoy_left_top_color` 里的百分比必须写整数（94.8% 会让 Ventoy 1.1.19 double free 崩溃）；当前为 95%。

## 下载

- **推荐**：到 [GitHub Releases](https://github.com/firely26710/afterflare-grub2-theme/releases/latest) 下载 zip：
  - `afterflare-1080p.zip` — 1080p 主题包
  - `afterflare-2k.zip` — 2K 主题包
  - `afterflare-all.zip` — 全部内容（两套主题 + 预览 + 配置 + 许可）
- 或者 `git clone https://github.com/firely26710/afterflare-grub2-theme.git`

## 交互式安装脚本（Windows / Linux）

仓库根目录附带两个交互脚本；会先显示操作摘要并向你确认，修改前自动备份配置文件。

### Windows（Ventoy U盘）

双击 `install.bat`，或在 PowerShell 里执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

- 自动查找带 `\ventoy\ventoy.json` 的 Ventoy 分区（找不到时会让你输入盘符）。
- 可选自动适配（同时装入 16:9 + 16:10，启用 `resolution_fit`）、或单独启用 1080p / 2K / 1200p / 1600p。
- 只替换 `ventoy.json` 的 `theme` 对象，`control`、`menu_class` 等其他字段保持；原文件备份为 `ventoy.json.afterflare.bak-时间`。
- 非交互用法：`powershell -File .\install.ps1 -VentoyRoot "H:\" -Mode auto -Yes`（`-Mode` 可为 `auto` / `1080p` / `2k` / `1200p` / `1600p`）。
- Windows 版仅用于 Ventoy；原生 GRUB2 请用 Linux 脚本。

### Linux（Ventoy U盘 / 本机 GRUB2）

```bash
sudo bash install.sh
```

- 菜单 1：安装到 Ventoy U盘。自动在 `/media`、`/run/media`、`/mnt` 下查找 Ventoy 分区（也可手动输入挂载点），可选自动分辨率 / 1080p / 2K / 1200p / 1600p（1200p=1920×1200，1600p=2560×1600，均为 16:10）。
- 菜单 2：安装到本机 GRUB2：自动检测 `/boot/grub` 或 `/boot/grub2`，备份并更新 `/etc/default/grub` 与 `/etc/grub.d/40_custom`，然后执行 `update-grub` / `grub2-mkconfig`。
- 需要 `python3`（用于安全修改 JSON 和 GRUB 配置）。
- 脚本不会上传任何东西，也不会改动你的其他主题或 `ventoy.json` 里的其他插件；所有修改前都有时间戳备份。

## 快速安装（Ventoy）

1. 把 `afterflare-1080p` 和 `afterflare-2k` 两个文件夹都复制到 U 盘（第一分区）的 `/ventoy/theme/` 下（保留文件夹本身）：

   ```text
   /ventoy/theme/afterflare-1080p/
   /ventoy/theme/afterflare-2k/
   ```

2. 选一个分辨率，把对应 JSON 内容作为 `/ventoy/ventoy.json`：

   - 1080p → `configs/ventoy-1080p.json`（`gfxmode = 1920x1080`）
   - 2K → `configs/ventoy-2k.json`（`gfxmode = 2560x1440`）

   如果已有 `ventoy.json`，只把其中的 `theme` 对象合并进去，不要出现两个 `theme` 键；也可以用 VentoyPlugson 的 Theme Plugin 填同样内容。

3. 重启进入 Ventoy。

> 一定要用 `theme-ventoy.txt`。`theme.txt` 是普通 GRUB2 用的，底部烘焙了 GRUB 的 Enter/e/c/Tab 提示。另外只改主题文件而不写 `ventoy.json` 的 `theme` 项，Ventoy 不会启用它。

## 快速安装（普通 GRUB2，Ubuntu / Debian 为例）

1. 复制主题到 `/boot/grub/themes/`：

   ```bash
   sudo mkdir -p /boot/grub/themes
   sudo cp -r afterflare-1080p /boot/grub/themes/
   ```

2. 编辑 `/etc/default/grub`，加入：

   ```text
   GRUB_THEME="/boot/grub/themes/afterflare-1080p/theme.txt"
   GRUB_GFXMODE="1920x1080,auto"
   ```

3. 把 `configs/grub-1080p-snippet.cfg` 的内容附加到 `/etc/grub.d/40_custom`（文件自带的 `exec tail -n +3 $0` 之后），它包含 `loadfont` 行与 `set theme=...`。片段使用 `$prefix`（通常 `/boot/grub`），如果你的发行版不同请改路径。

   ```bash
   sudo cat configs/grub-1080p-snippet.cfg | sudo tee -a /etc/grub.d/40_custom
   sudo update-grub
   ```

4. 重启。

2K 安装同理：路径换成 `afterflare-2k`，`GRUB_GFXMODE` 改为 `2560x1440,auto`，片段用 `configs/grub-2k-snippet.cfg`。

> **重要**：GRUB 的 PF2 字体不会从 `theme.txt` 自动加载。必须先用 `loadfont` 加载该分辨率 `fonts/` 下的 4 个 PF2（`menu30/40`、`small22/29`、`orbitron24/32`、`small18/24`），再 `set theme=...`。片段里已经写好。

## 仓库结构

```text
.
├─ afterflare-1080p/   # 1920×1080 完整主题（GRUB2：theme.txt；Ventoy：theme-ventoy.txt）
├─ afterflare-2k/      # 2560×1440 完整主题
├─ configs/            # Ventoy JSON 与 GRUB 的 loadfont/theme 片段
├─ previews/           # 预览图 + QEMU 实机验证截图
├─ source/             # 原始素材：背景（人物已修）、官方原图、选中条、用户新抠的透明字标
├─ licenses/           # Orbitron OFL 与 MiSans 许可
├─ install.sh          # Linux 交互式安装脚本（Ventoy / GRUB2）
├─ install.ps1 / install.bat  # Windows 交互式 Ventoy 安装脚本
├─ README.md
├─ LICENSE             # MIT（主题配置与文案；字体/美术除外）
└─ .gitignore          # _work/ 与 dist/ 不入库
```

每个分辨率文件夹包含：

- `theme.txt` / `theme-ventoy.txt` — 两版主题配置
- `background.png` / `background-ventoy.png` — 两版背景
- `select_*.png` / `item_*.png` — 九宫格选中条与透明 item 底板（保证行距/基线）
- `scrollbar_*.png` — 滚动条
- `terminal_*.png` — 帮助窗 / 命令行面板
- `fonts/*.pf2` — PF2 字库
- `licenses/` — 字体许可副本

## 预览

- [GRUB2 · 1080p](previews/preview-1080p.png) / [2K](previews/preview-2k.png)
- [Ventoy · 1080p 中文热键](previews/preview-1080p-ventoy-zh.png) / [英文热键](previews/preview-1080p-ventoy-en.png) / [2K](previews/preview-2k-ventoy-en.png)
- [Ventoy · 2560×1600 实际启动截图（QEMU UEFI）](previews/qemu-ventoy-2560x1600-actual.png)
- [Ventoy · 1920×1200 实际启动截图（QEMU UEFI）](previews/qemu-ventoy-1920x1200-actual.png)
- [滚动条（12 项、显示 9 项）](previews/preview-1080p-scroll.png)
- [帮助窗样式（示意）](previews/preview-1080p-help.png)

<details>
<summary>更多截图：QEMU 实机验证</summary>

![GRUB2 实机](previews/qemu-grub-1080p-actual.png)
![GRUB2 方向键切换](previews/qemu-grub-1080p-selection.png)
![Ventoy 实机](previews/qemu-ventoy-1080p-actual.png)

</details>

预览图由同一套字体、切片和坐标合成；真正在 GRUB 里的中文是 1-bit 位图字形，边缘会比预览略硬。

## 已验证

- QEMU 11.1.4 + OVMF：GNU GRUB 2.14 UEFI 1920×1080 实际启动主题，菜单、选中条、字体、动态倒计时、方向键切换均正常。
- QEMU 11.1.4（BIOS）+ Ventoy 1.1.19 1920×1080：`theme-ventoy.txt` 加载正常，`@VTOY_HOTKEY_TIP@` 正常显示，选中条与字体正常。
- 换用用户新字标并重新生成后，又在 QEMU 11.1.4 里复测了 GRUB 2.14 UEFI 与 Ventoy 1.1.19 BIOS 的 1080p 启动（上方三张实机截图即最新结果）。
- 2026-12-25 用 installer 的 auto 模式更新 U 盘后，在 UEFI QEMU（OVMF，64 MB VGA）中分别以 `gfxmode=2560x1600` 与 `1920x1200` 实测：`resolution_fit` 分别命中 `theme-2560x1600.txt` / `theme-1920x1200.txt`；16:10 新背景的人物比例正常，热键贴底并与 Ventoy 版本信息同基线。见下方截图。
- 实测遇到并修复：GRUB 全局属性（`terminal-border` 等）的值必须加引号；Ventoy 的 `ventoy_left_top_color` 百分比不能写小数（当前用 `43%@95%`）。

### 16:10 QEMU 实测截图（更新后的 U 盘）

<p align="center">
  <a href="previews/qemu-ventoy-2560x1600-actual.png"><img src="previews/qemu-ventoy-2560x1600-actual.png" width="49%" alt="Ventoy 2560x1600 UEFI QEMU 实测"></a>
  <a href="previews/qemu-ventoy-1920x1200-actual.png"><img src="previews/qemu-ventoy-1920x1200-actual.png" width="49%" alt="Ventoy 1920x1200 UEFI QEMU 实测"></a>
</p>

左：2560×1600 ｜ 右：1920×1200（均为 Ventoy UEFI、16:10 新背景、更新后的 U 盘；为停止 10 秒倒计时，截图前按过一次方向键，所以画面中不显示倒计时文字。）

## 注意事项 / FAQ

- **倒计时不显示？** 主题使用两条 `id = "__timeout__"` 标签，初始 `visible=false`，只有配置里 `set timeout=N` 才由 GRUB 动态显示；没有 timeout 就隐藏是正常行为。Ventoy 默认没有 timeout。
- **滚动条什么时候出现？** 一屏 9 项；总数多于 9 时出现。公式是 `(height + item_spacing - 2*item_padding - 上下padding) / (item_height + item_spacing)`，1080p `height=630`、2K `height=846`。
- **非标准分辨率（2560×1600 等）**：Ventoy 热键标签的 `top` 已改成相对值 `"94%+1"`（不再用写死像素的 1355/1017），高度变化时仍贴底并与版本信息同一基线。`resolution_fit` 另外支持 `afterflare-2k/theme-2560x1600.txt`（16:10 用 2K 布局）和 `afterflare-1080p/theme-1920x1200.txt`（16:10 用 1080p 布局）。 16:10 版使用单独生成的 background-ventoy-2560x1600.png / background-ventoy-1920x1200.png：画面保持 16:9 原比例，只在底部延伸水面（不是把 16:9 背景硬拉伸），人物不会被拉长。
- **Ventoy 版本信息和热键提示**：位置与颜色写在 `theme-ventoy.txt` 的**第一行**（不能在它前面加空行/注释/BOM）：`ventoy_left_top_color: "@43%@95%@#8dd6f2@"`。Ventoy 打开主题时会解析它并设置 `VTLE_LFT/VTLE_TOP/VTLE_CLR`，所以 **`ventoy.json` 里不要再写 `ventoy_left` / `ventoy_top` / `ventoy_color`**。热键标签用 MiSans Small 18（2K: 24），同色同基线。**不要改成 `94.8%` 等小数**，Ventoy 1.1.19 可能崩溃。
- **普通 GRUB2 与 Ventoy 提示不同**：GRUB2 版底部是烘焙的 `Enter / e / c / Tab`；Ventoy 版只有 `@VTOY_HOTKEY_TIP@` 动态标签，由 Ventoy 按当前语言显示 `L / F1–F6`。
- **缺字或方框**：先确认 `loadfont` 的 4 个 PF2 已加载（且与分辨率对应），再 `set theme=...`。
- **`theme.txt` 与 `theme-ventoy.txt` 都要改**：如果调字号/位置，两份配置都要改。
- **2K 背景**：由修复后的 1672×941 原图 Lanczos 放大 1.53 倍并轻锐化。
- **官方原图只用于人物修复**：`source/official-original-2560x1440.webp` 是对齐+抠图用的参考原图，没有当作全幅背景铺进主题；`source/background-original.png` 才是主题的原始背景。
- **帮助窗示例**：`preview-1080p-help.png` 里的文字是示意，真实帮助内容由 GRUB 显示。
- 角色与原始美术素材版权归米哈游等原权利人所有；本主题为非官方同人作品，请勿商用再分发。

## 字体与许可

- **Orbitron** — © 2018 The Orbitron Project Authors，SIL Open Font License 1.1，见 `licenses/OFL-Orbitron.txt`。
- **MiSans** — © Xiaomi（北京小米移动软件有限公司），《MiSans 字体知识产权许可协议》免费商用。见 `licenses/MiSans-license.pdf`；官方页面 <https://hyperos.mi.com/font>。本主题特别注明使用了 MiSans 字体，并已转换为 GRUB 的 PF2 位图格式。
- 主题配置、文案与仓库内的原创部分：MIT，见 `LICENSE`。字体与角色/美术素材按各自的许可/权利归属。
- 本仓库不是米哈游 / HoYoverse 官方项目。

## English

**Afterflare (Firefly · Afterflare)** is an unofficial fan-made boot theme for GRUB2 and Ventoy, featuring the character from *Honkai: Star Rail*.

- `afterflare-1080p/` and `afterflare-2k/`: complete themes. Use `theme.txt` for GRUB2, `theme-ventoy.txt` for Ventoy.
- Ventoy: copy the theme folders to `/ventoy/theme/` and use the matching JSON in `configs/` as `/ventoy/ventoy.json` (or merge its `theme` object).
- GRUB2: copy a theme folder to `/boot/grub/themes/` and merge the matching `configs/grub-*-snippet.cfg` into `/etc/grub.d/40_custom`, then run `sudo update-grub`.
- Fonts: Orbitron + MiSans, converted to GRUB PF2. The theme shows 9 menu items at once, with a scrollbar for longer lists, and a bilingual dynamic timeout label.

## Credits

- Character / original artwork: 《崩坏：星穹铁道》 流萤·末光 — miHoYo / HoYoverse. The theme art is **modified from official artwork**; it is an unofficial fan work. See [ARTWORK-NOTICE.md](ARTWORK-NOTICE.md).
- Fonts: The Orbitron Project Authors (SIL OFL 1.1) · Xiaomi MiSans.
- Built with Python, Pillow, fontTools, FreeType and rembg; validated on QEMU with GNU GRUB 2.14 UEFI and Ventoy 1.1.19 BIOS.
