#!/usr/bin/env bash
# Firefly·Afterflare | 流萤·末光 — interactive installer for Linux
# Supports: Ventoy USB (16:9 + 16:10) and native GRUB2.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
D1080="$ROOT/afterflare-1080p"
D2K="$ROOT/afterflare-2k"

die() { echo "错误: $*" >&2; exit 1; }
pause() { local msg="${1:-按 Enter 退出...}"; read -r -p "$msg" _ || true; }

if [ "$#" -gt 0 ] && { [ "$1" = "-h" ] || [ "$1" = "--help" ]; }; then
  cat <<'EOF'
Firefly·Afterflare | 流萤·末光 — 主题交互安装脚本（Linux）

用法： sudo bash install.sh

选择安装方式：
  1) Ventoy U 盘：复制 1080p + 2K 两套主题（含 16:10），按分辨率自动匹配（resolution_fit）
  2) 本机 GRUB2：安装主题（含 16:10）、修改 /etc/default/grub 与 /etc/grub.d/40_custom

脚本会先备份所有要修改的配置文件；不会改动其他主题和别的 ventoy.json 插件。
EOF
  exit 0
fi

if [ "$(id -u)" -ne 0 ] && [ "${AFTERFLARE_SKIP_ROOTCHECK:-0}" != "1" ]; then
  if command -v sudo >/dev/null 2>&1 && [ -t 0 ]; then
    SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
    echo "需要管理员权限，正在用 sudo 重新运行 ..."
    exec sudo -E bash "$SELF" "$@"
  fi
  die "请用 root 运行： sudo bash $0"
fi

[ -f "$D1080/theme-ventoy.txt" ] && [ -f "$D2K/theme-ventoy.txt" ] || die "脚本必须放在主题仓库根目录。"
command -v python3 >/dev/null 2>&1 || die "需要 python3 来安全修改 JSON / GRUB 配置。"

# ---------------------------------------------------------------- Ventoy
find_ventoy() {
  local b
  for b in /media /run/media /mnt; do
    [ -d "$b" ] || continue
    find "$b" -maxdepth 5 -type f -path '*/ventoy/ventoy.json' -print 2>/dev/null \
      | sed 's#/ventoy/ventoy\.json$##'
  done | sort -u
}

choose_ventoy() {
  local -a c=()
  mapfile -t c < <(find_ventoy)
  local i n pick vroot

  if [ "${#c[@]}" -eq 0 ]; then
    echo "没有在 /media、/run/media、/mnt 下自动找到 Ventoy 分区。" >&2
    read -r -p "请输入 Ventoy 数据分区的挂载点（例如 /media/${USER:-user}/Ventoy）: " vroot
  elif [ "${#c[@]}" -eq 1 ]; then
    echo "检测到 Ventoy 数据分区: ${c[0]}"
    read -r -p "使用这个目录吗？[Y/n] " pick
    if [ -z "$pick" ]; then pick=Y; fi
    if [[ "$pick" =~ ^[Nn] ]]; then
      read -r -p "请输入 Ventoy 数据分区的挂载点: " vroot
    else
      vroot="${c[0]}"
    fi
  else
    echo "检测到多个 Ventoy 数据分区：" >&2
    n="${#c[@]}"
    for ((i=0; i<n; i++)); do printf '  %d) %s\n' "$((i+1))" "${c[i]}"; done
    echo "  m) 手动输入路径" >&2
    read -r -p "请选择 [1-$n/m]: " pick
    if [[ "$pick" =~ ^[0-9]+$ ]] && [ "$pick" -ge 1 ] && [ "$pick" -le "$n" ]; then
      vroot="${c[$((pick-1))]}"
    else
      read -r -p "请输入 Ventoy 数据分区的挂载点: " vroot
    fi
  fi

  vroot="${vroot%/}"
  [ -n "$vroot" ] && [ -f "$vroot/ventoy/ventoy.json" ] || die "没有找到 $vroot/ventoy/ventoy.json。请确认选的是 Ventoy 第一分区的根目录，并先让 Ventoy 生成过 ventoy.json。"
  printf '%s\n' "$vroot"
}

install_ventoy() {
  local vroot tname mode ans
  vroot="$(choose_ventoy)"

  if [ -d "$vroot/ventoy/themes" ] && [ ! -d "$vroot/ventoy/theme" ]; then
    tname="themes"
  else
    tname="theme"
  fi

  echo
  echo "主要主题目录: $vroot/ventoy/$tname/"
  echo "选择要启用的分辨率："
  echo "  1) 自动适配（推荐）— 同时安装 16:9 与 16:10，Ventoy 根据屏幕分辨率自动选择"
  echo "  2) 只启用 1920×1080（16:9）"
  echo "  3) 只启用 2560×1440（16:9）"
  echo "  4) 只启用 1920×1200（16:10）"
  echo "  5) 只启用 2560×1600（16:10）"
  echo "  0) 返回"
  while true; do
    read -r -p "请选择 [1-5,0]: " ans
    case "$ans" in
      1) mode=auto; break ;;
      2) mode=1080p; break ;;
      3) mode=2k; break ;;
      4) mode=1200p; break ;;
      5) mode=1600p; break ;;
      0) return 0 ;;
      *) echo "请输入 1–5 或 0。" ;;
    esac
  done

  echo
  echo "将执行："
  echo "  - 复制 afterflare-1080p、afterflare-2k 到 $vroot/ventoy/$tname/"
  echo "  - 备份并更新 $vroot/ventoy/ventoy.json 的 theme 对象（control / menu_class 等其他字段保留）"
  case "$mode" in
    auto) echo "  - 模式: resolution_fit=1, default_file=0, gfxmode=max（16:9 + 16:10 自动）";;
    1080p) echo "  - 模式: 1920x1080 (16:9)";;
    2k) echo "  - 模式: 2560x1440 (16:9)";;
    1200p) echo "  - 模式: 1920x1200 (16:10)";;
    1600p) echo "  - 模式: 2560x1600 (16:10)";;
  esac
  read -r -p "确认继续？[y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] || return 0

  local d dest
  for d in afterflare-1080p afterflare-2k; do
    dest="$vroot/ventoy/$tname/$d"
    mkdir -p "$dest"
    cp -a "$ROOT/$d/." "$dest/"
    echo "已复制: $dest"
  done

  export AFTERFLARE_VROOT="$vroot" AFTERFLARE_THEME_FOLDER="$tname" AFTERFLARE_MODE="$mode" AFTERFLARE_ROOT="$ROOT"
  python3 - <<'PY'
import json, os, shutil, sys
from pathlib import Path
from datetime import datetime

vroot = Path(os.environ['AFTERFLARE_VROOT'])
folder = os.environ['AFTERFLARE_THEME_FOLDER']
mode = os.environ['AFTERFLARE_MODE']
jpath = vroot / 'ventoy' / 'ventoy.json'
try:
    old = jpath.read_text(encoding='utf-8-sig')
    data = json.loads(old)
except Exception as e:
    sys.exit('ventoy.json 解析失败: ' + str(e))
if not isinstance(data, dict):
    sys.exit('ventoy.json 顶层不是对象，未修改')

base = '/ventoy/' + folder
f1080 = base + '/afterflare-1080p'
f2k = base + '/afterflare-2k'
fonts1080 = [f1080 + '/fonts/' + x for x in ('menu30.pf2','small22.pf2','orbitron24.pf2','small18.pf2')]
fonts2k = [f2k + '/fonts/' + x for x in ('menu40.pf2','small29.pf2','orbitron32.pf2','small24.pf2')]

if mode == 'auto':
    files = [f2k + '/theme-2560x1440.txt', f2k + '/theme-2560x1600.txt',
             f1080 + '/theme-1920x1080.txt', f1080 + '/theme-1920x1200.txt']
    theme = {'file': files, 'gfxmode': 'max', 'default_file': 0,
             'resolution_fit': 1, 'fonts': fonts1080 + fonts2k}
elif mode == '1080p':
    theme = {'file': f1080 + '/theme-ventoy.txt', 'gfxmode': '1920x1080',
             'fonts': fonts1080}
elif mode == '2k':
    theme = {'file': f2k + '/theme-ventoy.txt', 'gfxmode': '2560x1440',
             'fonts': fonts2k}
elif mode == '1200p':
    theme = {'file': f1080 + '/theme-1920x1200.txt', 'gfxmode': '1920x1200',
             'fonts': fonts1080}
elif mode == '1600p':
    theme = {'file': f2k + '/theme-2560x1600.txt', 'gfxmode': '2560x1600',
             'fonts': fonts2k}
else:
    sys.exit('unknown mode')

stamp = datetime.now().strftime('%Y%m%d-%H%M%S')
bak = jpath.with_name(jpath.name + '.afterflare.bak-' + stamp)
shutil.copy2(jpath, bak)
data['theme'] = theme
new = json.dumps(data, ensure_ascii=False, indent=4) + '\n'
tmp = jpath.with_name(jpath.name + '.afterflare.tmp')
tmp.write_text(new, encoding='utf-8')
os.replace(tmp, jpath)
print('已备份: ' + str(bak))
print('已更新 theme。')
PY

  echo
  echo "Ventoy 主题安装完成。现在可以重启进入 Ventoy。"
  pause
}

# --------------------------------------------------------------- GRUB2
install_grub() {
  local grubdir='' choice ans theme_dir gfxmode theme_file snippet custom
  if [ -d /boot/grub ]; then grubdir=/boot/grub
  elif [ -d /boot/grub2 ]; then grubdir=/boot/grub2
  else die "没有找到 /boot/grub 或 /boot/grub2。这个脚本只支持常见的 GRUB2 安装布局。"
  fi
  [ -f /etc/default/grub ] || die "没有找到 /etc/default/grub。"

  echo
  echo "检测到 GRUB 目录: $grubdir"
  echo "  1) 1920×1080  (afterflare-1080p)"
  echo "  2) 2560×1440  (afterflare-2k)"
  echo "  3) 1920×1200  (afterflare-1080p, 16:10)"
  echo "  4) 2560×1600  (afterflare-2k, 16:10)"
  echo "  0) 返回"
  while true; do
    read -r -p "请选择分辨率 [1-4,0]: " choice
    case "$choice" in
      1) theme_dir=afterflare-1080p; gfxmode=1920x1080; theme_file=theme.txt; snippet=grub-1080p-snippet.cfg; break ;;
      2) theme_dir=afterflare-2k; gfxmode=2560x1440; theme_file=theme.txt; snippet=grub-2k-snippet.cfg; break ;;
      3) theme_dir=afterflare-1080p; gfxmode=1920x1200; theme_file=theme-grub-1920x1200.txt; snippet=grub-1200p-snippet.cfg; break ;;
      4) theme_dir=afterflare-2k; gfxmode=2560x1600; theme_file=theme-grub-2560x1600.txt; snippet=grub-1600p-snippet.cfg; break ;;
      0) return 0 ;;
      *) echo "请输入 1–4 或 0。" ;;
    esac
  done
  custom=/etc/grub.d/40_custom
  echo
  echo "将执行："
  echo "  - 复制 $theme_dir 到 $grubdir/themes/$theme_dir"
  echo "  - 使用 $theme_file，gfxmode=$gfxmode"
  echo "  - 备份并更新 /etc/default/grub 的 GRUB_THEME / GRUB_GFXMODE"
  echo "  - 更新 /etc/grub.d/40_custom 中的 Firefly·Afterflare loadfont/theme 片段"
  read -r -p "确认继续？[y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] || return 0

  mkdir -p "$grubdir/themes/$theme_dir"
  cp -a "$ROOT/$theme_dir/." "$grubdir/themes/$theme_dir/"
  echo "已复制: $grubdir/themes/$theme_dir"

  export AFTERFLARE_GRUBDIR="$grubdir" AFTERFLARE_GRUB_THEME_DIR="$theme_dir" AFTERFLARE_GRUB_GFX="$gfxmode" AFTERFLARE_ROOT="$ROOT" AFTERFLARE_GRUB_THEME_FILE="$theme_file" AFTERFLARE_GRUB_SNIPPET="$snippet"
  python3 - <<'PY'
import os, re, shutil, sys
from pathlib import Path
from datetime import datetime

grubdir=Path(os.environ['AFTERFLARE_GRUBDIR'])
tname=os.environ['AFTERFLARE_GRUB_THEME_DIR']
gfx=os.environ['AFTERFLARE_GRUB_GFX']
root=Path(os.environ['AFTERFLARE_ROOT'])
theme_file=os.environ['AFTERFLARE_GRUB_THEME_FILE']
snippet=(root/'configs'/os.environ['AFTERFLARE_GRUB_SNIPPET']).read_text(encoding='utf-8').rstrip()
start='# >>> Afterflare theme >>>'
end='# <<< Afterflare theme <<<'
stamp=datetime.now().strftime('%Y%m%d-%H%M%S')

def replace_block(s, newblock):
    pat=re.compile(r'\n?^'+re.escape(start)+r'.*?^'+re.escape(end)+r'[^\n]*\n?', re.S|re.M)
    s=pat.sub('\n', s)
    if s and not s.endswith('\n'): s+='\n'
    return s + newblock

dp=Path('/etc/default/grub')
bak=dp.with_name(dp.name+'.afterflare.bak-'+stamp); shutil.copy2(dp,bak)
s=dp.read_text(encoding='utf-8')
block=start+'\nGRUB_THEME="'+str(grubdir/'themes'/tname/theme_file)+'"\nGRUB_GFXMODE="'+gfx+',auto"\n'+end+'\n'
dp.write_text(replace_block(s,block),encoding='utf-8')
print('已备份: '+str(bak))

cp=Path('/etc/grub.d/40_custom')
if cp.exists():
    shutil.copy2(cp, cp.with_name(cp.name+'.afterflare.bak-'+stamp))
    s=cp.read_text(encoding='utf-8')
else:
    s='#!/bin/sh\nexec tail -n +3 $0\n'
block=start+'\n'+snippet+'\n'+end+'\n'
content=replace_block(s,block)
cp.write_text(content,encoding='utf-8')
cp.chmod(cp.stat().st_mode | 0o111)
print('已更新: '+str(cp))
PY

  echo "配置已写入。"
  if command -v update-grub >/dev/null 2>&1; then
    update-grub && echo "update-grub 完成。" || echo "update-grub 失败，请手动检查。"
  elif command -v grub2-mkconfig >/dev/null 2>&1; then
    grub2-mkconfig -o "$grubdir/grub.cfg" && echo "grub2-mkconfig 完成。"
  elif command -v grub-mkconfig >/dev/null 2>&1; then
    grub-mkconfig -o "$grubdir/grub.cfg" && echo "grub-mkconfig 完成。"
  else
    echo "没有找到 update-grub / grub*-mkconfig，请手动重新生成 GRUB 配置。"
  fi
  echo "GRUB2 主题安装完成，重启后生效。"
  pause
}

echo "================================================"
echo " Firefly·Afterflare | 流萤·末光 — 交互式主题安装脚本"
echo "================================================"
echo "1) Ventoy U盘（16:9 + 16:10 / 自动分辨率）"
echo "2) 本机 GRUB2 主题（/boot/grub）"
echo "0) 退出"
while true; do
  read -r -p "请选择 [1/2/0]: " MENU_CHOICE
  case "$MENU_CHOICE" in
    1) install_ventoy; exit 0 ;;
    2) install_grub; exit 0 ;;
    0) exit 0 ;;
    *) echo "请输入 1、2 或 0。" ;;
  esac
done
