# Windows PC Setup Package

Preview Windows 10/11 apps by exact winget ID in PowerShell. Duplicate IDs appear once.

Windows 10/11 用のアプリを PowerShell で確認できます。winget ID の重複は除外されます。

![Windows setup diagram / 説明図 — PowerShell · App IDs · Exact match · winget](docs/setup.svg)

## Preview / 導入前の確認

Use Git and PowerShell. Review the [script](install.ps1) and [catalog](packages/). The last two commands preview `base` + `dev` and list the `fullstack` preset without installing packages.

[スクリプト](install.ps1)と[一覧](packages/)を確認してください。末尾の2行は基本・開発ツールの導入予定と `fullstack` の内容を表示するだけです。

```powershell
git clone https://github.com/codetea-ping999/pc-setup-package-Win.git
cd pc-setup-package-Win
.\install.ps1 -Profile base,dev -DryRun
.\install.ps1 -Preset fullstack -List
```

## Install / 実際のインストール

Preview works without winget. Installation requires winget (App Installer) and uses `--exact --source winget`. Some apps prompt for elevation. Only use `-AcceptAgreements` if you agree to both package and source terms. Follow device policy. WSL2, Hyper-V and restarts are separate. Failed IDs are reported with exit code 1.

プレビューには winget は不要です。導入には winget が必要で、アプリによっては昇格を求められます。`-AcceptAgreements` はパッケージとソース双方の規約に自動同意します。

**Apply the first preview only / 最初に確認した基本・開発ツールを導入**

```powershell
.\install.ps1 -Profile base,dev
```

## Selection / 選び方

The default is `base`. Choose individual profiles or one preset. `all` selects all six profiles. Edit one ID per line. Blank lines and lines starting with `#` are ignored. A preview reads local files and cannot confirm package availability.

省略時は `base` のみです。個別指定とプリセットは併用できません。`all` は全6種類です。プレビューでは配布状況まで確認できません。

## Profiles

| Profile | 目的 | Examples / 主なツール |
| --- | --- | --- |
| `base` (default) | 基本の作業環境 | Git, VS Code, Windows Terminal, PowerShell, GitHub CLI, 7-Zip |
| `dev` | アプリ開発 | Python 3.12, Node.js LTS, Docker Desktop, Postman, DBeaver |
| `cloud` | インフラ・DevOps | AWS CLI, Azure CLI, Google Cloud CLI, Terraform, kubectl, Helm |
| `security` | 安全な調査・管理 | Wireshark, Sysinternals, KeePassXC, Gpg4win |
| `ai` | ローカル AI | Ollama |
| `shell` | モダンな CLI | Starship, bat, chezmoi, mise |

`-Profile base,cloud` のように組み合わせられます。`all` は全プロファイルです。`base` 以外は自動では追加しません。

### Presets

| Preset | Profiles / 含まれるプロファイル | 想定用途 |
| --- | --- | --- |
| `minimal` | base | 新しい PC の基礎環境 |
| `fullstack` | base + dev + cloud + shell | Web/バックエンド・インフラ開発 |
| `ai-lab` | base + dev + ai + security + shell | ローカル AI・検証用ツール |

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
