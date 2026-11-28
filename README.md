# Shortcuts Unauth Gate（cn.qwq）

作者：777qwq ｜ rootless ｜ iOS 15–17（17.0.3 已验证 hook 目标存在）

复现 Powercuts「Allow running sensitive actions unauthenticated」的能力，供 Triggr
触发 Shortcuts 时跳过敏感动作的确认/Face ID 预检。

## 文件说明

| 文件 | 说明 |
|---|---|
| `Tweak.x` | 唯一 hook：`-[WFIntentExecutor showConfirmationForInteraction:confirmationRequired:authenticationRequired:completionHandler:]`，开关开→两个标志清零后调 orig |
| `UnauthGate.plist` | 注入过滤器：Shortcuts app（bundle `com.apple.shortcuts`）+ 后台 runner（ShortcutsIntents / BackgroundShortcutRunner） |
| `layout/.../cn.qwq.plist` | 设置页入口（PreferenceLoader 内联 items，无需单独 bundle） |
| `control` / `Makefile` | rootless 打包配置 |

## 构建与安装

```bash
export THEOS=~/theos
export THEOS_PACKAGE_SCHEME=rootless   # Makefile 里已声明，双保险
make package
# 产物：packages/cn.qwq_1.0.0_iphoneos-arm64.deb
```

安装后 Settings → 往下拉找到「Shortcuts Unauth Gate」，开关默认开。

## 工作原理

- 偏好域：`cn.qwq`，键 `allowRunningUnauthenticatedActions`（默认开）。
- darwin 通知 `cn.qwq/ReloadPrefs` 热重载，改开关不用注销。
- `INSTALL_TARGET_PROCESSES = Shortcuts`：安装后自动重启 Shortcuts app 使 hook 生效。

## 验证清单（装机后）

1. 设备控制台（Console/iOSConsole/idevicesyslog）搜 `[cn.qwq]`：
   出现 `WFIntentExecutor gate hook armed` 即 hook 就位；若出现 `WARNING: … not found`
   说明你的 iOS 17.x 小版本改了这个选择器，需要重新定位（17.0.3 已确认存在）。
2. Shortcuts 里放一个敏感动作（如删除照片类），手动跑一次：应不再弹 Face ID/确认。
3. Triggr 指派「Single Press / 状态栏双击 → Shortcuts 动作」触发同一工作流：同样不弹。
4. 锁屏状态触发：Triggr 会等你解锁后才执行（这是 OS 层行为，本 tweak 不绕、也不该绕）。

## 已知边界

- 只移除 Shortcuts 自身的预检；系统级保护（锁屏、逐 action 的 OS 认证）不受影响，
  部分敏感动作仍然会要求认证——这与 Powercuts 官方描述一致（"Does NOT work with all
  sensitive actions"）。
- Mail / Message 触发的自动化即使确认被放行，Apple 还在别处把关。
- 如果同时装了 Powercuts：两者 hook 同一方法，后装者的 hook 链在外层，功能上等效，
  建议二选一，避免混淆排查。
