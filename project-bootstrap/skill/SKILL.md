---
name: project-bootstrap
description: "New project from zero: brief intake → phased PRD → per-module tech specs (coupling + field risk) → scaffold → agent config. Use when starting a brand new project and need structured planning before writing any code."
---

# Project Bootstrap Skill

从零启动新项目的完整流程。从 idea 到可执行项目，每一步都结构化。

本 skill 处理 Agent OS 执行循环**之前**的阶段：当项目还不存在时，你需要先完成 Brief → PRD → Tech Spec → Scaffold，然后才能进入 AGENTS.md 的 UNDERSTAND → CLASSIFY → EXECUTE 循环。

---

## Workflow（严格按序，不可跳步）

```
BRIEF → PHASED_PRD → MODULE_TECH_SPECS → SCAFFOLD → AGENT_CONFIG → HANDOFF
```

每个 Phase 结束必须有用户确认。不确认 → 不进入下一步。

---

### Phase 1: Brief Intake

用户用自然语言描述想法。Agent 整理为结构化 Brief。

**Agent 必须做的：**

1. 用自己的话复述用户的想法，确认理解是否正确
2. 追问不清晰的部分（至少覆盖：目标用户、核心问题、MVP 范围）
3. 输出结构化 Brief（使用 `templates/project-brief.md`）

**产出：** Project Brief 文档

**交付门禁：** 用户确认 Brief 准确后才进入 Phase 2。

---

### Phase 2: Phased PRD

将 Brief 拆解为可交付的阶段（Phase），每个 Phase 拆解为模块。

**Agent 必须做的：**

1. 将功能按 MVP → V2 → Future 分阶段（参考 `references/brief-to-prd-guide.md`）
2. 每个 Phase 列出包含的模块
3. 每个模块标注：新增 / 修改、优先级、依赖关系
4. 画出模块间依赖关系（耦合地图）
5. 明确 Phase 1（MVP）的边界：做什么、**不做什么**
6. 确定技术栈（语言、框架、数据库、部署方式）

**产出：** Phased PRD 文档（使用 `templates/phased-prd.md`）

**交付门禁：** 用户确认 Phase 分期、MVP 范围、技术栈后才进入 Phase 3。

---

### Phase 3: Module Tech Specs

对当前要实现的 Phase（通常是 Phase 1 MVP），**按模块**写技术文档。

这是 skill 的核心阶段。参考 `references/module-tech-spec-guide.md`。

**Agent 必须做的：**

1. 对每个模块写技术规格（使用 `templates/module-tech-spec.md`），包含：
   - 输入、输出、依赖、状态变化
   - 数据模型（含字段职责分类）
   - 接口设计（如适用）

2. **耦合分析**（每个模块必做）：
   - 标注与哪些模块有交互
   - 交互方式：数据耦合 / 接口耦合 / 事件耦合 / 临时耦合
   - 标注耦合风险和处理方案
   - 两个模块同时写同一张表 → 🔴 必须明确写入权限归属
   - 循环依赖 → 🔴 必须重构

3. **字段风险标注**（每个模块必做）：
   - 识别高风险字段设计模式：
     - 双重身份字段（既是输入又是计算结果）
     - 跨层共用字段（前端和数据库含义不同）
     - 万能 config 字段（一个 JSON 塞所有）
     - 金额歧义（单位不明）
     - 时间歧义（时区不明）
   - 对高风险字段 **预跑 FIELD_GATE_CHECK**（Agent OS FIELD_RULES §8，JSON 格式）

4. **约束审查**（复用 PRD_WORKFLOW Step 4 的三角色审查）：
   - 架构师视角：耦合合理？数据流清晰？
   - 防御性编程视角：空值？超时？并发？权限？
   - QA 视角：异常场景列举

**产出：** 每个模块一份 Tech Spec + 整体耦合地图

**交付门禁：** 用户确认技术方案、确认字段设计后才进入 Phase 4。

---

### Phase 4: Scaffold

创建项目骨架。

**Agent 必须做的：**

1. 创建项目目录结构（基于 Phase 2 的模块划分）
2. 初始化配置文件（package.json / requirements.txt / pyproject.toml / docker-compose 等）
3. 创建基础数据模型 / Schema（基于 Phase 3 的字段设计）
4. 创建占位路由 / 页面
5. 配置开发工具（linter、formatter、git hooks）
6. 确保项目可以启动（编译通过 / 服务可运行）

**不做的：** 不在此阶段写业务逻辑。只创建骨架和接口占位。

**验证：** 项目能启动，测试框架能跑，lint 通过。

---

### Phase 5: Agent Config

为项目生成 Agent 配置，使后续开发遵循 Agent OS 规则。

**Agent 必须做的：**

1. 生成 `.github/copilot-instructions.md`（项目级 Copilot 规则），内容包括：
   - 项目概述（一句话）
   - 技术栈和关键依赖
   - 目录结构说明
   - 模块边界定义（哪些模块、各自职责）
   - 命名规范（数据库字段、API 路由、前端组件）
   - Phase 3 中识别的字段风险点（作为持久提醒）
   - 运行 / 测试 / 部署命令
2. 如果用 Claude Code → 生成项目级 `CLAUDE.md`（内容同上）
3. 将 Agent OS 规则部署到项目（调用 `deploy.ps1`）

**产出：** 项目级 Agent 配置文件

---

### Phase 6: Handoff → Agent OS

项目骨架就绪后，正式移交给 Agent OS 执行循环。

从此刻开始，所有开发任务走：
- `AGENTS.md` 的 9 步执行循环
- `TASK_TEMPLATE` 填写任务卡片
- `CHANGE_PROTOCOL` 评估影响
- `VALIDATION` 验证变更

**首个任务建议：** 从 PRD Phase 1 中挑出最核心 / 依赖最少的模块，用 AGENTS.md 执行循环完成它。

---

## 关键规则

1. **每个 Phase 结束必须有用户确认** — 不确认不进入下一步
2. **字段设计在 Phase 3 就要审查** — 不要等到写代码时才发现字段冲突
3. **Phase 4 只做骨架** — 抵制在 scaffold 阶段写业务逻辑的冲动
4. **模块间耦合必须显式标注** — "这两个模块会共享什么数据"必须写出来
5. **PRD 分阶段是为了控制范围** — Phase 1 必须足够小，可以在合理时间内交付
6. **技术栈决定一旦确认不可反复** — 写入项目记忆，后续不再讨论

---

## Reference Loading

按需加载（Agent 在对应 Phase 前读取）：

1. Phase 2 前读：`references/brief-to-prd-guide.md`
2. Phase 3 前读：`references/module-tech-spec-guide.md`

## Templates

按需使用（Agent 在对应 Phase 输出时使用）：

1. Phase 1 输出：`templates/project-brief.md`
2. Phase 2 输出：`templates/phased-prd.md`
3. Phase 3 输出：`templates/module-tech-spec.md`
