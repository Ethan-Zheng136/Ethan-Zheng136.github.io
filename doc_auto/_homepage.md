# 首页链接

首页简介、News 和整张经历卡中的 Neolix 官网地址，以及 Hyper² 项目卡的论文和代码链接，均在 `_pages/about.md` 维护。News 有单独的链接，部分条目按设计留空。

运行 `bundle exec ruby _tests/homepage_test.rb` 检查简介的 Markdown 链接和生产构建后的项目卡。

修改时间：2026-12-12 16:22:59 +0800

## 欢迎语动画

首页从 `_includes/welcome-heading.html` 渲染完整标题。字符按 150 毫秒的间隔出现，挥手图出现后停留 1.5 秒再打出 Welcome。约 5.4 秒后显示整句，保持到离开页面。样式位于 `_pages/about.md`，选择减少动态效果时直接显示整句。

修改时间：2026-12-12 16:43:13 +0800

## 论文卡片

DIAL 的论文题名取自 [arXiv v3](https://arxiv.org/abs/2605.00924v3)，代码入口使用[更名后的仓库](https://github.com/Ethan-Zheng136/DIAL)。

驾驶风格论文的题名、署名顺序及通讯作者标记取自[论文 v2 首页](https://arxiv.org/pdf/2610.14802v2)，代码入口为 [Drive-Yourself](https://github.com/Ethan-Zheng136/Drive-Yourself)。

修改时间：2026-12-12 16:57:03 +0800

简介、News 的实习条目以及 Neolix 经历卡（含公司名、Logo 和职位）均可打开英文官网。

修改时间：2026-12-12 17:01:41 +0800

News 中的 Hyper² 和 DriveCombo 分别链接到 BMVC 2026 与 CVPR 2026 的官方论文集条目。

修改时间：2026-12-12 17:11:25 +0800

News 中的 UMPE（ICRA 2026）、Delving into Uncertainty（IROS 2025）和 Chameleon（ICRA 2025）均通过 DOI 链接到 IEEE Xplore 会议论文页。

修改时间：2026-12-12 17:16:24 +0800

## 论文作者样式与投稿信息

首页论文卡片的作者行共用 `.publication-authors`，使用 13px 斜体，只有 Guantian Zheng 加粗。带主页的姓名用链接，其余姓名用 `span`，两者都显示为 `#ca6f6f`。共同一作和通讯作者标记保留在姓名外。DIAL 卡片显示 ACL 2027 submission。

运行 `bundle exec ruby _tests/homepage_test.rb` 检查作者加粗范围、构建后的姓名标签和 DIAL 投稿信息。

修改时间：2026-12-17 21:39:07 +0800
