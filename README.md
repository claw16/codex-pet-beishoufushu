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

## License

MIT. See [LICENSE](./LICENSE).
