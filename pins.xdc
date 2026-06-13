## ===================================================================
## Nexys 4 DDR 雙人俄羅斯方塊 - 完整腳位約束檔 (XDC)
## ===================================================================

## -------------------------------------------------------------------
## 1. 系統時脈 (Clock) - 100 MHz
## -------------------------------------------------------------------
set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { clk }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {clk}];

## -------------------------------------------------------------------
## 2. 系統重置 (Reset) - 使用中間按鈕 BTNC
## -------------------------------------------------------------------
set_property -dict { PACKAGE_PIN N17   IOSTANDARD LVCMOS33 } [get_ports { rst }];

## -------------------------------------------------------------------
## 3. VGA 顯示輸出 (12-bit Color)
## -------------------------------------------------------------------
# Red (vga_r)
set_property -dict { PACKAGE_PIN A3    IOSTANDARD LVCMOS33 } [get_ports { vga_r[0] }];
set_property -dict { PACKAGE_PIN B4    IOSTANDARD LVCMOS33 } [get_ports { vga_r[1] }];
set_property -dict { PACKAGE_PIN C5    IOSTANDARD LVCMOS33 } [get_ports { vga_r[2] }];
set_property -dict { PACKAGE_PIN A4    IOSTANDARD LVCMOS33 } [get_ports { vga_r[3] }];

# Green (vga_g)
set_property -dict { PACKAGE_PIN C6    IOSTANDARD LVCMOS33 } [get_ports { vga_g[0] }];
set_property -dict { PACKAGE_PIN A5    IOSTANDARD LVCMOS33 } [get_ports { vga_g[1] }];
set_property -dict { PACKAGE_PIN B6    IOSTANDARD LVCMOS33 } [get_ports { vga_g[2] }];
set_property -dict { PACKAGE_PIN A6    IOSTANDARD LVCMOS33 } [get_ports { vga_g[3] }];

# Blue (vga_b)
set_property -dict { PACKAGE_PIN B7    IOSTANDARD LVCMOS33 } [get_ports { vga_b[0] }];
set_property -dict { PACKAGE_PIN C7    IOSTANDARD LVCMOS33 } [get_ports { vga_b[1] }];
set_property -dict { PACKAGE_PIN D7    IOSTANDARD LVCMOS33 } [get_ports { vga_b[2] }];
set_property -dict { PACKAGE_PIN D8    IOSTANDARD LVCMOS33 } [get_ports { vga_b[3] }];

# Sync
set_property -dict { PACKAGE_PIN B11   IOSTANDARD LVCMOS33 } [get_ports { hsync }];
set_property -dict { PACKAGE_PIN B12   IOSTANDARD LVCMOS33 } [get_ports { vsync }];


## -------------------------------------------------------------------
## 4. Player 1 輸入: 4x3 矩陣鍵盤 (連接至 Pmod JA, 7-pin)
## -------------------------------------------------------------------
# 上排 JA1 ~ JA4 作為 Row 輸出
set_property -dict { PACKAGE_PIN C17   IOSTANDARD LVCMOS33 } [get_ports { p1_row[0] }];
set_property -dict { PACKAGE_PIN D18   IOSTANDARD LVCMOS33 } [get_ports { p1_row[1] }];
set_property -dict { PACKAGE_PIN E18   IOSTANDARD LVCMOS33 } [get_ports { p1_row[2] }];
set_property -dict { PACKAGE_PIN G17   IOSTANDARD LVCMOS33 } [get_ports { p1_row[3] }];

# 下排 JA7 ~ JA9 作為 Column 輸入 (只用 3 根)
set_property -dict { PACKAGE_PIN D17   IOSTANDARD LVCMOS33 } [get_ports { p1_col[0] }];
set_property -dict { PACKAGE_PIN E17   IOSTANDARD LVCMOS33 } [get_ports { p1_col[1] }];
set_property -dict { PACKAGE_PIN F18   IOSTANDARD LVCMOS33 } [get_ports { p1_col[2] }];

# ⚠️ 啟用 Column 的內部下拉電阻 (防止未按下時浮接亂跳)
set_property PULLDOWN true [get_ports {p1_col[0]}];
set_property PULLDOWN true [get_ports {p1_col[1]}];
set_property PULLDOWN true [get_ports {p1_col[2]}];


## -------------------------------------------------------------------
## 5. Player 2 輸入: 4x3 矩陣鍵盤 (連接至 Pmod JB, 7-pin)
## -------------------------------------------------------------------
# 上排 JB1 ~ JB4 作為 Row 輸出
set_property -dict { PACKAGE_PIN D14   IOSTANDARD LVCMOS33 } [get_ports { p2_row[0] }];
set_property -dict { PACKAGE_PIN F16   IOSTANDARD LVCMOS33 } [get_ports { p2_row[1] }];
set_property -dict { PACKAGE_PIN G16   IOSTANDARD LVCMOS33 } [get_ports { p2_row[2] }];
set_property -dict { PACKAGE_PIN H14   IOSTANDARD LVCMOS33 } [get_ports { p2_row[3] }];

# 下排 JB7 ~ JB9 作為 Column 輸入 (只用 3 根)
set_property -dict { PACKAGE_PIN E16   IOSTANDARD LVCMOS33 } [get_ports { p2_col[0] }];
set_property -dict { PACKAGE_PIN F13   IOSTANDARD LVCMOS33 } [get_ports { p2_col[1] }];
set_property -dict { PACKAGE_PIN G13   IOSTANDARD LVCMOS33 } [get_ports { p2_col[2] }];

# ⚠️ 啟用 Column 的內部下拉電阻
set_property PULLDOWN true [get_ports {p2_col[0]}];
set_property PULLDOWN true [get_ports {p2_col[1]}];
set_property PULLDOWN true [get_ports {p2_col[2]}];


## -------------------------------------------------------------------
## 6. 七段顯示器計分板 (Seven Segment Display)
## -------------------------------------------------------------------
# 七段顯示器資料段 (CA ~ CG) - Active Low
set_property -dict { PACKAGE_PIN T10   IOSTANDARD LVCMOS33 } [get_ports { seg_data[0] }]; # CA
set_property -dict { PACKAGE_PIN R10   IOSTANDARD LVCMOS33 } [get_ports { seg_data[1] }]; # CB
set_property -dict { PACKAGE_PIN K16   IOSTANDARD LVCMOS33 } [get_ports { seg_data[2] }]; # CC
set_property -dict { PACKAGE_PIN K13   IOSTANDARD LVCMOS33 } [get_ports { seg_data[3] }]; # CD
set_property -dict { PACKAGE_PIN P15   IOSTANDARD LVCMOS33 } [get_ports { seg_data[4] }]; # CE
set_property -dict { PACKAGE_PIN T11   IOSTANDARD LVCMOS33 } [get_ports { seg_data[5] }]; # CF
set_property -dict { PACKAGE_PIN L18   IOSTANDARD LVCMOS33 } [get_ports { seg_data[6] }]; # CG

# 七段顯示器選擇腳位 (AN0 ~ AN7) - Active Low
set_property -dict { PACKAGE_PIN J17   IOSTANDARD LVCMOS33 } [get_ports { seg_en[0] }]; # AN0 (最右邊, P2 個位數)
set_property -dict { PACKAGE_PIN J18   IOSTANDARD LVCMOS33 } [get_ports { seg_en[1] }]; # AN1
set_property -dict { PACKAGE_PIN T9    IOSTANDARD LVCMOS33 } [get_ports { seg_en[2] }]; # AN2
set_property -dict { PACKAGE_PIN J14   IOSTANDARD LVCMOS33 } [get_ports { seg_en[3] }]; # AN3 (P2 千位數)
set_property -dict { PACKAGE_PIN P14   IOSTANDARD LVCMOS33 } [get_ports { seg_en[4] }]; # AN4 (P1 個位數)
set_property -dict { PACKAGE_PIN T14   IOSTANDARD LVCMOS33 } [get_ports { seg_en[5] }]; # AN5
set_property -dict { PACKAGE_PIN K2    IOSTANDARD LVCMOS33 } [get_ports { seg_en[6] }]; # AN6
set_property -dict { PACKAGE_PIN U13   IOSTANDARD LVCMOS33 } [get_ports { seg_en[7] }]; # AN7 (最左邊, P1 千位數)