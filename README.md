[![Linux/Mac](https://travis-ci.org/jnethack/jnethack-alpha.svg?branch=develop)](https://travis-ci.org/jnethack/jnethack-alpha)[![Windows](https://ci.appveyor.com/api/projects/status/2no8rc2q162ssb2c/branch/develop?svg=true)](https://ci.appveyor.com/project/argrath/jnethack-alpha/branch/develop)

# JNetHack

JNetHackはNetHackを日本語化したものです。

## 今回のリリースノート

unix/ttyに対応しました。

現状windows/ttyとunix/ttyのみの対応です。未翻訳の部分が残っています。コンパイル警告も残っています。

5.0.0ベースとしてはこれが最後のリリースです。次のリリースは5.0.1ベースになります。

## JNetHack 3.6.* からの変更点

JNetHack 3.6.* から変更された主な点は以下の通りです。

 * ソースコードはUTF-8に変更しています。事前の変換は不要になりました。
   * 実行時は今まで通りwindowsではSJIS、unixではEUCで実行されます。
   * ./configureは廃止されました。英語版と同じ方法でビルドできます。
 * kcodeオプションは廃止されました。unix環境での入出力はUTF-8固定です。

## JNetHack 3.4.* からの変更点

JNetHack 3.4.* から変更され、今でも有効な主な点は以下の通りです。

 * 願いや虐殺でユーザー入力を行う場合、日本語のみを受け付けます。
 * Windows版の設定ファイルは.jnethackrcに変更されています。

## その他のドキュメント

 * ChangeLog.j: 変更履歴
 * READMEj1.txt: JNetHack 1.* 時代のREADME

## レポジトリ

JNetHack では二つのレポジトリを使っています。

### メインレポジトリ https://github.com/jnethack/jnethack-release

ある程度確認したソースコードが登録されます。原則としてrebaseはしません。

### 開発レポジトリ https://github.com/jnethack/jnethack-alpha

開発中のソースが登録されます。頻繁にrebaseされます。
TravisCI、AppVeyor、GitHub Actionsでビルドの確認をしています。
