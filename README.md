# 🎮 FPGA Dual-Player Tetris Arcade (純硬體雙人俄羅斯方塊)

本專題利用 Verilog 硬體描述語言，於 FPGA 開發板上實現一款支援雙人即時對戰的俄羅斯方塊遊戲機。全程摒棄 CPU 核心與高階軟體語言，以純數位邏輯電路（Combinational & Sequential Logic）從零建構遊戲物理引擎與影像渲染管線。

## ✨ 核心技術亮點 (Technical Highlights)

* **純硬體實時渲染 (Zero-Latency VGA Rendering)** 完全不使用耗費資源的 Frame Buffer (影像記憶體)。透過空間座標降維映射與硬體多工器 (Priority Encoder)，實時計算像素並輸出 640x480@60Hz 的無延遲畫面，包含幾何拼湊的硬體字體。
* **模組化雙核引擎 (Dual-Core Tetris Engine)**
  實作兩組完全獨立的 7-State FSM (有限狀態機) 作為遊戲大腦。並利用 `pending_garbage` 非同步緩衝暫存器，解決雙人互相發動消行攻擊時的讀寫衝突 (Read-Write Conflict)。
* **防呆矩陣鍵盤與單脈衝轉換 (Edge-Triggered Control)**
  針對 4x3 實體鍵盤實作硬體防鬼影與除彈跳機制，並利用位移暫存器轉換出 One-Pulse (單脈衝) 邊緣觸發訊號，達成電競級的精準方塊位移手感。
* **物理真亂數生成 (LFSR Seed Generation)**
  利用系統 100MHz 系統時脈驅動 LFSR (線性回饋移位暫存器)，結合人類按鍵輸入的物理延遲，擷取出具備高度隨機性的方塊種子，取代軟體的 `rand()` 函數。

## 📂 模組架構說明 (Module Architecture)

* `Top_Tetris.v`：系統頂層模組，負責時脈除頻、裁判機制 (Tie-Breaker) 與跨模組資料流路由。
* `Tetris_Engine.v`：核心 FSM，處理方塊生成、碰撞雷達、觸底固化與滿行下壓演算法。
* `VGA_Controller.v`：硬體顯示卡，處理 VGA 時序、雙圖層疊加與 RGB 調色盤解碼 (LUT)。
* `Keypad_Scanner.v`：外部硬體鍵盤掃描控制器。
* `Seven_Segment_Driver.v`：動態掃描多工器，負責 BCD 解碼與勝負判定字元顯示。
