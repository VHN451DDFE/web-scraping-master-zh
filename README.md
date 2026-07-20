# web-scraping-master-zh

> 中文 Python 爬虫 AI Skill：用国内资料教学、调试和工程化 Requests、Scrapy、Playwright。

它把 HTTP、requests、XPath、Scrapy、Playwright、数据存储、调试、部署和合规检查组织成一套可按需读取的工作流。你可以用自然语言学习知识，也可以让 Skill 分析现有爬虫项目。

## 特性

- 中文优先，覆盖 Python 爬虫完整学习路径
- 支持教学、报错诊断、代码审查和工程化设计
- 覆盖 requests、httpx、Scrapy、Playwright、Selenium 和 aiohttp
- 提供反爬难度分层、调试清单、存储方案和部署检查
- 默认遵守授权、robots.txt、服务条款和隐私保护边界
- 中文资料优先来自国内技术社区，并执行版本核验和交叉验证
- 根据学习者习惯切换速答、教学、实战、审查和面试模式
- 不依赖第三方 Python 包，Skill 本身只包含 Markdown、YAML 和 PowerShell 校验脚本

## 安装

将本目录复制到对应工具的本地 Skills 目录。例如 Codex 项目级安装：

```text
<project>/.codex/skills/web-scraping-master-zh/
```

安装后使用：

```text
$web-scraping-master-zh 教我从零实现一个带限速和重试的 Scrapy 爬虫。
```

也可以直接描述任务：

```text
分析这个 Scrapy 项目为什么爬不到数据，并按优先级提出修改建议。
```

## 内容结构

```text
SKILL.md                         # 触发条件、工作流和输出规范
AGENTS.md                        # Skill 维护说明
agents/openai.yaml               # Codex 展示信息
references/knowledge-base.md     # 分主题知识库
references/sources-zh.md         # 国内中文资料来源规则
scripts/validate-skill.ps1       # Skill 结构校验
scripts/validate-knowledge-base.ps1
```

## 教学路径

```text
HTTP -> requests/httpx -> 解析 -> Scrapy -> Playwright
     -> 存储 -> 调试 -> 部署 -> 合规与维护
```

请求教学时，Skill 会先判断你的基础、目标页面、数据需求和技术约束，再选择合适的工具链。请求代码审查或故障排查时，会优先复现问题、定位根因，再给出分级修改建议。

## 合规说明

本项目只适用于你拥有权限或明确获得授权的数据采集、测试和学习场景。使用前请确认目标站点的服务条款、robots.txt、隐私要求和相关法律法规。

本 Skill 不提供绕过验证码、付费墙、权限控制或其他技术保护措施的未授权操作指南。

## 本地校验

在 Windows PowerShell 中运行：

```powershell
pwsh -File .\scripts\validate-skill.ps1
```

## 参与贡献

请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。知识库修改应包含可验证的来源、适用版本和对应示例；修复错误时请补充回归说明。

## 许可证

本项目采用 [MIT License](LICENSE)。
