# BrotatoMod

独立的 Brotato Mod 项目集合。每个 Mod 使用自己的源码目录和 ZIP 包，适用于 **Brotato 1.2.0.1** 与 **ModLoader 6.2.0**。

## Mods

| 项目目录 | Mod ID | 当前包 | 功能 |
| --- | --- | --- | --- |
| `mods/EndlessSpeed/` | `BrotatoMod-EndlessSpeed` | 1.0.0 | [无尽模式加速](https://steamcommunity.com/sharedfiles/filedetails/?id=3858116567) 从第 21 波开始每波缩短 5 秒，第 26 波起保持 30 秒。 |
| `mods/AllStartingWeapons/` | `BrotatoMod-AllStartingWeapons` | 1.1.0 | 在开局武器选择界面显示所有当前可用等级的武器，包括已启用 DLC 中的武器。仍遵守角色的近战/远程限制和内容可用性。 |
| `mods/DiscountedRerolls/` | `BrotatoMod-DiscountedRerolls` | 1.0.1 | 商店刷新和升级刷新均按原价的 40% 收费（降低 60%），向下取整且最低为 0。 |
| `mods/EvolutionPickup/` | `Local-EvolutionPickup` | 1.0.2 | 机械或异变进化值达到 3 后，自动吸附对应路线的进化果实；保留原 Workshop Mod 行为。 |
| `mods/EndlessEvolutionPickup/` | `BrotatoMod-EndlessEvolutionPickup` | 1.0.0 | 保留进化果实吸附功能，仅在无尽模式第 21 波起生效。 |
| `mods/EndlessUnlimitedPickupRange/` | `BrotatoMod-EndlessUnlimitedPickupRange` | 1.0.0 | 保留无限距离拾取与 F 键开关，仅在无尽模式第 21 波起生效。 |
| `mods/FreeShopRefresh/` | `BrotatoMod-FreeShopRefresh` | 1.0.1 | 商店刷新和升级刷新免费。 |
| `mods/UnlimitedBans/` | `BrotatoMod-UnlimitedBans` | 1.0.0 | 在原版禁用功能解锁并启用后，可无限禁用商店物品和升级道具箱物品。 |
| `mods/ShopWeaponBan/` | `BrotatoMod-ShopWeaponBan` | 1.0.1 | 在原版禁用功能解锁并启用后，可在商店中禁用武器；禁用时同时屏蔽该武器的所有等级。 |
| `mods/HeroEditor/` | `BrotatoMod-HeroEditor` | 1.0.11 | 每局可选择两个已解锁角色；被动卡片使用较小字号并支持滚动，合成界面随视口放大；合并角色效果、开局内容和禁用列表。 |

`DiscountedRerolls` 与 `FreeShopRefresh` 不要同时启用：免费刷新 Mod 会将升级刷新价格设为 0。

## 安装

1. 从对应 Mod 的 `builds/` 目录中选择 README 所列版本的 ZIP。
2. 将 ZIP 放进 ModLoader 实际扫描的本地 Mod 目录，并在游戏的 Mod 配置中启用对应 Mod。扫描目录因安装方式和 Workshop 订阅状态而异。
3. 每个 ZIP 都是独立 Mod 包；不要把多个 `mods-unpacked` 目录合并到同一个 ZIP。

## 项目结构

```text
mods/<Mod项目>/
├── package-root/mods-unpacked/<namespace-modname>/  # ModLoader 包内容
├── builds/                                           # 可安装 ZIP
├── archive/                                          # 本地旧包和回滚资料
└── README.md
```

## 打包

在仓库根目录用 PowerShell 执行，例如：

```powershell
$modPath = Join-Path (Get-Location) 'mods\AllStartingWeapons'
$srcPath = Join-Path $modPath 'package-root'
$zipPath = Join-Path $modPath 'builds\BrotatoMod-AllStartingWeapons-1.1.0.zip'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
if (Test-Path $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
$fs = [System.IO.File]::Open($zipPath, [System.IO.FileMode]::CreateNew)
$archive = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
Get-ChildItem -Recurse -File -Path $srcPath | ForEach-Object {
	$entryName = $_.FullName.Substring($srcPath.Length + 1).Replace('\', '/')
	$entry = $archive.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
	$stream = $entry.Open()
	$bytes = [System.IO.File]::ReadAllBytes($_.FullName)
	$stream.Write($bytes, 0, $bytes.Length)
	$stream.Dispose()
}
$archive.Dispose()
$fs.Dispose()
```

ZIP 根目录应直接包含 `mods-unpacked/<namespace-modname>/manifest.json`、`mod_main.gd` 和扩展脚本，并确认条目名使用 `/`。Windows PowerShell 5.1 的 `Compress-Archive` 会把条目名写成 `\`，导致 ModLoader 报 `does not have the correct file structure`，不要使用它打包。

各 Mod 的兼容版本、行为细节和限制见其目录下的 README。项目维护约定见 [AGENTS.md](AGENTS.md)。
