# Codex Atlas 0.1.52 发布说明

- Windows 端优先使用 npm 安装的 Codex CLI，兼容 0.177.4 的原生程序目录。修复更新 CLI 后仍使用桌面版旧程序的问题。
- 运行设置显示实时事件连接、最近一次本地扫描时间和运行中的会话数。独立终端继续通过本地进程和会话记录监控。
- 移除状态 Hook 安装入口。检测到旧版 Atlas Hook 时可手动清理，修改前会备份。启动时不再重写第三方 Hook 或调整超时。
- 移除 Paseo 启动、导入和 Hook 安装相关代码。桌面端与 Android 端统一为 0.1.52，Android 版本号为 47。

# Codex Atlas 0.1.51 发布说明

- 修复激活会话后再次打开时出现 `This conversation is open in another app` 的重复会话占用问题。
- Atlas 现在通过 Windows Restart Manager 查询目标会话 writer lock 的真实持有进程：无锁时启动独立 `codex resume`，已有 Atlas app-server 锁时复用实际持锁端点。
- 运行中的会话只允许聚焦原终端，聚焦失败会返回真实错误，不再启动第二个 `resume` 与原会话争锁。
- 新建会话和无锁激活不再连接 Atlas 私有 app-server；PowerShell 标题写入会话 ID，提升后续精确置前能力。
- 桌面端与 Android App 统一更新至 `0.1.51`，Android `versionCode` 更新为 `46`。

# Codex Atlas 0.1.50 发布说明

- 修复桌面端点击“激活会话”显示成功但实际没有打开或置前终端窗口的问题。
- app-server 的 `thread/resume` 只表示后台线程已加载，不再被误判为终端窗口已经打开。
- 只有成功聚焦已有终端或成功启动新的 `codex resume` 终端后才返回激活成功；启动失败会向界面返回真实错误。
- 桌面端与 Android App 统一更新至 `0.1.50`，Android `versionCode` 更新为 `45`。

# Codex Atlas 0.1.49 发布说明

- 修复桌面端点击“激活对话”时连接本机 Codex app-server 返回 `401 Unauthorized` 的问题。
- 激活、恢复和新建会话现在通过 `--remote-auth-token-env` 安全传递当前 Atlas 实例的 WebSocket capability token，不在命令行中暴露令牌内容。
- 已对同一本机 app-server 验证：无令牌连接返回 `401`，携带实例令牌可成功建立 WebSocket；新增终端命令回归测试。
- 桌面端与 Android App 统一更新至 `0.1.49`，Android `versionCode` 更新为 `44`。

# Codex Atlas 0.1.48 发布说明

- Android 会话输入区新增紧凑的会话级模型选择和思考深度选择。
- 模型与思考深度通过 Codex 当前线程的 `thread/settings/update` 即时更新，对应 CLI `/model` 的线程设置行为。
- 每个会话独立保存模型和思考深度，切换不会修改全局默认配置或其他会话；下一轮思考使用新设置。
- Android `versionName` 更新至 `0.1.48`，`versionCode` 更新为 `43`。

# Codex Atlas 0.1.47 发布说明

- Android 会话菜单新增按会话切换模型，模型来自当前启用上游的 `/models` 列表。
- 切换只调用当前 Codex 线程的 `/model` 对应设置协议（`thread/settings/update`），不修改全局默认模型或其他会话。
- 模型切换即时写入当前会话，Codex 下一轮思考自动使用新模型；兼容未连接 app-server 的运行中终端兜底交互。
- Android `versionName` 更新至 `0.1.47`，`versionCode` 更新为 `42`。

# Codex Atlas 0.1.46 发布说明

- Android 设置新增“继续重试次数”：输入正整数限制自动恢复次数，留空表示无限重试；达到上限后保留消息并停止自动发送，可手动重试。
- Android 队列后台服务和前台发送流程统一读取该限制，避免配置只停留在界面。
- Android `versionName` 更新至 `0.1.46`，`versionCode` 更新为 `41`。
- 修复中转站场景下 Computer Use 未暴露给 Codex 会话的问题。
- 自动开启 `computer_use` feature 与 `browser,computer` CUA surface。
- 修复并清理过期的动态 Native Pipe 配置，保留模型中转地址不变。
- Runtime 页面新增 Computer Use 工具暴露状态，并在启动时自动修复一次。

# Codex Atlas 0.1.45 发布说明

- 修复自动恢复设置留空后仍按 3 次停止的问题：所有后台扫描、实时事件和会话轮询现在都读取当前重试策略。
- 重试上限输入框留空或仅含空格时表示无限重试，不再回退到 3 次。
- 桌面端与 Android App 统一更新至 `0.1.45`，Android `versionCode` 更新为 `40`。

# Codex Atlas 0.1.44 发布说明

- 修正 `v0.1.43` 发布中 Android APK 仍携带旧版本号的问题。
- 桌面端与 Android App 统一更新至 `0.1.44`，Android `versionCode` 更新为 `39`，可覆盖安装之前使用相同发布签名的版本。
- 保留 `0.1.43` 的 Computer Use / Sky Trusted RPC 本机修复、动态管道校验和可配置自动恢复能力。

# Codex Atlas 0.1.42 发布说明

- 桌面连接页移除 Paseo 外部集成入口，改为聚焦 Atlas 自有的 CC Switch、Bridge、服务器通道和语音服务。
- README 重写为中英文项目说明，补充实际功能、安装、连接、安全和开发文档。
- 明确 PolyForm Noncommercial 许可证、非商业限制、作者署名和原始仓库要求。
- 桌面端与 Android App 统一更新至 `0.1.42`，Android `versionCode` 更新为 `38`。

# Codex Atlas 0.1.41 发布说明

- 手机端修改默认模型、权限和思考程度时只更新 Codex 配置，不再恢复会话或创建终端窗口。
- 手机首页会话列表默认仅显示正在运行的会话，并可通过紧凑的“全部 / 收起”操作查看历史会话。
- 桌面端和手机端新增“退出会话”：向精确匹配的 Codex 终端提交 `/exit`，确认目标进程退出后只关闭对应终端标签或窗口；歧义匹配会拒绝执行。
- 桌面端与 Android App 统一更新至 `0.1.41`，Android `versionCode` 更新为 `37`。

# Codex Atlas 0.1.40 发布说明

- 模型目录严格读取 CC Switch 当前启用 Codex 供应商的真实上游地址与认证信息，不再被余额脚本地址或根级旧配置覆盖。
- 模型端点探测对齐 CC Switch：支持版本化 Base URL、完整 Responses URL、兼容子路径、显式模型 URL、自定义 User-Agent 与请求头。
- `/model` 等候选只有返回有效 JSON 模型目录时才会采用，供应商的 HTML 管理页面不会再被误识别。
- 桌面端与 Android App 统一更新至 `0.1.40`，Android `versionCode` 更新为 `36`。

# Codex Atlas 0.1.39 发布说明

- 修复多实例 Atlas 共用 `atlas-app-server-token` 导致的 app-server websocket 403：每个 Atlas 实例现在使用独立、一次性的认证文件，运行中的 Codex 会话无需重启。
- 修正项目元数据在缺少构建环境变量时回退到旧版本号的问题，主程序、悬浮窗和更新入口会继续使用当前 package 版本。
- Android `versionName` 更新至 `0.1.39`，`versionCode` 更新为 `35`。

# Codex Atlas 0.1.38 发布说明

- 模型选择改为读取当前启用的 CC Switch / 上游供应商模型目录，只有未配置上游时才回退到 Codex 本地目录，避免展示无法使用的模型。
- 默认模型、权限和思考程度写入 Codex 配置，并通过 app-server 尝试即时同步到运行中的会话和当前回合；桌面端连续选择会按操作顺序落盘。
- Android 设置页增加模型、权限和思考程度的原生下拉选择，按设备隔离缓存，并提供刷新、加载和错误状态反馈。
- Android 与桌面端统一更新至 `0.1.38`，Android `versionCode` 更新为 `34`。

# Codex Atlas 0.1.37 发布说明

- 兼容 Codex CLI 0.153.x 的 Windows 粘贴突发检测：终端兜底提交会等待越过 Enter 抑制窗口，不再把回车误识别为输入框换行。
- 手机端和桌面悬浮窗的排队消息改为优先使用带回执的 `codex queue` / app-server 协议，只有协议不可用时才尝试终端按键注入。
- 打断模式先确认消息已经进入 Codex 队列，再通过 `turn/interrupt` 或终端 `Esc` 中断当前回合；空闲会话不会误取消刚提交的新消息。
- 原生图片附件优先走 app-server，规避 Codex 0.153.x 的 `queue --image` 不支持问题。
- 桌面端与 Android App 统一更新至 `0.1.37`，Android `versionCode` 更新为 `33`。

# Codex Atlas 0.1.36 发布说明

- Android 对话输入区新增“排队 / 打断”发送方式选择，默认使用排队，并记住用户上次选择。
- 发送模式会随本地持久消息一起保存；网络恢复后重试时仍保持原始发送方式。
- 桌面 Bridge 接收手机消息时按模式执行：排队交给 Codex CLI 管理，打断则先提交消息再发送 `Esc`，与桌面悬浮窗行为一致。
- 旧版 Android 请求和升级前遗留的待发送消息继续默认使用排队模式，避免升级后行为变化。
- 桌面端与 Android App 统一更新至 `0.1.36`，Android `versionCode` 更新为 `32`。

# Codex Atlas 0.1.35 发布说明

- 修复 Android 预览大型 PDF 时因一次性读入内存导致闪退的问题：改为流式下载、后台打开和分页渲染，并限制单页渲染尺寸与文件大小。
- 增加图片预览尺寸保护和独立的大文件下载超时，降低弱网或超大文件预览失败概率。
- 工作区文件列表按 PDF、图片、Word、Excel、代码、压缩包、音频和视频等类型显示不同图标与颜色；长文件名支持两行展示，下载和分享收纳到更多菜单。
- 保留中文和 Unicode 文件名，并将缓存文件路径纳入预览状态标识，避免不同会话同名文件显示错误内容。
- 桌面端与 Android App 统一更新至 `0.1.35`，Android `versionCode` 更新为 `31`。

# Codex Atlas 0.1.34 发布说明

- 修复 Windows 悬浮 CRT WebView 长时间运行后黑屏：增加 WebView2 进程失败恢复、心跳看门狗和浅色原生背景恢复，不会关闭 Atlas 或正在运行的 Codex 会话。
- 悬浮窗呼吸灯动画改为低开销的透明度/缩放动画，降低长时间运行时的渲染负担。
- Android 工作区新增 PDF、SVG、DOCX、XLSX 和常见图片预览；PDF 使用原生分页渲染，办公文档使用安全的只读解析，其他旧格式可交给系统应用打开。
- 工作区预览缓存与打开、分享、保存流程统一，预览上限提升至 24 MB。
- 桌面端与 Android App 统一更新至 `0.1.34`，Android `versionCode` 更新为 `30`。

# Codex Atlas 0.1.33 发布说明

- 打断模式改为先向实际 Codex CLI 输入消息并提交，再发送 `Esc` 取消当前回合。
- 队列模式继续由 Codex CLI/TUI 自己管理，不再由 Atlas 强制启动队列回合。
- 终端不可访问时保留 CLI queue 和 app-server 兼容兜底。
- 桌面端与 Android App 统一更新至 `0.1.33`，Android `versionCode` 更新为 `29`。

# Codex Atlas 0.1.30 发布说明

- 手机端新增工作区文件浏览：从会话的“更多”菜单进入对应工作区，浏览目录并查看文件大小和类型。
- 支持在手机内预览文本、JSON、SVG 和常见图片；其他文件可下载到系统 `Download/Codex Atlas` 目录。
- 支持通过系统分享面板分享工作区文件，下载过程使用流式传输并显示操作状态。
- Bridge 仅允许访问会话工作目录内的真实文件，拒绝路径穿越、外部符号链接和超大文件。
- 桌面端与 Android App 统一更新至 `0.1.30`，Android `versionCode` 更新为 `26`。

# Codex Atlas 0.1.29 发布说明

- Android 对话页扩大消息内容区域：标题栏压缩上下留白，输入框默认单行起步并限制最大高度。
- 发送操作整合到输入框尾部，语音输入、连续输入和新建会话合并为紧凑操作行，键盘弹出时保留更多消息内容。
- 对话标题、工作目录和模型信息支持单行省略，避免长内容撑高顶部栏。
- 桌面端与 Android App 统一更新至 `0.1.29`，Android `versionCode` 更新为 `25`。

# Codex Atlas 0.1.28 发布说明

- Android 推送连接使用独立的长读超时，避免 30 秒读超时误判导致频繁断线。
- 服务端心跳间隔缩短至 10 秒，网络切换时 Android 会主动取消旧连接并立即按局域网/服务器候选地址重连。
- Android 增加网络状态权限和默认网络切换监听，保留增量同步与序列游标作为断线补偿。
- 桌面端与 Android App 统一更新至 `0.1.28`，Android `versionCode` 更新为 `24`。

# Codex Atlas 0.1.27 发布说明

- 新增桌面 Bridge 的持久 SSE 推送通道：Codex 会话、运行状态和余额变化会主动唤醒已连接的手机，不再依赖固定轮询间隔。
- Android 后台同步服务保持推送连接，收到事件后立即请求增量并刷新会话、通知和 ColorOS 卡片；推送断线会自动重连，原有序列游标继续负责补偿。
- 前台 App 收到推送后立即刷新当前对话，局域网和服务器反向 SSH 通道均使用同一套推送协议。
- 桌面端与 Android App 统一更新至 `0.1.27`，Android `versionCode` 更新为 `23`。

# Codex Atlas 0.1.26 发布说明

- 悬浮窗不再把模型回复限制为三行或 320 个字符，保留完整助手回复并支持在 CRT 内滚动查看。
- 会话空闲时，完整回复会按可读段落分页循环播放；鼠标悬停或键盘聚焦时暂停，方便阅读，系统减少动态效果时保持静态。
- 修复 AgentMessage 事件的正文提取，避免只显示“Tool completed: AgentMessage”而丢失实际回答。
- 桌面端与 Android App 统一更新至 `0.1.26`，Android `versionCode` 更新为 `22`。

# Codex Atlas 0.1.25 发布说明

- 修复超大 Codex rollout 会话导致 App 对话消息延迟一至两分钟的问题：Bridge 改为受限尾部读取与文件追加增量解析，不再反复解码数百 MB 的完整 JSONL。
- 修复移动同步兜底消息 ID 随尾部窗口移动而变化、将大量历史误判为新消息的问题；同步协议升级并自动重置旧的错误游标。
- 打开对话后建立历史基线，后续只同步真正新增的消息；前台只传当前对话事件，后台连接不再搬运完整消息正文。
- 会话索引过期后改为后台刷新，长轮询不再被 SQLite、进程和归档扫描阻塞；前后台长轮询窗口缩短至 2 秒。
- 桌面端与 Android App 统一更新至 `0.1.25`，Android `versionCode` 更新为 `21`。

# Codex Atlas 0.1.24 发布说明

- 修复悬浮窗快速输入期间的会话目标竞态：编辑器打开后固定当前会话，不再随前台窗口切换；退出编辑器后恢复自动跟随。
- 悬浮窗消息投递增加 Codex queue、app-server 回执校验和明确错误反馈，避免“点击无反应”或误投递到其他会话。
- 桌面端与 Rust/Tauri 元数据统一更新至 `0.1.24`。

# Codex Atlas 0.1.23 发布说明

- Android App 新增当前设备、当前 CC Switch Codex 供应商余额监控：首页与设置页显示供应商、两位小数余额、检查时间和刷新状态，支持手动刷新。
- 余额查询改为 15 秒后台缓存，不再阻塞会话同步；查询失败会保留最后一次成功值并标记为过期，未知状态不会误判为余额不足。
- 修复 App 中 Codex 回答被 320/4000 字双重截断的问题，完整正文与桌面 CRT 摘要改为独立数据路径。
- 会话历史载入上限提升至 1000 条并改用惰性列表，移除仅显示最近 80 条的限制；短暂断线会在同步循环内快速重连。
- 主屏幕卡片同步显示余额的可用、过期、失败和不足状态；桌面端与 Android 端统一更新至 `0.1.23`，Android `versionCode` 更新为 `20`。

# Codex Atlas 0.1.22 发布说明

- 修复 ColorOS 等系统上语音识别器取消后立即启动导致的无响应：每次识别使用独立实例并等待系统服务释放。
- App 会探测并显示当前系统语音识别服务，完整呈现权限、网络、语言包和服务错误，并提供直达系统语音设置的恢复入口。
- “完成”现在会使用已有的部分转写，不再因 OEM 只返回错误回调而停在处理中；连续输入遇到临时错误会自动重建服务。
- 桌面端与 Android 端统一更新至 `0.1.22`，Android `versionCode` 更新为 `19`。

# Codex Atlas 0.1.21 发布说明

- 桌面端更新下载改为实时流式写入，界面显示百分比、已下载大小、总大小和当前速度。
- 下载优先使用当前网络可访问的 GitHub Asset API，`github.com` Release 直链不可达时仍可获取官方安装包。
- 网络中断时保留未完成安装包并自动断点续传；原生下载连续失败后自动切换 Windows 系统下载器。
- 下载、重试、校验、完成和失败状态均有明确反馈，失败后可直接重试，不再出现点击后无响应。
- 使用 GitHub Release 文件大小校验缓存，残缺安装包不会再被误判为可安装。
- 桌面端与 Android 端统一更新至 `0.1.21`，Android `versionCode` 更新为 `18`。

# Codex Atlas 0.1.20 发布说明

- 桌面端与 Android 端统一更新至 `0.1.20`，Android `versionCode` 更新为 `17`。
- 移动端首次同步改为轻量 bootstrap，不再通过服务器通道传输所有会话的完整历史。
- 会话索引只传 App 使用的字段，历史消息默认读取当前会话最近 200 条。
- Android 共享 HTTP 连接池并记忆可用端点，失效局域网会快速回退到服务器通道。
- App 前台与后台服务不再同时长轮询；退到后台后由前台服务继续同步和处理发送队列。
- 反向 SSH 通道正常启动只建立一次连接，远端端口冲突时才清理并重试。

# Codex Atlas 0.1.19 发布说明

- 修复桌面悬浮窗发送命令缺少 Tauri `request` 参数层级，导致消息在进入 Rust 后端前就被拒绝的问题。
- 普通消息与“继续”现在优先通过官方 `codex queue --thread` 投递，并校验提交 ID 与目标会话回执，不再把空响应显示为发送成功。
- Atlas app-server 回退会校验 `queuedSubmission`；排队模式不会再被误当成 `turn/steer` 打断当前任务。
- 桌面端与 Android 端统一更新至 `0.1.19`，Android `versionCode` 更新为 `16`。

# Codex Atlas 0.1.18 发布说明

- Android 15 / ColorOS 页面完整适配状态栏、底部手势区和输入法安全区，会话页不再被系统栏或键盘遮挡。
- 会话消息改为持久化后立即发送到当前设备 Bridge，失败时保留队列并显示发送中、已发送或具体错误。
- 后台同步与发送队列拆分运行，长轮询不再阻塞消息提交，断线状态也不会继续显示绿色已连接。
- 语音输入与连续输入不再因 ColorOS 的错误能力探测而永久禁用，并统一了按钮、页面和导航视觉。

# Codex Atlas 0.1.17 发布说明

- Android 会话内容按会话和设备隔离，切换会话时不会被慢请求覆盖。
- Android UI 改为连续白色画布，加入独立的会话、消息队列和设置页面。
- 增加统一底部导航、连接通道、语音朗读和应用更新入口。

# Codex Atlas 0.1.16 发布说明

- 启动时将 `hooks.json` 中所有 `SessionEnd` hook 的超时上限修复为 3 秒。
- 自动隧道启动增加重试和错误保留，并支持 SSH 配置中的免密身份文件。
- 悬浮窗消息优先通过 Codex app-server 的精确会话队列提交，避免假成功和终端注入丢失。
- Android 会话页统一消息时间线、输入区和状态层级，支持中英文。

# Codex Atlas 0.1.15 发布说明

- 修复 Windows 桌面悬浮窗黑屏后改用不透明 WebView 带来的方形底色：原生窗口现在按 CRT 外观裁剪，边角真实透明且不会遮挡桌面点击。
- 皮肤切换和无级尺寸调整会立即同步原生窗口轮廓，不需要重启悬浮窗。
- 桌面主程序与 Android App 统一使用 `0.1.15`，Android `versionCode` 更新为 `12`。

# Codex Atlas 0.1.14 发布说明

- 桌面主程序与 Android App 统一使用 `0.1.14` 版本号，避免更新检测、下载和发布页出现版本错位。
- Android `versionCode` 更新为 `11`，支持从已安装版本正常升级。
- 包含 `0.1.13` 的悬浮窗消息发送、Codex app-server 鉴权、Android 后台同步和界面修复。

# Codex Atlas 0.1.13 发布说明

- 修复悬浮窗发送调用已移除的 `thread/queue/*` app-server 方法，改用 Codex 0.151 支持的 `thread/resume`、`turn/start` 和 `turn/steer`。
- 为 Atlas 内置 app-server 增加 capability token 握手，修复本地 WebSocket 连接被 401/403 拒绝导致的发送无效。
- 悬浮窗排队发送继续优先使用 Codex 原生 `codex queue`，旧版本 CLI 保留终端输入回退。
- 桌面版本更新为 `0.1.13`；Android 伴侣更新为 `0.1.9`（versionCode `10`）。

# Codex Atlas 0.1.10 发布说明

本版本包含：

- 修复固定 URL 模式下反向 SSH 通道未清理旧监听，导致 `remote port forwarding failed for listen port 15730` 的问题。
- 服务器通道部署会保留可诊断的 SSH 错误，并兼容 `ss`、`lsof`、`fuser` 监听检查。
- 主软件版本更新为 `0.1.10`；Android 伴侣更新为 `0.1.7`（versionCode `8`）。


# Codex Atlas 0.1.9 发布说明

本版本包含：

- 主软件运行设置增加 Atlas 桌面端软件内更新：检查 GitHub Release、复用已下载安装包、下载并启动安装。
- 修复 GitHub Release 发布流程，Android APK 会与 Windows 安装包一起上传为 Release 资产。
- Android 伴侣版本更新为 `0.1.6`（versionCode `7`）。


本版本包含：

- 使用持久 Codex `app-server` WebSocket 连接处理 Atlas 会话的恢复、后台队列、立即打断和实时状态/输出通知。
- 新建或恢复会话优先连接同一个 app-server；外部旧 CLI 会话保留 `codex queue` 和终端输入兼容回退。
- 移除 Atlas 每次工具调用的旧 `PostToolUse` Hook，避免 `hook timed out after 5s`；用户已有的其他 Hook 不受影响。


本版本包含：

- Windows / macOS 桌面端会话扫描、搜索、状态监控和 `codex resume`。
- CC Switch 当前启用供应商余额监控与异常恢复保护。
- Paseo 启动、Codex 会话全量导入和 Bridge 双端同步。
- Atlas Mini 桌面 CRT 状态组件、系统通知和审批快捷操作。
- Android 原生伴侣、ColorOS 主屏卡片、语音输入和 GitHub Release 软件内更新。
- 修复 Atlas Mini CRT 浮窗的黑色/方形背景，底部控制条与 CRT 外壳统一为透明表面。
- 修复移动端会话激活与输入继续的安全处理，并同步审批事件和实时状态。
- Android 配对页增加“自动 / 局域网 / 服务器”路线选择，选择会持久化到设备和主屏卡片。
- 修复旧版配对链接缺少 `?` 查询标记的问题，并兼容旧格式二维码。
- 修复服务器反向代理路径被错误改写为 `:15730` 导致 502；保留 `/codex-atlas` 等用户配置路径。
- Android 对旧版公网端口链接增加 `/codex-atlas` 路径兜底，连接失败时会显示实际尝试的地址。
- 更新器会校验 APK 完整性和签名；已完整下载的版本直接复用，不会重复下载。
- 发布构建改用固定 release 签名，后续版本支持 Android 覆盖更新；从旧 debug 签名版本迁移需卸载一次。
- 技能页增加中文摘要、结构化章节和原始文档查看，自动恢复 GitHub 仓库地址并支持一键打开或查找。
- 全部会话页保留完整工作目录，支持快速打开工作区，长标题和预览内容改为可读的多行布局。
- Atlas Mini 增加电视侧控、街机控制台、终端键盘、塔式工作站、宽屏控制台和便携横屏等结构化 CRT 外形；预览与桌面悬浮窗同步切换。
- 悬浮窗支持通过 Codex 原生 `queue --thread` 在后台排队发送消息，并支持图片、文档和路径附件。
- 悬浮窗增加排队与立即打断两种输入方式，以及模型、CLI 权限和思考程度快捷设置。
- Codex 模型列表合并本地缓存、当前配置、CC Switch 当前供应商和供应商模型接口。

当前限制：

- “立即打断”仍使用 Windows 终端输入注入，提交时可能短暂激活对应终端；后续将迁移到 Codex app-server 协议。
- 模型、权限和思考程度会立即写入 Codex 配置，但已在运行的当前 turn 是否热重载由 Codex CLI 决定。

安装包：

- Windows：下载 `.exe` 安装包。
- Android：下载 `codex-atlas-android.apk`，安装时允许当前来源安装应用。
