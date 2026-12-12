# 首页链接

首页简介和经历卡中的 Neolix 官网地址，以及 Hyper² 项目卡的论文和代码链接，均在 `_pages/about.md` 维护。News 有单独的链接，部分条目按设计留空。

运行 `bundle exec ruby _tests/homepage_test.rb` 检查简介的 Markdown 链接和生产构建后的项目卡。

修改时间：2026-12-12 16:22:59 +0800

## 欢迎语动画

首页从 `_includes/welcome-heading.html` 渲染完整标题。字符按 125 毫秒的间隔出现，挥手图出现后停留 1.25 秒再打出 Welcome。约 4.5 秒后显示整句，保持到离开页面。样式位于 `_pages/about.md`，选择减少动态效果时直接显示整句。

修改时间：2026-12-12 16:43:13 +0800
