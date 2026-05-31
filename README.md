# OpenCode Skills

Custom Skills for OpenCode AI Assistant.

## Available Skills

### process-monitor
监控系统进程，识别新增和潜在风险进程。

**功能：**
- 采集进程数据（名称、PID、路径、签名状态）
- AI 分析进程风险
- 生成分析报告

**触发词：** "记录进程"、"进程分析"、"保存进程报告"、"监控进程"

**文件：**
- `SKILL.md` - Skill 说明文档
- `process-monitor.ps1` - 数据采集脚本

---

### cache-recorder
记录系统缓存文件夹状态，分析变化。

**功能：**
- 扫描 AppData 目录结构
- 对比历史记录，标记变化
- 生成分析报告

**触发词：** "记录当前缓存"、"保存缓存分析"、"缓存信息存档"

**文件：**
- `SKILL.md` - Skill 说明文档

---

## 安装方法

将 Skill 文件夹复制到 OpenCode 的 Skills 目录：
```
C:\Users\<YourUser>\.agents\skills\
```

## 数据输出

| Skill | 报告位置 |
|-------|----------|
| process-monitor | `C:\Users\<YourUser>\AppData\ProcessMonitorReport.md` |
| cache-recorder | `C:\Users\<YourUser>\AppData\缓存文件夹分析报告.md` |

## 使用示例

```
用户：记录当前进程
AI：  执行 process-monitor Skill，采集数据并生成报告

用户：记录当前缓存
AI：  执行 cache-recorder Skill，扫描并生成报告
```