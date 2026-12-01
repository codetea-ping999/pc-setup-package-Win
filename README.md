# Windows PC Setup Package

ITエンジニア向けの Windows 10/11 セットアップを **winget** で再現するパッケージです。インストールするアプリはプロファイル別のテキストファイルで管理します。

## Quick start

PowerShell で、このリポジトリをクローンしたディレクトリに移動して実行します。

```powershell
git clone https://github.com/codetea-ping999/pc-setup-package-Win.git
cd pc-setup-package-Win

# インストール予定を確認（何も変更しない）
.\install.ps1 -Profile base,dev -DryRun

# 実際にインストール（ライセンスの確認は winget 側で行う）
.\install.ps1 -Profile base,dev

# 全プロファイル（ライセンスの自動承諾は明示的に指定した場合のみ）
.\install.ps1 -Profile all -AcceptAgreements

# 用途別プリセットを利用
.\install.ps1 -Preset ai-lab -DryRun
.\install.ps1 -Preset fullstack

# 選んだパッケージ ID の一覧を表示（変更なし）
.\install.ps1 -Preset fullstack -List
```

PowerShell の実行ポリシーを恒久的に変更する必要はありません。スクリプト実行が禁止された管理端末では、管理者の方針に従ってください。

## Profiles

| Profile | 目的 | 主なツール |
| --- | --- | --- |
| `base` (default) | 基本の作業環境 | Git, VS Code, Windows Terminal, PowerShell, GitHub CLI, 7-Zip |
| `dev` | アプリ開発 | Python 3.12, Node.js LTS, Docker Desktop, Postman, DBeaver |
| `cloud` | インフラ・DevOps | AWS CLI, Azure CLI, Google Cloud CLI, Terraform, kubectl, Helm |
| `security` | 安全な調査・管理 | Wireshark, Sysinternals, KeePassXC, Gpg4win |
| `ai` | ローカル AI | Ollama |
| `shell` | モダンな CLI | Starship, bat, chezmoi, mise |

`-Profile base,cloud` のように組み合わせられます。`all` は全プロファイルです。`base` 以外は自動では追加しません。

### Presets

| Preset | 含まれるプロファイル | 想定用途 |
| --- | --- | --- |
| `minimal` | base | 新しい PC の基礎環境 |
| `fullstack` | base + dev + cloud + shell | Web/バックエンド・インフラ開発 |
| `ai-lab` | base + dev + ai + security + shell | ローカル AI・安全な検証環境 |

`-Preset` と `-Profile` は同時指定できません。プリセットはソフトウェア選択のショートカットで、GPU ドライバーやセキュリティ設定の変更は行いません。

## Editing the catalog

`packages/<profile>.txt` に [winget package ID](https://learn.microsoft.com/windows/package-manager/winget/search) を1行に1つ書きます。空行と `#` から始まる行は無視します。インストール時は `--id --exact --source winget` で意図しない同名アプリを避け、複数プロファイル間の重複は省略します。

```powershell
winget search --id Git.Git --exact
.\install.ps1 -Profile base -DryRun
```

## Safety / limitations

- `-DryRun` はプレビュー専用で、winget や管理者権限を必要としません。
- スクリプトは未知の URL の実行、実行ポリシーの変更、アンインストール、OS 設定の変更をしません。
- インストールは各ベンダーの利用規約に従います。特に Docker Desktop の商用利用条件や Windows 上での仮想化要件は各自確認してください。
- 既存アプリのバージョンを固定・強制更新しません。winget と提供元のマニフェストに依存し、パッケージ ID や配布状況は将来変わり得ます。
- WSL2、Hyper-V、再起動、アプリのログイン、SDK の初期設定などは自動実行しません。
- Nmap の winget パッケージは古いバージョンに留まることがあるため、Windows 版には含めていません。必要なら配布元で現行版を確認してください。
- 一部のアプリは昇格や対話が必要です。失敗した ID は最後に表示し、終了コード `1` を返します。

GitHub Actions ではパッケージ一覧と `-DryRun` のスモークテストを行います（実インストールはしません）。

## 参考にしたプロジェクト

- [Microsoft Windows Developer Config](https://github.com/microsoft/WindowsDeveloperConfig) — ワークロード単位の導入
- [WinUtil](https://github.com/ChrisTitusTech/winutil) — 選択式プリセット
- [chezmoi](https://www.chezmoi.io/) — 端末間での dotfiles 再現

設計思想のみを参考にした独立実装です。上記プロジェクトのコードを複製したものではありません。`shell` は設定ファイルを自動適用せず、ツールのインストールのみ行います。
