# 背手负鼠 · Codex Pet

一只看似从容、偶尔为你打气的背手负鼠。适用于支持自定义 v2 pet 的 Codex 桌面应用。

- 8 × 11 精灵图
- 9 组标准动画
- 16 个注视方向
- `spriteVersionNumber: 2`
- 透明 WebP，`1536 × 2288`

## 一条命令安装

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/install.sh | bash
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/install.ps1 | iex
```

安装器会校验 SHA-256，并将已有同名宠物备份为：

```text
${CODEX_HOME:-$HOME/.codex}/pets/beishoufushu.backup-YYYYMMDD-HHMMSS
```

安装后请完全退出并重新打开 Codex。macOS 使用 `⌘ Q`，只关闭窗口不会重新载入宠物资源。如果仍显示缓存版本，请先切换到其他宠物，再切回「背手负鼠」。

> 安全提示：不建议盲目执行网络脚本。你可以先打开 [`install.sh`](./install.sh) 或 [`install.ps1`](./install.ps1) 阅读内容，再运行安装命令。
>
> SHA-256 用于检查下载过程中的文件完整性；校验文件与宠物文件来自同一个 GitHub 仓库，因此它不是独立的数字签名。

## macOS 对话卡（可选）

对话卡会作为独立浮窗显示在桌面右下角，可拖到宠物旁边。它会立即显示一条配文，之后每分钟切换一次；配文右对齐，右上角 `x` 可关闭窗口。它不修改 Codex 应用或宠物清单。

需要已安装 Xcode Command Line Tools（`swiftc`）。运行：

```bash
curl -fsSL https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/dialogue-card/install.sh | bash
```

安装后会在登录 macOS 时自动启动。配文保存在：

```text
${CODEX_HOME:-$HOME/.codex}/beishoufushu-dialogue/dialogue-quotes.json
```

编辑该 JSON 文件后，下一次轮播会自动加载新配文。再次运行安装器会保留已有配文；如需恢复默认配文，请设置 `BEISHOUFUSHU_RESET_QUOTES=1`。

卸载对话卡并移除登录自启项：

```bash
curl -fsSL https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/dialogue-card/uninstall.sh | bash
```

## 手动安装

将 [`pet/`](./pet) 目录复制到：

```text
${CODEX_HOME:-$HOME/.codex}/pets/beishoufushu/
├── pet.json
└── spritesheet.webp
```

## 卸载

删除以下目录，然后重启 Codex：

```text
${CODEX_HOME:-$HOME/.codex}/pets/beishoufushu
```

## 本地验证

```bash
python -m pip install -r requirements-dev.txt
python scripts/validate_pet.py
```

---

## English

**Beishoufushu** is a custom Codex v2 pet with nine standard animation states and sixteen look directions.

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/install.sh | bash
```

### Windows PowerShell

```powershell
irm https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/install.ps1 | iex
```

The installer verifies SHA-256 checksums, backs up an existing installation, and installs the pet under `${CODEX_HOME:-$HOME/.codex}/pets/beishoufushu`. Fully quit and reopen Codex afterward.

The checksum protects download integrity but is not an independent signature, because the checksum list and pet files are served from the same GitHub repository.

## Optional macOS dialogue card

The dialogue card is an independent floating window that can be dragged beside the pet. It shows a quote immediately, rotates quotes every minute, right-aligns the text, and has an `x` close button. It does not modify the Codex application or the pet manifest.

It requires Xcode Command Line Tools (`swiftc`):

```bash
curl -fsSL https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/dialogue-card/install.sh | bash
```

The card starts automatically after macOS login. Edit `${CODEX_HOME:-$HOME/.codex}/beishoufushu-dialogue/dialogue-quotes.json`; the next rotation reloads the file. Re-running the installer preserves customized quotes. Set `BEISHOUFUSHU_RESET_QUOTES=1` to restore the defaults.

To remove the dialogue card and its login item:

```bash
curl -fsSL https://raw.githubusercontent.com/claw16/codex-pet-beishoufushu/main/dialogue-card/uninstall.sh | bash
```

## License

MIT. See [LICENSE](./LICENSE).
