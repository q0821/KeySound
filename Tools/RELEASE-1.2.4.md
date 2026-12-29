# KeySound 1.2.4 完整版發佈交接

## 規格

以 GitHub Actions 執行紀錄 `52459742733` 的完整版 ZIP 為簽署來源，保留建置編號 9、茶軸 Z 鍵錄音修正與原有八種音效。正式成品須通過 Developer ID 簽署、Apple 公證、票證及 Gatekeeper 驗證，並確認 arm64 和 x86_64 架構與八種音效。

## 執行計畫

1. 下載並解壓指定 ZIP，核對 App 識別、版本、架構及音效。
2. 沿用原 App 二進位檔簽署，以保留已內嵌音效。所有中間產物存於 `.build/release-1.2.4/`。
3. 核對可用的公證設定，提交 Apple 公證。取得 Accepted 後附加票證、重打包並重新解壓驗證，最後計算 SHA-256。
4. 提供 ZIP、SHA-256 和目標 GitHub Release 供審閱。經確認後發佈並下載比對。

## 2026-12-29 14:41 台北時間驗證紀錄

- 已從指定 GitHub Actions 執行紀錄下載完整版。原 ZIP 的 SHA-256 是 `134d22ddfbe6c5ba7528179830bbe717aedc818b8871d67042887ba2a9e74f65`。
- 已核對 App 識別為 `io.github.q0821.KeyQuack.Mac`、版本 1.2.4、建置編號 9，且茶軸音效檔與本機 `90f93b2` 的檔案逐位元相同。
- 使用 1.2.3 相同的團隊 `8N33V8XXTX` 簽署，在兩個架構驗證 Developer ID、Hardened Runtime 與安全時間戳。arm64 原生及 x86_64 經 Rosetta 的中英文自我測試均有八種音效通過。
- 待送公證 ZIP 為 `.build/release-1.2.4/KeySound-1.2.4-notary-submission.zip`，SHA-256 為 `2c87f08a58d3b2d66257bd35527975eb4d1cc30d6acde0aa6e99c65beb9c2e27`。
- 本機鑰匙圈查不到 `KeySound` 公證設定。GitHub 未列出 repository 層級的 Actions Secrets 或自架 runner。取得同團隊可用的公證設定並確認提交後接續。Apple 公證、票證、Gatekeeper、獨立 Intel 實機、輸入監控與正式發佈均待完成。

## 2026-12-29 補查原發佈途徑

本機 Xcode Archives 的 `2026-12-24/KeySound-1.2.3.xcarchive` 保留 Developer ID 上傳紀錄及 `Accepted` 公證日誌。可以沿用 Xcode Organizer 路徑，以本次簽署完成的 App 製作新的本機 Archive。只沿用歸檔結構，不移植先前的提交紀錄、票證或除錯符號，避免把 1.2.3 的公證結果誤用於新版本。新 Archive 完成後先確認可用的提交途徑及外部提交授權。

新 Archive 已備妥，路徑為 `.build/release-1.2.4/KeySound-1.2.4.xcarchive`。歸檔 plist 通過檢查，二進位檔與已測試的簽署副本逐位元一致，並在 macOS 正常權限下通過雙架構簽章驗證。待確認後，使用 Xcode 的 Developer ID 上傳流程送交 Apple，目標團隊為 `8N33V8XXTX`。

## Apple 提交紀錄

2026-12-29 15:14（台北時間），Xcode 回報 `Uploaded KeySound` 與 `EXPORT SUCCEEDED`。Developer ID 提交 ID 為 `604D2000-97E9-49B9-9FF9-3814962E5548`，上傳建置編號 9。Archive 初始回報 Processing，接續讀取該提交的結果。

Apple 公證日誌回報 `Accepted`、`Ready for distribution`。從 Xcode 匯出含票證的 App，重打包後重新解壓驗證。通過雙架構 Developer ID 簽章、安全時間戳、Hardened Runtime、`stapler validate`、Gatekeeper（Notarized Developer ID）及 `syspolicy_check distribution`。音效資源與提交前逐位元一致，arm64 原生及 x86_64 Rosetta 的中英文自我測試都通過八種音效。

正式 ZIP 與 SHA-256 檔在 `.build/release-1.2.4/final/`，ZIP 雜湊為 `227007abf23051fc72837a835b2dfc364ecb7da129f1a258003cf4f9f023ea4a`。待確認後才建立 GitHub Release 並上傳，接著下載比對。獨立 Intel 實機及實際輸入監控尚未驗證。

## 發佈與本機替換

已建立公開 Release `v1.2.4`，目標是 `90f93b2`。從公開網址下載的 ZIP 與校驗檔均與正式本機產物逐位元相同，SHA-256 校驗通過。

本機替換規格與計畫：將 `/Applications/KeySound.app` 從 1.2.3 升至 1.2.4，先備份並驗證舊版，再以公開下載驗證後的 App 替換。保留相同 Bundle ID，安裝後核對版本、簽章、票證與啟動。遇到替換失敗時還原舊版。

本機 `/Applications/KeySound.app` 已替換為 1.2.4（建置 9）。已查核安裝位置的簽章、公證票證、Gatekeeper，並確認執行中的程式來自該位置。1.2.3 備份在 `.build/release-1.2.4/local-backup.KfMRVK/`，已實際解壓並驗證備份的版本、簽章與票證。
