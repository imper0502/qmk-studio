# Workspace Rules

## 不用問，直接做
- 讀檔、搜尋、跑測試、編譯、lint、`make draw`、在隔離環境驗證、清掉自己建立的暫存檔與 volume。
- 在本機建立 commit（訊息照 repo 既有格式：`<路徑>: <改完後的狀態>`，空一行，英文段落說明）。

## 一定要先問
- `git push`、`git push --force*`、改寫已 push 的 history。
- 刪除或覆寫 repo 以外不是你建立的東西。
- 需求有歧義、需要我做決定的地方。這時一次把所有問題列出來，附上你的建議選項。

## 省時間
- 編譯 `.hex` 時除非我另外要求，不然只編 `temperance:imper0502`（驗證 commit 時仍依 `qmk.json` 全編）。
- 互不相依的工作同時跑：多個 commit 的驗證各用一份 volume 副本，同時開多個 container；編譯加 `-j`。
- 長時間的指令放到背景，等待時先做下一件不相依的事。
- 檔案樹和已驗證過的 commit 完全相同（`git rev-parse <commit>^{tree}` 一樣）時，沿用之前的結果，不要重跑。
- 中途不用回報進度，做完一次給總結。總結包含：做了什麼、驗證結果（測試數量、各 target）、還沒做的事、需要我決定的事。
- 中途只有在失敗兩次或需要我決定時才停下來。

## 已知的坑
- PowerShell 5.1 不能用管線傳 `git archive` 的輸出給 `tar`（二進位資料會損壞），要用 `git archive -o <file>` 先輸出成檔案。
- PowerShell 的 `curl` 是 `Invoke-WebRequest` 的別名，要用 `curl.exe`。
- 驗證前一定要清掉建置快取，並從輸出確認真的有重跑（例如測試數量對得上）。
