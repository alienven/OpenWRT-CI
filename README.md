# OpenWRT-CI

云编译OpenWRT固件

官方版：
https://github.com/immortalwrt/immortalwrt.git

高通版：
https://github.com/VIKINGYFY/immortalwrt.git

中兴光猫/路由版：
https://github.com/fxfall/ZWRT.git

# 固件简要说明：

固件信息里的时间为编译开始的时间，方便核对上游源码提交时间。

MEDIATEK系列、QUALCOMMAX系列、ROCKCHIP系列、X86系列。

ZWRT版：ZTE ZX279133 / ZX279132（Linux 7.3），当前只适配 ZTE ZXHN F7005MV3
（Target System -> ZTE SoCs -> ZX279133 based boards -> ZTE ZXHN F7005MV3）。

# 刷机提示（ZWRT F7005MV3）：

F7005MV3 为 nand-ubi 方案，首次刷写前需按上游 docs/ttl-flash-f7005mv3.md
修改 U-Boot 环境变量。请先用 initramfs.itb 走 TTL + TFTP 内存引导，并在内存版里
备份 u-boot、others、parameter tags、wlan、usercfg 等只读分区；
squashfs-sysupgrade.bin 仅适用于已完成环境变量调整的设备。

# 目录简要说明：

workflows——自定义CI配置

Scripts——自定义脚本

Config——自定义配置


