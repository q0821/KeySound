<img src="Artwork/KeySound.png" width="104" alt="KeySound">

# KeySound by q0821

**繁體中文** · [English](README.en.md)

**KeySound，打字就是要去爽。**

按一下字母鍵，小狗汪一聲。敲下空白鍵，換大狗接話。切到貓咪模式，打錯字按 ⌫，牠還會抗議。

這個免費的 Mac 選單列小工具也能讓鴨子和青蛙陪你打字，或把 A、S、D、F、G 變成鋼琴鍵。想聽機械鍵盤的喀噠聲，還有紅軸、茶軸和青軸實錄。

**[下載 KeySound 1.2.3](https://github.com/q0821/KeySound/raw/refs/heads/main/downloads/KeySound-1.2.3.zip)**　·　[安裝與疑難排解](INSTALL.md)　·　[音源與授權](Resources/CREDITS.txt)

macOS 13 以上 · Apple Silicon 與 Intel · 繁體中文、English · 免費 · 離線使用

> 1.2.3 下載版含八種音效，已使用 Developer ID 簽署並通過 Apple 公證。本專案原名 KeyQuack，由 q0821 維護，與 Mac App Store 上同名產品無關。升級後 macOS 可能要求重新授權。

## 第一次使用

1. 解壓縮，把 **KeySound.app** 拖到「應用程式」後開啟。
2. 點「狗狗」，再按「一般鍵」和「空白鍵」試聽大小狗的叫聲。試聽不需要輸入監控。
3. 打開右上角「打字音效」，按「開啟輸入監控設定」，只允許 **KeySound**。依提示結束並重開。
4. 看到 **已連線** 後，在「文字編輯」的空白文件打幾個字。關閉 KeySound 視窗後音效會繼續播放，點選單列的鍵盤圖示就能叫回視窗。

卡在「只能試聽」或更新後沒聲音？請看[安裝教學](INSTALL.md)。想停止監聽，關掉「打字音效」或按「結束」即可。

## 八種聲音

| 音效 | 可以試試 |
| --- | --- |
| 狗狗、貓咪 | 各八段叫聲。比較一般鍵和大鍵，再按 Backspace（⌫）和向前刪除（Fn + ⌫）聽不同情緒。 |
| 鴨子、青蛙 | 各四段叫聲，依鍵位變換速度、音高與長短。連打時上一聲會在 12 毫秒內淡出。 |
| 鋼琴 | 從 A、S、D、F、G 依序往右彈。字母每排由低到高，空白鍵是 C3，Enter 是 G3。標準 F1 到 F12 從 C4 到 B4，每鍵升半音。 |
| 紅軸、茶軸、青軸 | 分別偏輕柔、沉穩、清脆。每種都有 78 組按下與放開的實錄，試著慢慢按下再放開空白鍵。 |

「按鍵試聽」不會輸入或刪除文字。若最上排按鍵用來調亮度或音量，可從「功能鍵」選單試聽。長按不會跟著系統自動連發。

## 隱私與效能

輸入監控讓 KeySound 能在其他 App 使用中接收鍵盤事件。它依實體鍵碼、按下或放開、修飾鍵狀態挑選音效，不解析字元、不儲存按鍵歷史，也不傳送輸入內容。偏好設定只保存在本機。無需帳號、麥克風或輔助使用權限。

啟用時預載音效，透過唯讀監聽把播放工作交給背景佇列。超過 45 毫秒的過期播放請求會被略過。系統啟用安全輸入時暫停觸發音效。音量歸零只會靜音。

## 程式碼與音源授權

**[MIT](LICENSE) 只適用於 KeySound 自製程式碼與文件。** 散布程式碼時請保留著作權及授權聲明。音效另依下列條款處理，包含下載版中內嵌的音效。

- Keyboard sounds from [Mechvibes](https://mechvibes.com) · © Hai Nguyen · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。[鍵盤錄音](https://github.com/hainguyents13/mechvibes/tree/HEAD/soundpacks/keyboard)經裁切、配對、重取樣、調整音量、淡入淡出與無損壓縮。
- [Salamander Grand Piano V2](https://github.com/Tonejs/audio/tree/master/salamander) · Alexander Holm · [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)。13 個取樣經裁切、重取樣、移調、調整音量、淡出與無損壓縮。
- 動物音效由 [ElevenLabs](https://elevenlabs.io) 生成，經剪輯、調音，整合於免費非商用下載版。未授予獨立散布權。請勿拆出製作音效包。若要商用，請先確認[適用條款第 4 附件](https://elevenlabs.io/creative-terms)與生成時的方案權利，或改用自行取得授權的音效。

App 內的「音源與授權」列出[完整來源與修改說明](Resources/CREDITS.txt)。各項授權只涵蓋對應素材。

## 自行編譯

安裝近期的 Xcode 或 Command Line Tools 後執行以下指令。公開原始碼預設會編出三種機械軸與鋼琴，無須下載額外套件。

```sh
git clone https://github.com/q0821/KeySound.git
cd KeySound
./build.sh
open .build/KeySound.app
```

腳本會編譯本機架構、簽章、執行自測並產生 `.build/KeySound.zip`。通用版用 `ARCHS="arm64 x86_64" ./build.sh`。如有簽署身分可設定 `CODE_SIGN_IDENTITY`。執行 `.build/KeySound.app/Contents/MacOS/KeySound --self-test` 可在無輸入監控權限下重跑測試。

若要加入自己的動物音效，請在編譯前提供有使用權的 `.build/creatures.wav`（24 kHz 單聲道、16-bit PCM）。依狗、貓、鴨、蛙順序排入 8、8、4、4 段，每段 8400 幀，用靜音補齊。請同步更新兩種語言的授權說明。
