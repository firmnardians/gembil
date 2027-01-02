<p align="center">
  <img src="Resources/Mascot/mascot-full.png" alt="ほっぺをふくらませたハムスターのGembil" width="150">
</p>

<h1 align="center">Gembil</h1>

<p align="center">
  <strong>Macのメニューバーを片づける、ほっぺの丸いハムスター。</strong><br>
  あまり使わないアイコンを隠し、残りを整理して、背景に小さな映画を流します。アクセス許可は必要ありません。
</p>

<p align="center">
  <a href="README.md">English</a>
  &nbsp;·&nbsp;
  <a href="README.id.md">Bahasa Indonesia</a>
  &nbsp;·&nbsp;
  <strong>日本語</strong>
  &nbsp;·&nbsp;
  <a href="README.ko.md">한국어</a>
  &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/molabi-lab/gembil/releases/latest/download/Gembil.dmg"><img src="docs/images/download.png" alt="Mac版をダウンロード" width="260"></a>
  <br><a href="https://molabi-lab.pages.dev/apps/gembil/"><strong>GembilのWebサイトを見る</strong></a>（英語）
</p>

<p align="center">
  無料・ソースコード公開 &nbsp;·&nbsp; macOS 27 &nbsp;·&nbsp; Appleシリコン
</p>

<p align="center">
  <a href="#install">インストール</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/gembil/releases">すべてのリリース</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">変更履歴</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/gembil/issues">バグを報告</a>
</p>

![雪の村を背景にしたすっきりしたメニューバーと、その下に並ぶGembilの設定ウインドウ2つ](docs/images/hero.png)

> [!NOTE]
> GembilはまだAppleの公証を受けていないため、初めて開くときにmacOSがブロックします。
> [開く手順](#first-open)は数クリックで終わります。

アプリの表示は今のところ英語だけです。そのため、Gembilのボタンやページの名前は画面の表示どおりに書いています。

## Gembilの紹介

Gembilは、メニューバーに住み、アイコンをほっぺにしまっておくハムスターです。*Gembil*はインドネシア語で「ほっぺがふっくらした」という意味です。顔を見れば、メニューバーの状態がすぐわかります。

| <img src="Resources/Mascot/mascot-full.png" width="110" alt="ほっぺがいっぱい"> | <img src="Resources/Mascot/mascot-open.png" width="110" alt="お口をあーん"> | <img src="Resources/Mascot/mascot-asleep.png" width="110" alt="すやすや"> |
| :---: | :---: | :---: |
| **ほっぺがいっぱい** | **お口をあーん** | **すやすや** |
| メニューバーはコンパクトです | 隠れたアイコンを表示中です | すべてのアイコンが見えています |

## しくみ

![メニューバーの図が3つ。Gembilを使う前はすべてのアイコン、コンパクト時は選んだ2つだけ、ワンクリック後は隠れていたアイコンが表示されている](docs/images/before-after.png)

*上から順に、使う前、コンパクト時、Gembilをクリックした後。*

1. Gembilを開きます。短い案内に沿って、いつも表示しておきたいアプリを選びます。
2. **Hide the Others**（ほかを隠す）をクリックします。選んだ内容は、あとから**Settings → Modes**で変更できます。
3. ほかのアイコンが必要になったら、ハムスターをクリックします。隠れていたアイコンが表示中のアイコンと入れ替わるので、ノッチがあっても収まり、数秒後にまた隠れます。

ハムスターを右クリックすると、モードの切り替え、設定、終了ができます。

## 物語のあるテーマ

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/story.png">
    <img src="docs/images/story.webp" alt="動く6つのメニューバー。雪の村、サンゴ礁、森、提灯の並ぶ通り、宇宙、コンピュータの中の街" width="830">
  </picture>
</p>

どのテーマも、1本の映画の1章です。好きな章だけを選ぶことも、**Play as a movie**をオンにして、全章を約4分で続けて見ることもできます。

| テーマ | あらすじ |
| --- | --- |
| **Winter**（冬） | サンタが低く飛びすぎて、クリスマスツリーから金の星が落ちてしまいます。Gembilが追いかけます。 |
| **Ocean**（海） | 星を先に見つけたのはタコ。潜水艦と腹ぺこのクジラも巻き込まれます。 |
| **Forest**（森） | キツネが星を持ち逃げし、3羽の鳥がそれを横取り。Gembilはシカの背中を借ります。 |
| **Fight Night**（決闘の夜） | 忍者が星を盗み、屋根の上の追いかけっこは花火で幕を閉じます。 |
| **Space**（宇宙） | 空飛ぶ円盤が星を連れ去ります。ついでに牛も。 |
| **Night Shift**（夜勤） | 星がコンピュータの中の街に電気を送りますが、バグにかじられてしまいます。つづく… |

- **文字は読みやすいまま。** メニューバーの文字が白いときは暗いテーマ、黒いときは明るいテーマになります。
- **ノッチに対応。** 大事なものがMacBookのカメラの裏で止まることはありません。
- **必要なときは休みます。** 低電力モードや「視差効果を減らす」がオンのとき、または**Move**をオフにしたときは、動きを止めます。

## 主な機能

- **コンパクト。** 選んだアイコンだけを表示します。ほかのアイコンもワンクリックで出せます。
- **アクセス許可は不要。** アクセシビリティや画面収録の許可を求めることはありません。アイコンを隠すのはmacOS自身です。
- **モード。** 仕事用や発表用など、アイコンの組み合わせを保存して切り替えられます。
- **キーボードショートカット。** 隠れたアイコンを表示するものと、モードごとのものを設定でき、どのアプリでも使えます。
- **自動でまた隠れる。** 5、8、15、30秒後、またはクリックしたときだけ。メニューを使っている間は待ちます。
- **新しいアプリに気づく。** ハムスターの青い点は、新しく入れたアプリのアイコンが隠れているかもしれない、という合図です。クリックして、表示するか隠すかを選べます。
- **区切り。** 線、点、空白、または好きなラベルでアイコンをグループに分けられます。
- **背景。** 動くテーマ、単色、グラデーションを、好みの濃さでメニューバーの背景に表示できます。ディスプレイが複数ある場合は、どれに表示するかを選べます。
- **ログイン時に開く。** Macを起動したときから、メニューバーが片づいています。
- **自動アップデート。** ハムスターの赤い点は、新しいバージョンの準備ができた合図です。クリックするまでインストールしません。

## スクリーンショット

| モードごとのアイコンとショートカット | アイコンをグループに分ける区切り |
| :---: | :---: |
| ![3つのモードと、表示したままにするアプリが並ぶModesページ](docs/images/modes.png) | ![ラベル、線、空白、点が並ぶSeparatorsページ](docs/images/separators.png) |

<p align="center">
  <img src="docs/images/background.png" alt="6つのテーマから選べるBackgroundページ" width="560"><br>
  メニューバーの背景には、6つのテーマ、単色、グラデーションから選べます（画像はダークモード）
</p>

<a id="install"></a>

## インストール

1. [Gembil.dmgをダウンロード](https://github.com/molabi-lab/gembil/releases/latest/download/Gembil.dmg)します。
2. ファイルを開き、Gembilを**アプリケーション**（Applications）フォルダにドラッグします。ほかのフォルダに置くと、macOSがGembil自身のアイコンも隠してしまうので、必ずここに入れてください。
3. アプリケーションフォルダからGembilを開きます。

<a id="first-open"></a>

### 初めて開くとき

Appleが確認するのは有料の開発者アカウントで配布されたアプリだけで、Gembilはまだ登録していません。そのため、macOSに「検証できない」と表示されます。次の手順で開けます。

1. Gembilを一度開き、警告を閉じます。**ゴミ箱に入れる**は選ばないでください。
2. **システム設定 → プライバシーとセキュリティ**を開き、Gembilについてのメッセージまでスクロールします。
3. **このまま開く**をクリックして確認します。

この操作が必要なのは自分でダウンロードしたバージョンだけで、Gembilがインストールするアップデートには必要ありません。Gembilは必ずこのページからダウンロードしてください。ファイルを確認するには、SHA-256を[リリースページ](https://github.com/molabi-lab/gembil/releases/latest)の`Gembil.dmg.sha256`と比べます。

```bash
shasum -a 256 ~/Downloads/Gembil.dmg
```

自分でビルドしたい場合は、[ソースからビルド](#build)をご覧ください。

### アップデートと削除

- **アップデート：** Gembilが新しいバージョンを自動でダウンロードし、インストールの前に確認します。**Settings → About**から手動でも確認できます。設定はそのまま残ります。
- **削除：** **Open at login**をオフにし、Gembilを終了してゴミ箱に入れます。Gembilが終了すると、すべてのアイコンが元に戻ります。設定も消すには、`defaults delete app.gembil.mac`を実行します。

## 知っておいてほしいこと

- **macOSのアップデートで、隠す機能が使えなくなることがあります。** Gembilは、Appleが公開していないmacOSの内部機能を使っています。macOS 27.4のベータ版ではブロックされるという報告があります。macOSに拒否された場合は、すべてのアイコンが表示されたままになり、Gembilがお知らせします。ほかの機能はそのまま使えます。
- **アプリケーションフォルダの外にあるアプリ**は、メニューバーがコンパクトな間、常に隠れます。これはmacOSの仕様です。
- **画面収録中や音楽の再生中は、すべてのアイコンを表示します。** アイコンを1つでも隠している間は、macOSが自身の収録や音楽のコントロールも隠してしまうためです。表示は、収録が終わってから約10秒後、または音が止まってから30秒後まで続きます。それでも隠したいときはハムスターをクリックしてください。**Settings → Compact**でオフにもできます。
- **macOSのほかのアイコンも一部隠れます。** たとえば集中モードです。また、コンパクトな間は時計をクリックしても反応しないことがあります。
- **動くテーマは少し電力を使います。** M2チップのMacBookでは、描画のためにmacOSがプロセッサの1コアの約10分の1を使いました。気になる場合は**Move**をオフにしてください。
- **App Storeにはありません。** 内部機能を使うアプリは掲載が認められていないためです。

## データについて

Gembilにはアカウント、サーバー、広告、トラッキングがありません。通信するのは、新しいバージョンの確認とダウンロードのためにGitHubへ接続するときだけです。これは**Settings → About**でオフにできます。設定はMacに保存されます。

```text
~/Library/Preferences/app.gembil.mac.plist
```

詳しくは[PRIVACY.md](PRIVACY.md)（英語）をご覧ください。

## よくある質問

<details>
<summary><strong>アプリを選んだのに、アイコンが隠れたままです</strong></summary>

アプリの場所を確認してください。macOSが表示したままにするのは、**アプリケーション**フォルダにあるアプリのアイコンだけです。アプリをそこに移して、開き直してください。アプリ自体に、アイコンを隠す設定がある場合もあります。
</details>

<details>
<summary><strong>アイコンの順番を変えるには？</strong></summary>

<kbd>⌘</kbd>を押しながら、アイコンやGembilの区切りを新しい場所へドラッグします。これはmacOSの機能で、順番もmacOSが覚えています。
</details>

<details>
<summary><strong>メニューバーにアイコンがないアプリも一覧に出るのはなぜ？</strong></summary>

アクセス許可がないため、Gembilにはどのアプリにアイコンがあるのかわかりません。そこで、起動中のアプリをすべて表示します。アイコンのない新しいアプリについてたずねることもあります。アイコンのないアプリを選んでも問題はありません。
</details>

<details>
<summary><strong>ハムスターが見つかりません</strong></summary>

**アプリケーション**フォルダからGembilをもう一度開いてください。すでに起動していれば、設定が開きます。アイコンを表示する場所が足りないときは、そこで**Compact menu bar**をオンにしてください。
</details>

<details>
<summary><strong>メニューバーの文字が読みにくいです</strong></summary>

文字を黒にするか白にするかは、macOSが壁紙から決めます。テーマはそれに合わせて変わり、**Strength**を最大にするといちばん読みやすくなります。単色は自動では変わりません。**Settings → Background**で**Strength**を下げるか、壁紙に近い色を選んでください。
</details>

<details>
<summary><strong>1台のMacを複数のアカウントで使っていても大丈夫ですか？</strong></summary>

はい。**アプリケーション**フォルダに一度インストールすれば使えます。設定はアカウントごとに保存されます。
</details>

<a id="build"></a>

## ソースからビルド

macOS 27と、Swift 6を含むAppleのCommand Line Tools（`xcode-select --install`）が必要です。Xcodeは不要です。

```bash
git clone https://github.com/molabi-lab/gembil.git
cd gembil
./scripts/build-app.sh
cp -R build/Gembil.app /Applications/
open /Applications/Gembil.app
```

| コマンド | 内容 |
| --- | --- |
| `swift test` | テストを実行 |
| `./scripts/build-app.sh` | `build/Gembil.app`を作成 |
| `./scripts/package.sh` | `build/Gembil.dmg`を作成 |
| `./design/screenshots.sh` | READMEの画像を実際のアプリから作成 |
| `./design/story.sh` | 実際のアプリからテーマを録画 |
| `./design/export.sh` | マスコットとアイコンを描き直す |

| フォルダ | 内容 |
| --- | --- |
| `Sources/GembilCore` | 設定、モード、表示したままにするアイコンの判断 |
| `Sources/MenuBarPrivate` | アイコンを隠すmacOSの内部機能の呼び出し |
| `Sources/Gembil` | アプリ本体（メニューバー、設定、ショートカット、アップデート） |
| `Sources/Gembil/Scenery` | テーマ（絵、キャラクター、物語） |
| `Tests/GembilTests` | ロジックと画面のテスト |

## 開発に参加

バグ報告、アイデア、翻訳の修正を歓迎します。このページの日本語はまだネイティブの確認を受けていないので、おかしな表現があればぜひ教えてください。macOSのアップデート後にアイコンが隠れなくなった場合は、macOSのバージョンを添えて[Issue](https://github.com/molabi-lab/gembil/issues)でお知らせください。まずは[CONTRIBUTING.md](CONTRIBUTING.md)（英語）をご覧ください。セキュリティの問題は[SECURITY.md](SECURITY.md)の手順で報告してください。

Gembilが役に立ったら、スターを付けていただけるとうれしいです。[Ko-fi](https://ko-fi.com/molabilab)や[Saweria](https://saweria.co/molabilab)でコーヒーをごちそうしていただくこともできます。同じ作者のアプリに、かわいいサブスクリマインダーの[Bonbil](https://github.com/molabi-lab/bonbil/blob/main/README.ja.md)、AIが何を変えたかを見せてくれる[Kumit](https://github.com/molabi-lab/kumit/blob/main/README.ja.md)、いっぱいになったMacをきれいにする石けんの[Busil](https://github.com/molabi-lab/busil/blob/main/README.ja.md)があります。

## ライセンス

Gembilは[Molabi Lab](https://github.com/molabi-lab)が制作し、権利を所有しています。コードは[PolyForm Noncommercialライセンス1.0.0](LICENSE)で公開しています。個人利用などの非商用目的であれば、使用、変更、共有ができます。販売などの商用利用には事前の許可が必要です。[Issue](https://github.com/molabi-lab/gembil/issues)でお問い合わせください。

macOSの内部機能の呼び出し方は[Hidden Bar](https://github.com/consolelabs/hidden)を参考にし、アップデートのインストールには[Sparkle](https://sparkle-project.org)を使用しています。どちらにも[別のライセンス](THIRD-PARTY-LICENSES.txt)が適用されます。

Gembilの名前、マスコット、アイコンはこのライセンスの**対象外**で、Molabi Labがすべての権利を留保します。これには、`Resources/Mascot`と`docs/images`の画像、`Resources/AppIcon.icns`、`design/mascot.py`と`Sources/Gembil/Scenery`にあるマスコットの絵が含まれます。

Gembilのビルドと実行、またはこのプロジェクトへの参加のためであれば、変更せずに使用できます。独自のバージョンを公開する場合は、別の名前、マスコット、アイコンを使ってください。

このページは翻訳です。内容が異なる場合は[英語版README](README.md#license)が優先されます。
