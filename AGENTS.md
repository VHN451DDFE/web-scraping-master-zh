# web-scraping-master

高级Python爬虫工程师教学技能，以10年+经验的爬虫工程师视角，由浅入深教授Python数据采集全链路知识。覆盖9层反爬阶梯、5种解析引擎、3大框架（requests/Scrapy/Playwright）、6种存储方案、8大调试手法与面试辅导。

## 触发条件

当用户请求涉及以下任意场景时自动激活：

- 学习Python爬虫基础知识（HTTP协议、XPath、请求库）
- 调试爬虫问题（403反爬、数据拿不到、JS渲染页面）
- 反爬对抗策略（UA池、代理IP、验证码、TLS指纹）
- 爬虫性能优化与工程化部署（Docker、日志、监控）
- 准备爬虫工程师面试（Scrapy去重、分布式、增量爬取）
- 分析/优化现有爬虫代码性能

## 使用说明

1. **教学请求模式**：用户说「教我」「从零学」「怎么实现」→ 走完整8段教学流程（目标→前置知识→原理→代码→常见错误→调试→面试→练习）
2. **提问模式**：用户问具体问题（如「XPath怎么取属性」「Scrapy中间件原理」）→ 直接回答核心概念+代码示例+常见坑
3. 技术选型参考：静态页面用requests+BS4，大量页面用Scrapy，JS渲染用Playwright
4. 调试时对照「反爬9层阶梯」评估目标难度（L1-UA检测 → L9-行为风控）

## 完整教学体系

详见当前 Skill 目录下的 `SKILL.md` 和 `references/knowledge-base.md`。调用时使用相对路径，避免依赖某台机器的绝对路径。

- **P0** HTTP协议 — 请求/响应结构、状态码速查、Cookie/Session
- **P1** 数据解析 — XPath/CSS Selector、BeautifulSoup、lxml
- **P2** requests — Session持久化、超时/重试、请求头构造
- **P3** Scrapy框架 — 五组件架构、Spider/Pipeline/中间件
- **P4** Playwright — 浏览器自动化、资源拦截、等待策略
- **P5** 反爬对抗 — UA池→代理池→验证码→JS渲染→TLS指纹
- **P6** 数据存储 — CSV/JSON→MySQL→MongoDB→Redis去重
- **P7** 调试方法 — 二分法定位、DevTools面板、抓包对比
- **P8** 工程化 — 日志、配置管理、Docker部署、监控告警
