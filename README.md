# Music Presence for Nix

[Music Presence](https://musicpresence.app/) を NixOS や Nix を導入した Linux ディストリビューションで利用するための非公式パッケージです。Music Presence は、再生中の楽曲を Discord の Rich Presence に表示するアプリケーションです。

公式の AppImage を `appimageTools.wrapType2` でパッケージ化しています。対応アーキテクチャは `x86_64-linux` です。

## 起動とインストール

以下のコマンドには Flakes を有効にした Nix が必要です。リポジトリをクローンせずに実行できます。

一時的に起動する場合:

```sh
nix run github:Yu-yu0202/music-presence-nix
```

ユーザープロファイルにインストールする場合:

```sh
nix profile install github:Yu-yu0202/music-presence-nix
```

インストール後は、`music-presence` コマンドまたはアプリケーションメニューから起動できます。

## NixOS / Home Manager への組み込み

### Flake を利用する場合

このリポジトリは、`packages.x86_64-linux.default`、`overlays.default`、`homeManagerModules.default` を提供しています。

既存の `flake.nix` に、このリポジトリを入力として追加します。

```nix
inputs.music-presence.url = "github:Yu-yu0202/music-presence-nix";
```

`inputs` と `pkgs` を参照できる NixOS モジュールでは、次のようにパッケージを追加します。

```nix
{ inputs, pkgs, ... }:
{
  environment.systemPackages = [
    inputs.music-presence.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
```

自動起動を必要としない場合は、Home Manager の `home.packages` でもパッケージを参照できます。

### Home Manager モジュール

Home Manager では `homeManagerModules.default` を利用すると、インストールと自動起動をまとめて設定できます。`inputs` を参照できる Home Manager モジュールに次の設定を追加します。

```nix
{ inputs, ... }:
{
  imports = [ inputs.music-presence.homeManagerModules.default ];

  services.music-presence.enable = true;
}
```

`inputs` がモジュールに渡されていない場合は、Home Manager の `extraSpecialArgs`（NixOS 統合時は `home-manager.extraSpecialArgs`）に `inherit inputs;` を追加してください。

Music Presence は systemd のユーザーサービスとして、グラフィカルセッションの開始時に起動し、終了時に停止します。既定のパッケージはこの flake が提供するものを使用するため、モジュールを利用する場合は `allowUnfreePredicate` の追加は必要ありません。

| オプション | 型 | 既定値 |
| --- | --- | --- |
| `services.music-presence.enable` | bool | `false` |
| `services.music-presence.package` | package | この flake のパッケージ |
| `services.music-presence.systemdTarget` | string | `"graphical-session.target"` |

サービスの状態を確認するには、次のコマンドを実行します。

```sh
systemctl --user status music-presence.service
```

ログの確認:

```sh
journalctl --user -u music-presence.service -f
```

Hyprland などでは `graphical-session.target` が起動するように設定してください。自動起動をデスクトップ環境やアプリケーション側でも設定している場合は、重複しないように設定を解除します。

### NixOS

[`package.nix`](./package.nix) を設定ファイルと同じディレクトリに配置し、次のように設定します。

```nix
{ pkgs, lib, ... }:
{
  nixpkgs.config.allowUnfreePredicate = pkg:
    lib.getName pkg == "music-presence";

  environment.systemPackages = [
    (pkgs.callPackage ./package.nix { })
  ];
}
```

### Home Manager でパッケージのみをインストールする場合

モジュールを利用せず、`package.nix` から直接インストールする場合は次のように設定します。

```nix
{ pkgs, lib, ... }:
{
  nixpkgs.config.allowUnfreePredicate = pkg:
    lib.getName pkg == "music-presence";

  home.packages = [
    (pkgs.callPackage ./package.nix { })
  ];
}
```

NixOS と Home Manager で `pkgs` を共有している場合は、NixOS 側の `allowUnfreePredicate` で許可してください。すでに `allowUnfreePredicate` を設定している場合は、既存の許可条件に `music-presence` を追加します。

## Discord への表示

1. Discord のデスクトップクライアントを起動します。
2. Music Presence を起動します。
3. 対応するメディアプレーヤーで楽曲を再生します。
4. Music Presence でプレーヤーが検出されていることを確認します。
5. Discord の設定でアクティビティの共有を有効にします。

Linux では Firefox などの対応ブラウザー上で再生している YouTube Music の楽曲も表示できます。対応するプレーヤーは [Music Presence の公式ドキュメント](https://docs.musicpresence.app/media-players/) を参照してください。

## ビルドと更新

GitHub から直接ビルドする場合:

```sh
nix build github:Yu-yu0202/music-presence-nix
```

パッケージを変更する場合は、リポジトリをクローンして作業します。

```sh
git clone https://github.com/Yu-yu0202/music-presence-nix.git
```

クローンしたリポジトリのルートディレクトリで、`nix build .` を実行します。

flake の評価を確認するには、以下を実行します。

```sh
nix flake check --no-build
```

パッケージのバージョンを更新するには、[`package.nix`](./package.nix) の `version` と `hash` を変更します。配布ファイルと SHA-256 は [公式リリース](https://github.com/ungive/discord-music-presence/releases) から確認できます。

## パッケージの構成

公式 AppImage を展開し、同梱されている実行バイナリと Qt ライブラリを FHS 環境で使用します。アプリケーションメニュー用のデスクトップエントリとアイコンもインストールします。

依存関係を含む Nix store 上のサイズは、付属の [`flake.lock`](./flake.lock) に固定した環境で約 1.5 GiB です。すでにインストールされている依存関係は共有されます。

ビルド、FHS ラッパーの起動、Wayland / XCB 用 Qt プラグインの依存関係は確認済みです。Discord と実際に連携した際の動作は確認していません。

## ライセンス

Music Presence はプロプライエタリソフトウェアです。アプリケーション本体のライセンスは、著作権表示などの条件を満たす未改変のバイナリの再配布を許可しています。

このリポジトリにはアプリケーション本体のバイナリを含めていません。ビルド時に Nix が公式 AppImage を取得します。

Music Presence 本体のライセンスについては、[配布元のライセンス](https://github.com/ungive/discord-music-presence/blob/master/LICENSE.md) を参照してください。
