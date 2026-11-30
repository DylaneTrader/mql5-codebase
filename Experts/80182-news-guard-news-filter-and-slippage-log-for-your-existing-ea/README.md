# News Guard — news filter and slippage log for your existing EA

- **Catégorie** : Experts
- **Auteur** : [Masako Katayama](https://www.mql5.com/en/users/htstar_trader)
- **Publié** : 2026-11-28T16:09Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80182
- **Fichiers** : `NewsGuardExampleEA.mq5`, `NewsGuard.mqh`

> A bolt-on module (.mqh) plus a ready integration example: a news filter that keeps your EA out of new entries around economic releases using only the built-in MT5 calendar, no DLL and no WebRequest and a slippage log that records, for every fill, the difference between the price you asked for and the price you got.

## Description

![](https://c.mql5.com/18/562/1000015017.png)ほぼすべてのEAがライブトレードで2つの問題に直面します。1つ目は、発表を事前に知らされていないため、ニュースの急騰時にトレードを開始してしまうことです。2つ目は、約定価格と要求価格が記録されていないため、数週間後に実際の約定コストが分からなくなってしまうことです。News Guardは、ストラテジーに手を加えることなく、これらの問題を両方とも解決する小型モジュールです。

### 1) ニュースフィルター（クラスCNewsGuard）

* チャートシンボルの2つの通貨（EURUSDはユーロと米ドルの発表を監視します）について、MT5に組み込まれている経済カレンダー（CalendarValueHistory）を読み取ります。金属や指数については通貨の上書きが可能です（金は通常米ドルのみで済みます）。
* 静止期間を設定します。リリース前後の何分間、新規エントリがブロックされるか、また、中程度の重要度のリリースもカウントするか、それとも重要度の高いリリースのみをカウントするかを設定できます。
* あなたのコードは IsBlocked() という 1 つの質問をするだけで、ログに記録したり表示したりする準備ができた、平易な言葉で理由が返されます ("2026年1月9日15時30分時点の非農業部門雇用者数 (USD) — 30分前/15分後の期間内")。
* NextEvent() は、パネルとログの次回のリリース予定日を通知します。
* 正直な障害モード：カレンダーがデータを返さない場合（オフライン時、またはカレンダーが空になる可能性があるストラテジーテスターの場合）、モジュールはすべてが正常であるかのように装うのではなく、CALENDAR\_UNAVAILABLE を報告します。EA は、これが何を意味するかを決定します。この例には、「fail closed」スイッチがあります。

### 2) スリップログ（クラス CSlippageLog）

* EAが注文を送信すると、NoteRequest(注文チケット、価格)で要求価格を記録します。
* 取引が成立すると (OnTradeTransaction)、OnDeal() はスリッページをポイント単位で計算します (買いと売りの両方で、プラスは常に「要求されたよりも悪い」ことを意味します)。そして、次の内容の CSV 行を 1 つ追加します: time、symbol、deal、order、type、volume、request、executed、slippage。
* 実行中の統計情報はメモリに保持されます。記録された約定件数、平均スリッページ、最悪スリッページ、および要求価格が記録されずに到着した取引数などが含まれます。

### それができないこと

このモジュールは注文の送信、変更、決済を一切行わず、エントリーの決定も行いません。質問に答え、記録を保持するだけで、EAが完全な制御権を保持します。サンプルEAのエントリーシグナルは常にfalseを返すプレースホルダーであり、サンプルEA自体がトレードを行うことはありません。パネル、配線、およびコード内にマークされた正確な統合ポイントを示します。

### 設定

1. NewsGuard.mqh を EA と同じフォルダ (または MQL5\Include フォルダ) に配置してください。
2. NewsGuardExampleEAをチャートにアタッチして、パネルとログの動作を確認してください。
3. 独自のEAで使用するには、#include "NewsGuard.mqh" を追加し、2つのオブジェクトを作成し、エントリーの前にNewEntryAllowed()を要求し（例のOnTickに示されているパターン）、各注文送信後にNoteRequest()を呼び出し、OnTradeTransactionからスリッページログに取引を転送します。

### サンプルEAの入力項目（平易な言葉で説明）

* リリース前後のブロック時間（静止時間） ― 静止時間枠のサイズ。
* どのリリースがカウントされるのか ― 高リリースのみか、それとも高リリースと中リリースか。
* 通貨の上書き — シンボル名に、関心のある通貨が含まれていない場合に使用します。
* カレンダーが利用できない場合にエントリをブロックする ― フェイルクローズスイッチ。
* 更新間隔、スリップページファイル名、共通ファイルフォルダの切り替え、パネルのオン/オフ。

無料でどなたでもご利用いただけます。これは、測定およびリスク管理ツールの小規模シリーズの一部です。著者はMT5用の表示、測定、リスク管理ユーティリティを開発しており、MQL5フリーランスサービスを通じてカスタム開発も請け負っています。
