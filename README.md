# KeyQuack

讓 Mac 打字有紅軸、茶軸、青軸的聲音，也能彈鋼琴，或讓狗狗、貓咪、鴨子和青蛙陪你打字。

免費的 macOS 選單列小工具。沒有帳號、廣告、付費解鎖或網路連線。保留原本的輸入法，也不會改動送到其他 App 的按鍵。

[下載 KeyQuack 1.2.0 通用測試版](https://github.com/q0821/KeyQuack/raw/refs/heads/main/downloads/KeyQuack-1.2.0.zip) · Apple Silicon 與 Intel

更新前請先結束舊版。1.2.0 使用獨立的 App 識別碼，開關和授權不沿用 1.1.x。下載版採用本機簽章，尚未公證。若系統阻擋，請參考下方自行編譯說明。

SHA-256 `a159658d68d83e153965627b3bb11020966cba24ab4d295d951817b77de0c80b`

## 開始使用

1. 解壓縮 ZIP，在 macOS 13 以上開啟 KeyQuack.app。啟動時會直接顯示設定視窗。
2. 點音效就能試聽。下方可比較一般鍵、空白鍵、Enter、Backspace、Del 與功能鍵。按「音源與授權」可查看作者和授權。
3. 打開右上角的「打字音效」開關，按「開啟輸入監控設定」。到「系統設定 → 隱私權與安全性 → 輸入監控」允許 KeyQuack。若系統要求，請結束並重新開啟。
4. 關閉視窗後仍會在背景執行。點選單列的鍵盤圖示或再次開啟 App，都可以叫回視窗。按「結束」才會完全退出。

建議先把 App 放到固定位置再授權。重新編譯或更換版本後，系統可能要求重新授權。

## 試聽正常，打字卻沒聲音

先看視窗上的狀態。只有顯示「已連線」時才會在其他 App 打字時播放。若顯示「只能試聽」，請先確認系統的輸入監控清單已開啟 KeyQuack，再切回 App 或按「重新檢查」。程式不會定時輪詢權限。

若更新後系統仍顯示已允許，程式卻沒有取得授權，按「顯示 App」確認目前版本的位置。結束程式，於輸入監控清單只移除舊的 KeyQuack 項目，再加入該位置的 App，開啟權限並重新啟動。若使用自己的簽署身分，可在編譯時設定環境變數 `CODE_SIGN_IDENTITY`，每次使用相同的有效簽署身分。

## 聲音

| 模式 | 按鍵反應 |
| --- | --- |
| 紅軸 | 較低沉，觸底聲輕 |
| 茶軸 | 中頻較明顯，帶短促的段落聲 |
| 青軸 | 兩段清脆的喀噠聲 |
| 鋼琴 | 三角鋼琴實錄。字母每排由左至右逐漸升高，空白鍵 C3、Enter G3 |
| 狗狗 | 小鍵短吠，大鍵厚實，Backspace 嗚咽、Del 急吠 |
| 貓咪 | 小鍵輕喵，大鍵較低，Backspace 和 Del 有不同情緒 |
| 鴨子、青蛙 | 各四段叫聲，依鍵位變換速度、音高與長短 |

三種機械軸各有 78 組按下與放開的配對錄音。左右修飾鍵與數字鍵盤共用對應音效。按住鍵時略過系統自動連發。Mac 上的 ⌫ 對應 Backspace，Fn + ⌫ 對應向前刪除 Del。

鋼琴的一般鍵使用五聲音階。當系統送出標準功能鍵事件時，F1 至 F12 依序彈奏 C4 到 B4，每鍵相隔半音。亮度或音量控制不一定會送出這些事件。動物模式共使用 24 段叫聲，狗、貓各八段，鴨、蛙各四段。F1 至 F12 使用不同音高與音色組合。連打時，前一聲動物叫聲會在 12 毫秒內淡出。

## 播放與效能

啟用後會預載所有聲音並保持音訊引擎運作，避免停頓後第一個按鍵要等待引擎重新啟動。關閉開關會暫停引擎。按鍵回呼只做分類和派送。裝置切換時若播放工作已超過 45 毫秒，會略過該次音效。

## 音源與授權

- Keyboard sounds from Mechvibes (https://mechvibes.com) · © Hai Nguyen · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。[鍵盤錄音](https://github.com/hainguyents13/mechvibes/tree/HEAD/soundpacks/keyboard)經裁切、配對、調整音量、淡入淡出與無損壓縮。
- [Salamander Grand Piano V2](https://github.com/Tonejs/audio/tree/master/salamander) · Alexander Holm · [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)。採用 13 個 MP3 取樣，經裁切、重取樣、移調、調整音量、淡出與無損壓縮。
- 動物叫聲由 [ElevenLabs](https://elevenlabs.io) 生成並經剪輯、調音，僅整合於免費非商用下載版，不提供獨立音檔。上述 CC 授權各自適用於對應錄音。

完整的[素材說明](Resources/CREDITS.txt)也隨 App 出貨。

## 隱私

- 試聽不需要輸入監控。啟用跨 App 音效後，使用唯讀事件監聽，依實體鍵碼、修飾鍵狀態、按下、放開及自動連發選擇音效。
- 不解析字元，不儲存按鍵或輸入內容。只在本機儲存開關、音色與音量設定。
- 系統啟用安全輸入時暫停觸發音效。關閉開關會移除監聽。音量調成零只會靜音。
- 不需要麥克風或輔助使用權限。

## 自行編譯

下載版含八種音效。公開原始碼預設可編譯三種機械軸與鋼琴。若要自行加入動物模式，可在編譯前將有權使用的素材存為 `.build/creatures.wav`，格式為 24 kHz 單聲道 16-bit PCM，依狗、貓、鴨、蛙順序排列 8、8、4、4 段，各 8400 幀，用靜音補齊。使用自己的素材時請同步更新授權說明。

需要近期的 Xcode 或 Command Line Tools。無第三方套件。以下指令會編譯本機架構、做本機簽章、執行測試並打包。

```sh
git clone https://github.com/q0821/KeyQuack.git
cd KeyQuack
./build.sh
open .build/KeyQuack.app
```

要同時編譯 Apple Silicon 和 Intel，請執行 `ARCHS="arm64 x86_64" ./build.sh`。輸出位於 `.build/KeyQuack.zip`。此版本採用 ad hoc 簽章，未經公證。若系統阻擋網路下載的版本，建議檢視原始碼後自行編譯。

測試可用 `.build/KeyQuack.app/Contents/MacOS/KeyQuack --self-test` 重跑，無須授權。實機驗收時請再確認選單列試聽、輸入監控授權、跨 App 打字、切換輸出裝置，以及關閉開關後停止發聲。
