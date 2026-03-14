# cursor-rtk

Cursor plugin that integrates [RTK (Rust Token Killer)](https://github.com/rtk-ai/rtk) to reduce LLM token consumption by 60-90% on shell commands.

Install the plugin and every shell command Cursor runs is automatically routed through RTK's intelligent filtering proxy. No `.cursorrules` file needed.

## Prerequisites

RTK must be installed on your system:

```bash
brew install rtk
```

Verify installation:

```bash
rtk --version   # Should show "rtk 0.29.0" or similar
rtk gain         # Should show token savings stats
```

See [RTK installation docs](https://github.com/rtk-ai/rtk#installation) for other install methods.

## What's included

### Rule (`rules/rtk-usage.mdc`)

An always-active rule that instructs Cursor's AI to use `rtk` prefixed commands. Covers git, file operations, test runners, linters, containers, package managers, and more.

### Hook (`hooks/rtk-rewrite.sh`)

A `beforeShellExecution` hook that automatically rewrites shell commands through `rtk rewrite` before they execute. This is the safety net that ensures 100% coverage even if the AI forgets to prefix a command.

If RTK is not installed, the hook passes commands through unchanged.

### Skill (`skills/rtk-setup/SKILL.md`)

A skill the AI can invoke to help install, verify, and troubleshoot RTK.

## How it works

```
  Without plugin:                         With plugin:

  Cursor  --git status-->  shell          Cursor  --git status-->  hook  -->  rtk  -->  git
    ^                        |              ^                       |          |          |
    |   ~2,000 tokens (raw)  |              |   ~200 tokens         | rewrite  | filter   |
    +------------------------+              +------- (optimized) ---+----------+----------+
```

RTK applies four strategies per command:

1. **Smart filtering** -- removes noise, comments, whitespace, boilerplate
2. **Grouping** -- aggregates similar items (files by directory, errors by type)
3. **Truncation** -- keeps relevant context, cuts redundancy
4. **Deduplication** -- collapses repeated log lines with counts

## Token savings

| Operation | Standard | RTK | Savings |
|-----------|----------|-----|---------|
| `git status/diff/log` | 2,000-10,000 | 200-2,500 | -75-80% |
| `cat` / file reading | 40,000 | 12,000 | -70% |
| `grep` / `rg` | 16,000 | 3,200 | -80% |
| Test runners | 25,000 | 2,500 | -90% |
| Linters | 3,000 | 600 | -80% |

## Links

- [RTK repository](https://github.com/rtk-ai/rtk)
- [RTK troubleshooting](https://github.com/rtk-ai/rtk/blob/master/docs/TROUBLESHOOTING.md)
- [RTK architecture](https://github.com/rtk-ai/rtk/blob/master/ARCHITECTURE.md)
