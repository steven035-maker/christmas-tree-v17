# 圣诞树 v17.6 · Christmas Tree

单文件 HTML 的 3D 粒子圣诞树页面，纯前端 Canvas 手写渲染，零依赖、零外链、离线可跑，可部署到 GitHub Pages。

## 特性

- 3D 螺旋彩灯树：三层螺旋灯带 + 内层暗灯 + 枝叶粒子，绕 Y 轴实时旋转，透视投影带景深
- **三种风格，右上角「风格」按钮循环切换**（选择记在 localStorage）：
  - 全屏·科技（默认）：锥面按等面积采样 + 黄金角错位分布，粒子铺满整屏且均匀；青蓝紫冷色、网格点阵背景、锥面线框环、上行扫描光带、漂浮尘埃
  - 光带：稀疏细光带，大颗灯泡为主
  - 密林：2600 颗枝叶粒子的浓密星空感
- 顶部五角星：脉冲光晕 + 旋转射线 + 随机星光
- 环境层：飘雪、闪烁星空、地面暖光、暗角
- 交互：拖动旋转（松手有惯性）、点击/回车放烟花
- **手势控制（MediaPipe，浏览器内本地推理）**：左右移动手掌→旋转，张开手掌/握拳→粒子散开/聚拢，手离镜头远近→缩放。模型与 WASM 全部放在 `/vendor`、`/models`，不走 CDN，不联网也能用
- 音效：内置 Web Audio 合成的《Jingle Bells》铃声循环，右上角可开关（需点击触发，浏览器策略）
- 响应式：手机竖屏 / 桌面横屏自适应，DPR 高清渲染，尊重 `prefers-reduced-motion`

## 照片墙玩法

点右上角「📷 照片」选图（可多选，最多 10 张）：

- 照片自动压缩到 900px 内，做成拍立得卡片，绕着树慢慢漂浮，跟着旋转一起转
- 照片存在浏览器 IndexedDB 里，**只在你当前设备可见，不上传任何服务器**；换电脑/换浏览器就看不到了
- 长按「📷 照片」按钮 1.3 秒可清空本机照片
- 想让所有访客都看到同一批照片：把图片放进仓库 `photos/` 目录再改代码预加载（下一步可做）

## 手势玩法

点右上角「✋ 手势」授权摄像头后：

| 动作 | 效果 |
| --- | --- |
| 手掌左右平移 | 整棵树跟着转 |
| 张开五指 | 粒子向外炸开成星云 |
| 握拳 | 粒子收拢，回到圣诞树 |
| 手靠近/远离镜头 | 放大/缩小 |

摄像头画面只在本地做识别，不上传任何服务器。**摄像头能力需要 https 或 localhost**，所以请用 Pages 线上地址测，直接双击本地文件（file://）浏览器会拒绝授权。

## 文件

| 文件 | 用途 |
| --- | --- |
| `index.html` | 页面本体，单文件，双击即可 |
| `preview.png` | 效果预览图 |
| `deploy-github-pages.ps1` | 一键建仓库 + 推代码 + 开 Pages |
| `.nojekyll` | 关掉 Jekyll，避免页面被加工 |

## 本地预览

```powershell
Start-Process "index.html"
```

## 一键部署到 GitHub Pages（需要 Personal Access Token）

1. 打开 GitHub → Settings → Developer settings → Personal access tokens → **Fine-grained tokens**
2. 权限勾选：`Administration: Read and write`（建仓库）、`Contents: Read and write`（推代码）、`Pages: Read and write`（开 Pages）
3. 在本目录执行：

```powershell
.\deploy-github-pages.ps1 -Token "ghp_xxxxxxxx" -RepoName "christmas-tree-v17"
```

脚本会：验证身份 → 建同名仓库 → 初始化 git 并推送 → 调用 Pages API 开通站点，最后打印访问地址。

> 私有仓库的 Pages 需要 GitHub Pro/Team；公开仓库直接可用。
> 首次生效约 1–2 分钟，地址形如 `https://<你的用户名>.github.io/christmas-tree-v17/`。

## 手动部署（不想用脚本）

```powershell
git init -b main
git add .
git commit -m "feat: christmas tree v17.6"
git remote add origin https://github.com/<用户名>/christmas-tree-v17.git
git push -u origin main
```

推送后在仓库 Settings → Pages → Source 选 `Deploy from a branch`，Branch 选 `main` / `/ (root)`，Save。

## 想改的地方

| 需求 | 位置 |
| --- | --- |
| 灯的颜色 | `PALETTE` 数组（16 行附近） |
| 树高 / 胖瘦 | `TH`、`TR` 的比例系数（`build()` 开头） |
| 旋转速度 | `spin` 初值 `0.00034` |
| 螺旋圈数 | `5.3 * TAU`（外层灯带） |
| 飘雪数量 | `Nsn` 计算式 |
| 底部文案 | `<div class="hero">` 里的 `h1` / `sub` / `hint` |
| 音乐开关 | 右上角按钮，或直接删掉 `#musicBtn` |

## 兼容性

Chrome / Edge / Safari 15+ / 移动端浏览器。iOS 静音键打开时无声属正常。
