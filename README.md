# claude-skill-auditor

> Big-task implementation auditor skill for Claude Code

A [Claude Code](https://code.claude.com) skill for Big-task implementation auditor skill for Claude Code.

## Install

```bash
git clone https://github.com/VladimirFyodorov/claude-skill-auditor ~/.claude/skills/auditor
```

Or via plugin manager (if you have `dev-workflow-skills-registry` added):

```bash
/plugin install auditor@dev-workflow-skills
```

## Configure (optional)

```bash
bash ~/.claude/skills/auditor/install.sh
```

For deep context collection from your codebase:

```bash
bash ~/.claude/skills/auditor/install.sh --deep
```

## Usage

```
/auditor <args>
```

```
//auditor example
```

## Requirements

- `DEV_WORKFLOW_ROOT` environment variable set to your `dev-workflow` repo path
- `claude` CLI installed

## License

MIT — see [LICENSE](LICENSE)
