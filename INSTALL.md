# 安裝 KeySound 1.2.2

[回到 README](README.md) · [English](INSTALL.en.md)

適用於 macOS 13 以上的 Apple Silicon 與 Intel Mac。可以先試聽，喜歡再授權。

> 這是 q0821 的 GitHub 版本，原名 KeyQuack。請先結束舊版。若已裝有另一款同名 App，請勿覆蓋或授權錯誤的版本。請用「顯示 App」確認位置。

## 1. 下載並放到固定位置

1. 從本專案下載 [KeySound-1.2.2.zip](https://github.com/q0821/KeyQuack/raw/refs/heads/main/downloads/KeySound-1.2.2.zip)。GitHub「Code → Download ZIP」提供的是原始碼。
2. 若已在使用舊版，從選單列的鍵盤圖示打開視窗，按「結束」。想保留舊版時，先備份舊的 ZIP，避免同時執行兩份 App。
3. 連按兩下 ZIP，把 **KeySound.app** 拖進 Finder 的「應用程式」。從該位置開啟，確認視窗標題為 **KeySound 1.2.2**。

**若 macOS 無法驗證開發者**，這版採本機簽章，尚未經 Apple 公證。先確認來源與檔案完整性。只有在確認信任這份下載時，才依 [Apple 說明](https://support.apple.com/zh-tw/102445)檢視「系統設定 → 隱私權與安全性」中的「強制打開」選項。若顯示惡意軟體、檔案損毀或校驗值不符，請停止安裝。無須關閉系統安全防護。

<details>
<summary>如何比對 ZIP 的 SHA-256</summary>

若 ZIP 存在預設的「下載項目」，請在「終端機」執行以下指令。

```sh
shasum -a 256 ~/Downloads/KeySound-1.2.2.zip
```

1.2.2 ZIP 應顯示 `fed0d8cb3c981e6fc84a90af587c851dd44e41f988b5cb3c6dbc3000f12acf64`。相同代表檔案與此版本一致，無法取代 Apple 公證。

</details>

## 2. 試聽並允許跨 App 播放

1. 把音量調到約 40%，點「茶軸」和「一般鍵」。這時就應有聲音。
2. 打開右上角的 **打字音效**。若顯示「只能試聽」，按 **開啟輸入監控設定**。
3. 在 **系統設定 → 隱私權與安全性 → 輸入監控** 開啟 **KeySound**。若沒有列出，按「＋」選擇剛放在「應用程式」的 KeySound.app。不要開啟 Dev.app 或其他程式的權限。
4. 如有要求，請本人在 macOS 畫面使用 Touch ID 或密碼驗證。選擇「結束並重新打開」，或手動結束並重開 KeySound。
5. 看到 **已連線** 後，在「文字編輯」新增空白文件，輸入 `1234` 再按 ⌫。確認留下 `123` 且有聲音。關閉 KeySound 視窗後再試一次，確認背景播放正常。

輸入監控會讓 App 接收其他 App 的鍵盤事件。KeySound 只用它選擇音效，不儲存輸入內容。若只想試聽，可保持開關關閉。

## 3. 切換語言與停止播放

- **語言**　預設跟隨 macOS。要單獨切換，前往「系統設定 → 一般 → 語言與地區 → 應用程式」，按「＋」選 KeySound，指定「繁體中文」或「English」，再重開 App。若已列出，直接更改語言即可。
- **暫停**　點選單列的鍵盤圖示，關閉「打字音效」。調到 0% 只會靜音。
- **移除**　結束 KeySound，在「輸入監控」關掉其權限，再把 KeySound.app 移到垃圾桶。

## 常見問題

| 狀況 | 處理方式 |
| --- | --- |
| 試聽也沒聲音 | 確認 App 音量、Mac 音量與「系統設定 → 聲音 → 輸出」。先用內建喇叭試一次。 |
| 試聽正常，打字沒聲音 | 確認「打字音效」已開啟，回到 KeySound 按「重新檢查」。若仍顯示「只能試聽」，請結束並重開。 |
| 更新後系統已允許，App 還是讀不到 | 按「顯示 App」確認位置。結束 KeySound，只移除輸入監控中過期的 KeySound 項目，再用「＋」加入剛確認的 App，開啟權限後重開。勿重設其他 App。 |
| 已連線，只有部分欄位或按鍵沒聲音 | 在一般文字文件測試。安全輸入、按住自動連發、部分亮度及音量鍵可能不發聲。 |
| 聲音重疊或有延遲 | 確認只開一份 KeySound，暫停其他打字音效工具，再比較內建喇叭與藍牙耳機。 |
| 只有四種音效 | 自行編譯預設含三種機械軸和鋼琴。若要動物音效，請使用上方的完整下載版。 |

[Apple 輸入監控說明](https://support.apple.com/zh-tw/guide/mac-help/mchl4cedafb6/mac) · [App 語言設定](https://support.apple.com/zh-tw/guide/mac-help/mh26684/mac)
