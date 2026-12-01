# Gifting a skill

Thank you for giving back to the community. Here's how to add your skill.

## 1. Make a folder

Create `skills/<your-skill-name>/` using lowercase letters and hyphens (for example `skills/tide-checker/`). Everything your skill needs goes in that folder.

## 2. Write `SKILL.md`

```markdown
---
name: your-skill-name
description: What it does and when Claude should use it. Be specific; this is how Claude decides to load it.
---

# Your Skill Name

Gifted by: Your Name (@your-github-handle)

Instructions for Claude go here.
```

Scripts, templates or reference files can sit next to `SKILL.md` in the same folder.

## 3. Open a pull request

Before you open it, check:

- [ ] Your skill is in its own folder under `skills/`, and you changed nothing outside it (except the table below)
- [ ] `name` in the frontmatter matches the folder name
- [ ] The `description` says when to use it, not just what it is
- [ ] "Gifted by" names you
- [ ] No API keys, passwords, personal data or private company information
- [ ] You tried it yourself in Claude Code
- [ ] You added a row to the skills table in `README.md`

By contributing, you agree your skill is shared under the repo's [MIT license](LICENSE).
