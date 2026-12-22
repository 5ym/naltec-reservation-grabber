# naltec-reservation-grabber

検査レーンの予約において一部事業者が不当に予約を寡占状態にありそれに対抗するためのものです。  
あくまでも個人使用の範囲にとどめてください。  
このツールを利用して出たいかなる損害も当方では責任を負いかねます。  

`Bun.WebView` (Chromium バックエンド) を使用しており、Docker コンテナ内でのみ動作します。

## 使い方

`wslc` でも `docker` でも同じように動きます。

```shell
wslc run --rm -it --pull always ghcr.io/5ym/naltec-reservation-grabber
```

足りない値はその場で聞きます。環境変数で渡したものは聞きません。パスワードはコマンドの履歴に残るので、渡さずに打つのがおすすめです。

```shell
wslc run --rm -it --pull always -e NALTEC_ID=user@example.com -e CHASSIS_NO=ABC123-4567890 -e TARGET_MONTH=9 -e TARGET_DAY=15 -e INSP_TYPE=1 ghcr.io/5ym/naltec-reservation-grabber
```

| 環境変数 | 内容 |
| --- | --- |
| `NALTEC_ID` | メールアドレス |
| `NALTEC_PASSWORD` | パスワード |
| `CHASSIS_NO` | 予約をした車両の車体番号 |
| `TARGET_MONTH` | 予約したい月 |
| `TARGET_DAY` | 予約したい日 |
| `INSP_TYPE` | 検査種別 1:継続検査 2:中古新規 3:新車新規 4:その他新規 5:構造変更 |
| `LOCATION_NUMBER` | 予約画面において表示されるnaltec事務所のボタン要素の番号 (例 42:袖ヶ浦、省略時 41) |
| `ROUND` | 予約したいラウンド数 (省略時 1) |
| `VEHICLE_CLASS` | 車両タイプ 1:普通車 2:中型大型 3:大型特殊 (省略時 1) |
| `INTERVAL_SECONDS` | 再試行間隔の秒数 (省略時 30。30 より短くはできません) |
| `STEP_SECONDS` | 画面を進める前に待つ秒数 (省略時 3。3 より短くはできません) |

希望日に空きが無ければ何もせず、空くまで確認を続けます。同じ日の別のラウンドが空いていればそれを取り、希望のラウンドが空けば変更します。

サイトに負荷をかけないよう、人が操作するくらいの速さで画面を進めます。画像認証が出たときは止まるので、続きはブラウザで予約してください。

希望日で予約が取れると、コンテナは自動で終了します。途中でやめるときは Ctrl+C を押します。

イメージは Intel / AMD の CPU 用です。ARM では、clone して `docker build -t grabber .` で作ってください。
