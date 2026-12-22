# Agy Powertools · Linux 跨端协作安装套件

专为 Linux 机器整理的精简补丁包（基于官方 `WhiteBr1ck/agy-powertools` `v2.20.15`，不含 macOS 通知和左侧栏 UI 修改）：

- **`codex-resume-backend.patch`**：
  - `external_list_workers` 支持发现本机已有 Codex 会话（`codexGuiThreads`）
  - `external_worker_run` 支持传 `codexThreadId` 直接 `codex exec resume` 续跑原线程，并自动保留该线程原本的 `model` 与 `reasoning_effort`
  - 内置 `CUSTOM_PATCH_PROTECTED` 防在线覆盖保护锁
- **`GEMINI.md`**：全局跨端协作与写回执规则（`async: true` 异步派发）
- **`install-linux.sh`**：Linux 一键克隆上游、打补丁、安装插件并配置全局规则

## 在 Linux 上一键安装

```bash
git clone https://github.com/GuoweiWangU/PersonalTools.git
cd PersonalTools/agy-powertools-linux-kit
sh ./install-linux.sh
```

安装完成后重启 Antigravity，在 **Powertools 设置 → 高级功能** 中打开 **「子智能体 (Powertools)」** 即可。
