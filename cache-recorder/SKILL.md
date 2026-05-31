---
name: cache-recorder
description: |
  快速记录当前系统缓存信息。当用户想要保存当前缓存状态、记录分析报告、或需要将缓存文件夹信息存档时使用此技能。
  触发场景包括：用户说"记录当前缓存"、"保存缓存分析"、"缓存信息存档"、"记录AppData缓存状态"等。
  此技能也可在需要对比不同时间点缓存变化时使用。
---

# Cache Recorder Skill

## 功能概述

快速记录当前系统中的缓存信息，并将报告保存到固定位置 `C:\Users\Lain\AppData\缓存文件夹分析报告.md`。

## 缓存信息收集范围

### 1. AppData 目录结构
- **Local**: 本机用户数据，不会随账户漫游
- **LocalLow**: 低完整性级别数据，用于IE安全模式等场景
- **Roaming**: 随Windows账户同步到其他设备的数据

### 2. Program Files 目录
- **C:\Program Files**: 64位程序安装目录
- **C:\Program Files (x86)**: 32位程序安装目录

### 3. Documents 目录
- **$env:USERPROFILE\Documents**: 用户文档目录

### 4. 需要记录的缓存文件夹

#### Local 文件夹
- AMD / AMDSoftwareInstaller / AMD_Common (AMD显卡驱动缓存)
- CEF (Chromium Embedded Framework浏览器缓存)
- Chromium (Chromium浏览器数据)
- Comms (Windows通信平台)
- ConnectedDevicesPlatform (已连接设备平台)
- D3DSCache (Direct3D着色器缓存)
- Godot (Godot游戏引擎本地数据)
- Kontakt 8 (采样器软件)
- Microsoft (Windows系统及微软应用数据)
- Mozilla (Mozilla Firefox浏览器数据)
- Native Instruments (音乐制作软件)
- npm-cache (Node.js npm包管理器缓存)
- oh-my-posh (终端主题配置)
- PackageManagement (Windows包管理器)
- Packages (UWP应用包数据)
- PeerDistRepub (Windows更新分发缓存)
- PlaceholderTileLogoFolder (开始菜单磁贴)
- Programs (已安装程序数据)
- Publishers (应用发布者数据)
- Steam (Steam游戏平台)
- Temp (系统临时文件)

#### Roaming 文件夹
- Adobe (Adobe Creative Cloud应用配置)
- clash_win (Clash代理工具配置)
- Code (Visual Studio Code配置)
- GitHub CLI (GitHub CLI工具配置)
- Godot (Godot游戏引擎项目配置)
- Microsoft (微软应用漫游数据)
- Mozilla (Firefox浏览器配置)
- npm (Node.js全局包配置)
- NuGet (NuGet包管理器配置)
- WinRAR (WinRAR压缩工具配置)

## 输出格式

生成的报告必须包含以下部分：

```markdown
# [日期] 缓存文件夹分析报告

生成时间：[具体时间]

---

## 变化对比（与上次报告相比）

### 新增文件夹 🆕
| 文件夹 | 位置 | 发现时间 | 用途推测 |
|--------|------|----------|----------|
| ... | Local/Roaming/LocalLow/Program Files/Documents | ... | ... |

### 已消失文件夹 ❌
| 文件夹 | 上次发现时间 | 用途推测 |
|--------|--------------|----------|
| ... | ... | ... |

### 有变化的文件夹 📝
| 文件夹 | 位置 | 变化说明 |
|--------|------|----------|
| ... | ... | ... |

---

## 目录结构概览

| 位置 | 主要文件夹 | 创建时间 | 最后修改时间 |
|------|-----------|----------|--------------|
| Roaming | ... | ... | ... |
| Local | ... | ... | ... |
| LocalLow | ... | ... | ... |
| Program Files | ... | ... | ... |
| Documents | ... | ... | ... |

---

## Local 文件夹详细分析

| 文件夹名称 | 创建时间 | 最后修改时间 | 功能推测 |
|-----------|----------|--------------|----------|
| ... | ... | ... | ... |

---

## LocalLow 文件夹详细分析

| 文件夹名称 | 创建时间 | 最后修改时间 | 功能推测 |
|-----------|----------|--------------|----------|
| ... | ... | ... | ... |

---

## Roaming 文件夹详细分析

| 文件夹名称 | 创建时间 | 最后修改时间 | 功能推测 |
|-----------|----------|--------------|----------|
| ... | ... | ... | ... |

---

## Program Files 文件夹详细分析

### C:\Program Files

| 文件夹名称 | 创建时间 | 最后修改时间 | 功能推测 |
|-----------|----------|--------------|----------|
| ... | ... | ... | ... |

### C:\Program Files (x86)

| 文件夹名称 | 创建时间 | 最后修改时间 | 功能推测 |
|-----------|----------|--------------|----------|
| ... | ... | ... | ... |

---

## Documents 文件夹详细分析

| 文件夹名称 | 创建时间 | 最后修改时间 | 功能推测 |
|-----------|----------|--------------|----------|
| ... | ... | ... | ... |

---

## 关键发现总结

1. [发现1]
2. [发现2]
...
```

## 保存位置

固定保存路径：`C:\Users\Lain\AppData\缓存文件夹分析报告.md`

如果文件已存在，应先读取旧报告，提取其中的文件夹列表，与新扫描结果对比，生成变化对比部分后再更新文件。保留历史记录的时间戳。

## 执行步骤

1. 扫描 Roaming 目录：`Get-ChildItem -Path "$env:APPDATA" -Directory`
2. 扫描 Local 目录：`Get-ChildItem -Path "$env:LOCALAPPDATA" -Directory`
3. 扫描 LocalLow 目录（注意：需要通过父目录路径拼接）：
   ```powershell
   $localLowPath = Split-Path -Path $env:LOCALAPPDATA -Parent | Join-Path -ChildPath "LocalLow"
   Get-ChildItem -Path $localLowPath -Directory -ErrorAction SilentlyContinue
   ```
4. 扫描 Program Files 目录：
   ```powershell
   Get-ChildItem -Path "C:\Program Files" -Directory
   Get-ChildItem -Path "C:\Program Files (x86)" -Directory -ErrorAction SilentlyContinue
   ```
5. 扫描 Documents 目录：`Get-ChildItem -Path "$env:USERPROFILE\Documents" -Directory`
6. 获取每个文件夹的创建时间和最后修改时间：`Select-Object Name, CreationTime, LastWriteTime`
7. **对比旧报告**（如果 `C:\Users\Lain\AppData\缓存文件夹分析报告.md` 存在）：
   - 读取旧报告，提取各部分表格中的文件夹名称
   - 分类整理为 `上次_Local`、`上次_LocalLow`、`上次_Roaming`、`上次_ProgramFiles`、`上次_Documents` 五个集合
   - 与新扫描结果对比，标记出 🆕 新增、❌ 消失、📝 有变化（LastWriteTime 不同于上次）的文件夹
8. 根据文件夹名称推测其功能用途
9. 生成结构化的分析报告（含变化对比）
10. 保存到固定路径：`C:\Users\Lain\AppData\缓存文件夹分析报告.md`

## 经验总结

### 目录路径要点
- `Roaming`: `$env:APPDATA`
- `Local`: `$env:LOCALAPPDATA`
- `LocalLow`: 不能直接用环境变量，需要通过 `Split-Path -Path $env:LOCALAPPDATA -Parent` 获取父目录后拼接 `LocalLow`

### 常见缓存文件夹用途速查
| 文件夹 | 用途 |
|--------|------|
| AMD* | AMD显卡驱动 |
| clash_win | 代理工具 |
| Code | VS Code |
| D3DSCache | DirectX着色器 |
| Godot | 游戏引擎 |
| Kontakt 8 / Native Instruments | 音乐制作 |
| npm* | Node.js包管理 |
| oh-my-posh | 终端主题 |
| Steam | 游戏平台 |
| Temp | 临时文件 |

## 注意事项

- 如果某个文件夹不存在，跳过该文件夹的记录
- 对于临时文件夹（如Temp），如果无法访问某些文件可跳过
- 生成报告时使用当前日期作为标题
- 关键发现部分要总结检测到的重要应用平台（如游戏、代理、浏览器等）