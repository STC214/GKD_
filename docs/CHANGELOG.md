# 更新记录

## 2.0.3 / 102 — 2026-12-14

- 修复桌面数据库可读但没有检测文件夹锚点时，节点桥接被误判为未就绪；保留已有排除名单。
- [发布说明](releases/v2.0.3.md)。

## 2.0.1 / 101 — 2026-11-04

- 自适应彩色/主题单色前景内缩29%改为16.67%，恢复桌面图案比例；启动页按独立圆形安全区从28%微调至27%，通知向量与原PNG不变。
- 新增6项资源回归，总261项测试通过，Lint0错误/58警告；真机桌面目视、覆盖更新和回退通过，配置不变、临时文件已清理。单色/启动页日夜间实际渲染未完成，见验证边界。上述是预览验证；正式包另由v2.0.1干净标签构建，结果见[发布说明](releases/v2.0.1.md)。2.0.0附件不替换。
- 补齐启动页整数取整、日夜引用、Manifest及通知图标4项回归盲点；复审没有发现新的已确认运行时缺陷。
- 设计、测试与产物安排见[图标比例修正](icon-sizing-2.0.1.md)。

## 2.0.0 / 100 — 2026-11-04

- 正式发布 [GKD Global Bridge 2.0.0](https://github.com/STC214/GKD_/releases/tag/v2.0.0)，源码标签 `v2.0.0` 对应 `94998d38c7f745489ef267a4725544b038cc83cf`；配套模块 `2.0.0 / 2026110402`。
- Zygisk 全局节点桥接替代正常使用对 LSPosed 逐应用作用域的依赖；user0／999 共用主用户 GKD 引擎，白名单与检测文件夹仍生效，不修改 HMA，不用截图／OCR。
- 默认本地规则与在线订阅快照 `667/v575`（973 应用、3 个全局组）一同初始化，保留原有文件、启用状态与在线更新身份。
- 修复首次模块安装服务名缩进解析、延迟 Root 授权后的有界恢复，以及前台窗口尚未挂载时静态节点漏查；首次 Root 批准仍由用户完成。
- 定制版仓库、分享、反馈与发布更新入口指向本 fork；关闭上游普通 APK 自动覆盖更新，保留上游署名和在线规则更新。
- 模块卸载保留 APK、数据、规则和已有分身登记；版本号来自 `module.prop`，不再随打包时间生成。默认 ZIP 为双64位、12条目，内嵌与独立发布相同的 APK。
- 255 项 JVM 测试通过，Lint 0 错误／58 警告；真机完成 99→100→99→100 与两用户节点点击复测。v99 已验证重启自启动、白名单切换、真实开屏及自然公告；2.0 未重复重启／真实公告，Native 字节相同。完整范围见 [验证矩阵](testing/global200-release.md)。

## 2.0 文档维护 — 2026-11-04

- README、模块说明、当前进度、差异指南、测试索引和全部旧版记录统一版本边界；新增 [文档索引](README.md) 与 [现行架构契约](global-bridge-runtime.md)。
- 以下为历史变更原文。旧文中的“卸载 APK”“不授予权限”“7文件”“分钟级版本”等仅描述当时行为，不是2.0使用说明；未执行的历史测试不因文档归档而视为已完成。

---

# 2026-10-20 内置 GKD 模块

- 模块 ZIP 内置 release APK；刷入时为配置的 Android 用户安装或就地更新 GKD，并验证包安装结果。
- 移除模块时卸载安装记录所对应用户下的 GKD，同时恢复模块管理的后台 AppOps 和电池白名单。
- 打包脚本默认读取项目 release APK，支持 `-ApkPath` 并校验 ZIP 中唯一 APK 条目为 `common/gkd.apk`。
- 不自动授予 App 权限或开启无障碍；通过 shell 语法和模拟包管理流程验证，未进行实体设备测试。

# 模块包装更新（历史基线）

- KernelSU/SukiSU 模块改为纯保活：移除内置 APK、自动安装/更新、权限授予、自动开启无障碍和卸载 App；模块只处理已安装 GKD 的后台 AppOps、电池白名单、后台启动及低频恢复。
- 打包脚本不再运行 Gradle 或接受 APK 路径，并用固定 7 文件白名单校验 ZIP；移除模块恢复后台 AppOps、清理电池白名单并保留 GKD、权限与全部数据。
- 保活目标新增 `GKD_USER_ID=0`，包检测、进程 UID、服务启动、AppOps 和设置读取使用同一用户；日志大小配置会对非法值回退并应用最小值。
- 启动逻辑改为三态循环：未安装 GKD 时模块低频休眠；已安装但未运行时以最高 30 秒退避持续拉起，直到确认目标 UID 进程；成功后才进入低频保活，卸载 App 后重新回到休眠态。
- 系统服务等待不再超时退出；启动成功需连续 3 秒确认目标 UID 进程稳定存在。保活、策略刷新和日志上限均增加安全最大值，超长或非法配置不会造成整数溢出或近似永久休眠。
- Android 工程与模块目录提升到仓库根目录，移除旧的 `GKD_/` 嵌套层级，并同步打包文档。
- 将第三方安装包、设备配置和诊断日志整理到 Git 忽略的 `local-assets/` 分类目录，保持源码根目录整洁。
- KernelSU/SukiSU Ultra 模块版本号改为分钟级时间戳。
- 开机后后台启动 GKD，不主动弹出 GKD 界面。
- 增加 root 侧低频保活守护：默认每 5 分钟检查 GKD 进程；依据 GKD 保存的开关恢复常驻通知服务，尊重用户主动关闭状态。
- 默认每 30 分钟重新应用后台 AppOps 与电池白名单，并限制日志体积，避免长期运行无限增长。
- 模块管理器动作按钮会打开 GKD，并在执行页显示基础状态和最近的开机服务日志。
- 模块管理器动作按钮会检查 GKD 是否由用户单独安装；缺失时只提示，不执行安装。

# 更新内容

- 阶段 7 已整体提交为 `f36a0d71`；正式 Release `1.12.1-f36a0d7` 从干净工作区完成 R8/Vital Lint 构建并通过 v2 签名验证。
- 阶段 7 第三切片新增显式特权输入桥：坐标点击、长按和滑动依次选择 APK RootService、Shizuku/Sui、无障碍手势，并在每次降级前复核同一窗口上下文。
- Root 请求边界来自 `windowBounds ∩ visibleBounds`；诊断后端区分 `ApkRoot`、`Shizuku` 与 `Accessibility`，不再把两个特权通道统称为 Root。
- 只有明确 `Rejected/Unavailable` 才允许切换后端；Binder 异常和逐事件输入失败按可能已有副作用处理，终止本次动作，避免重复点击或重复滑动。
- Android 16 真机已验证结构化 B 站坐标点击返回 `Completed/ApkRoot`；杀死 APK RootService 后 Debug 主进程继续运行，同一点击返回 `Completed/Accessibility`，页面只导航一次且无 `AndroidRuntime` 崩溃。
- 新增默认关闭的“启用 Root 增强”开关；开启后由应用生命周期持有非 daemon RootService，Binder/连接故障按 750/1500ms 最多自动重连两次，关闭后立即解绑，拒绝和 8 秒超时不循环请求。
- Root AIDL 升级到协议 2，事务 6 只返回结构化只读前台 Task；前台融合优先使用 Root Task，缺失或读取失败时保留 Shizuku 回退，不放宽 `Confirmed + Application` 动作门。
- Android 16 独立 Debug 包已完成协议 2 真机验收：关闭 Shizuku 后，B 站一次性规则仍由 Root Task 确认可执行并通过 `ApkRoot` 导航；RootService 被杀后约 1 秒自动重连，关闭 Root 开关后保持断开，重新开启后恢复连接。
- Root 未授权时 8 秒无回调会稳定收口为 `connection timeout`，不会循环请求；撤权并终止既有 RootService 后无法重新提权，同一 B 站安全动作可降级为 `Accessibility` 且只执行一次。保留数据覆盖更新不会绕过撤权，重新授权并冷启动后可恢复协议 2 连接。
- SukiSU 外部撤权只保存后续 `allow=0`，不会主动杀死已经运行的 UID 0 进程；“启用 Root 增强”说明新增即时撤权提示，要求先关闭 App 内开关以立即解绑并终止非 daemon RootService。
- 阶段 7 首个最小切片固定 libsu 6.0.0，引入普通非 daemon APK RootService；当前 AIDL 只暴露协议版本、远端 PID/UID 和服务包名，不包含任意 shell、文件路径、订阅或数据库入口。
- RootService 每次调用校验调用 UID、UID 对应包和共享 UID 下的签名一致性；客户端只接受 UID 0、协议与包名匹配的 Binder，并处理 Binder 死亡、空 Binder、授权异常和 8 秒连接超时。
- “Root 与授权状态”弹窗会按需请求 APK RootService 并显示远端身份；启用 Root 增强后，常规应用生命周期会直接持有连接，普通规则不再依赖先打开该弹窗。
- Android 16 真机确认 APK RootService 以 UID 0 运行且协议为 1；杀死 root 子进程后 App 不崩溃，诊断保留 `binder died`，手动重连生成新 PID。强停、覆盖更新和卸载 Debug 包后均无 daemon 残留。
- RootService 第二切片新增 Parcelable 结构化 `tap/swipe` 请求：只接受数值动作、displayId、有限坐标、时长和半开窗口边界，拒绝未知动作、NaN/Infinity、越界坐标、非法时长及非规范 Tap；返回 Completed/Rejected/Unavailable/Failed，不开放命令或路径。
- 增加米游社签到规则兼容层：原神/绝区零分支使用“每日签到”标题锚点，星穹铁道分支使用奖励结构签名并设置 5 秒最短冷却；不改写订阅文件，不影响订阅在线更新。
- 修复自动化先启动、应用规则稍后加载时静止页面不补查的问题。
- 修复规则汇总在监听协程订阅前已加载时，首个真实汇总被 `drop(1)` 跳过的竞态。
- 修复规则查询期间到达的新事件被直接丢弃的问题；事件风暴现在合并为一个后续唤醒，查询事件缓冲保持常量空间。
- 前台判断开始使用多条任务中的 focused/visible/running 状态，并新增焦点窗口、root 包名、用户和显示屏统一快照；冲突快照默认禁止执行。
- 收紧前台快照确认条件：任务必须同时 focused、visible、running，两个 TaskStack 回调统一重新采样焦点任务。
- 前台窗口新增 Application、InputMethod、SystemUI、PermissionController、PictureInPicture、AccessibilityOverlay 和 SystemOverlay 分类；非普通应用覆盖层默认禁止规则动作。
- Task 与焦点窗口冲突改为一次 150ms 有界确认，不做周期轮询；确认后的统一快照现已接管规则查询和动作提交前校验。
- 动作提交前再次核对 taskId、windowId 和 appId，窗口上下文变化时以 `StaleContext` 终止，不向旧窗口发送动作。
- 修复 Android 16 上可见输入法和画中画窗口可能同时为 `focused=false/active=false` 而被漏判的问题；交互窗口列表中存在时仍优先阻断宿主规则。
- 修复权限控制器已成为顶部 Task、但无障碍仍把底层 App 窗口标为 focused 时的漏判；现在同时核对 Task 与 Window 包名。
- 修复静态页面前台冲突复查被旧 Activity 的空规则集提前拦截的问题；延迟任务现在先重新确认前台，再进入规则查询。
- 根节点包与已确认前台不一致时，每个上下文最多补查一次，避免持续错配触发 150ms 无限重试。
- TaskStack 提供 Activity 时不再被同包的旧 `STATE_CHANGED` 事件覆盖；只有 Task Activity 缺失时才使用事件兜底。
- 150ms 前台确认改用单调时钟计时，系统时间校准或回拨不再延长确认窗口。
- 窗口或 root 在切换期暂时为空时，按 50/100/200/400/800ms 有限退避恢复；没有窗口切换信号时不会自行轮询。
- 窗口状态和内容事件引入 generation；旧 generation 已匹配的节点禁止进入动作提交，下一轮查询会整体失效旧 root/子节点缓存。
- 动作前强制刷新目标节点；刷新失败时仅允许从同包、同 windowId、同 displayId、同 generation 的新 root 重新定位一次，不复用旧坐标。
- 修复有限恢复被前台确认提前拦截的问题；焦点应用窗口已存在但 root 尚未挂载时，现在会在任何规则执行前进入五级恢复。
- Content 事件不再推进全局窗口 generation，避免 WebView、倒计时和视频页持续变化时反复取消合法动作；State/App/亮屏/动作仍执行结构失效。
- 五级恢复改为整个切换窗口共享总预算，上下文变化不再重新获得五次机会。
- 节点缓存默认时效缩短为文本 500ms、结构 1000ms并使用单调时钟；保留原 1000/2000ms 保守设备策略。
- displayId 与 rotation 进入窗口令牌；旋转或显示上下文变化会使旧选择结果失效。
- 新增统一 `ActionExecutor`：规则动作提交时携带 displayId、windowId、rotation、窗口区域和可见区域，Root 与无障碍后端回退前重新确认窗口上下文。
- 节点点击或长按 API 明确拒绝时，只允许尝试最近一个可点击父节点；已接受、已完成及未知副作用动作不会自动重复。
- Root 点击、长按和滑动显式指定目标 displayId；非默认显示屏在没有对应无障碍手势能力时拒绝回退，不向错误显示屏发送坐标。
- 动作诊断新增目标类型、执行后端、窗口区域及重试次数，节点、父节点、Root 坐标、无障碍手势和全局动作可以分别统计。
- 可观察动作完成后最多等待 350ms：目标节点消失、窗口变化或 generation 变化时标记 `Verified`；没有观察到变化时标记 `Inconclusive`，保持原动作成功语义且绝不自动重发。
- `none`、`swipe` 和失败动作不进入默认验证等待，避免无意义延迟；验证使用单调时钟并与规则提交前的窗口令牌保持一致。
- B 站一次性安全导航规则已完成 Android 16 真机验证：节点动作在 104ms 内以 `GenerationChanged` 标记为 `Verified`，同时记录 display/window/边界字段，后续旧规则以 `StaleContext` 跳过且没有重复动作。
- 米游社漏执行现在可通过结构化诊断明确区分选择器未命中、窗口不可用和动作失败。
- 脏工作区构建的 APK 版本追加 `-dirty`，避免未提交代码与纯提交版本重名。
- 优化快照结果提示文案
- 修复某些场景无障碍服务状态判断错误
- 修复某些设备新安装应用后对应规则不启用

## 更新方式

- GKD - 设置 - 关于 - 检测更新
- 下列方式之一

<a href="https://gkd.li/guide/"><img src="https://e.gkd.li/f23b704d-d781-494b-9719-393f95683b89" alt="Download from GKD.LI" width="32%" /></a><a href="https://play.google.com/store/apps/details?id=li.songe.gkd"><img src="https://e.gkd.li/f63fabeb-0342-4961-a46d-cac61b0f8856" alt="Download from Google Play" width="32%" /></a><a href="https://github.com/gkd-kit/gkd/releases"><img src="https://e.gkd.li/c1ef2bb9-7472-46d5-9806-81b4c37e5b4d" alt="Download from GitHub releases" width="32%" /></a>
