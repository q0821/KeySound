# KeyQuack

讓 Mac 打字有紅軸、茶軸、青軸的聲音，或讓鴨子和青蛙陪你加班。

免費的 macOS 選單列小工具。沒有帳號、廣告、付費解鎖或網路連線。保留原本的輸入法，也不會改動送到其他 App 的按鍵。

[下載 KeyQuack 1.1.1 通用測試版](https://github.com/q0821/KeyQuack/raw/refs/heads/main/downloads/KeyQuack-1.1.1.zip) · Apple Silicon 與 Intel

更新前請先結束舊版。下載版採用本機簽章，尚未公證。若系統阻擋，請參考下方自行編譯說明。

SHA-256 `c68a7e412ac81d9e69887b202ddeaea7a63585f3c25a18fc8e6f26c644b0c491`

## 開始使用

1. 解壓縮 ZIP，在 macOS 13 以上開啟 KeyQuack.app。啟動時會直接顯示設定視窗。
2. 點音效就能試聽。試試空白鍵與 Enter，兩者的聲音也不同。
3. 打開右上角的「打字音效」開關，按「開啟輸入監控設定」。到「系統設定 → 隱私權與安全性 → 輸入監控」允許 KeyQuack。若系統要求，請結束並重新開啟。
4. 關閉視窗後仍會在背景執行。點選單列的鍵盤圖示或再次開啟 App，都可以叫回視窗。按「結束」才會完全退出。

建議先把 App 放到固定位置再授權。重新編譯或更換版本後，系統可能要求重新授權。

## 聲音

| 模式 | 按鍵反應 |
| --- | --- |
| 紅軸 | 較低沉，觸底聲輕 |
| 茶軸 | 中頻較明顯，帶短促的段落聲 |
| 青軸 | 兩段清脆的喀噠聲 |
| 鴨子 | 每按一下嘎一聲，Enter 拖長音 |
| 青蛙 | 低沉的呱聲，Enter 叫久一點 |

機械軸使用實錄。一般鍵會從四個聲音中選取，空白鍵、Enter 和刪除鍵另有獨立錄音。鴨子和青蛙是合成音。機械軸在按下與放開時各響一次。按住按鍵時會略過系統自動連發。單獨按下 Shift、Command 等修飾鍵不會發聲。藍牙耳機可能帶來延遲。

## 播放與效能

啟用後會預載所有聲音並保持音訊引擎運作，避免停頓後第一個按鍵要等待引擎重新啟動。關閉開關會暫停引擎。按鍵回呼只做分類和派送。裝置切換時若播放工作已超過 45 毫秒，會略過該次音效。

Keyboard sounds from Mechvibes (https://mechvibes.com) · © Hai Nguyen · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。錄音經裁切、淡出與音量調整，詳見 [素材說明](Resources/CREDITS.txt)。

## 隱私

- 試聽不需要輸入監控。啟用跨 App 音效後，使用唯讀事件監聽，僅區分按下、放開、自動連發和一般鍵、空白鍵、Enter、刪除鍵。
- 不解析字元，不儲存按鍵或輸入內容。只在本機儲存開關、音色與音量設定。
- 系統啟用安全輸入時暫停觸發音效。關閉開關會移除監聽。音量調成零只會靜音。
- 不需要麥克風或輔助使用權限。

## 自行編譯

需要近期的 Xcode 或 Command Line Tools。無第三方套件。以下指令會編譯本機架構、做本機簽章、執行測試並打包。

```sh
git clone https://github.com/q0821/KeyQuack.git
cd KeyQuack
./build.sh
open .build/KeyQuack.app
```

要同時編譯 Apple Silicon 和 Intel，請執行 `ARCHS="arm64 x86_64" ./build.sh`。輸出位於 `.build/KeyQuack.zip`。此版本採用 ad hoc 簽章，未經公證。若系統阻擋網路下載的版本，建議檢視原始碼後自行編譯。

測試可用 `.build/KeyQuack.app/Contents/MacOS/KeyQuack --self-test` 重跑，無須授權。實機驗收時請再確認選單列試聽、輸入監控授權、跨 App 打字、切換輸出裝置，以及關閉開關後停止發聲。
