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

Instructions for Claude go here.
```

Keep `SKILL.md` about the user, not about you: Claude loads it into everyone's session, so write "the user" rather than
your name, and leave out your company, your machine and your own setup.

Scripts, templates or reference files can sit next to `SKILL.md` in the same folder.

## 3. Write `README.md` (your credit and the how-to)

Put a `README.md` in the same folder. Claude doesn't load it; people read it on GitHub. Start it with your credit:

```markdown
# Your Skill Name

**Gifted by Your Name ([@your-github-handle](https://github.com/your-github-handle))**
```

Then explain what it does, what it needs, how to install it and how to use it. See
[mission-control-dashboard](skills/mission-control-dashboard/README.md) for an example.

## 4. Open a pull request

Before you open it, check:

- [ ] Your skill is in its own folder under `skills/`, and you changed nothing outside it (except the table below)
- [ ] `name` in the frontmatter matches the folder name
- [ ] The `description` says when to use it, not just what it is
- [ ] Your folder's `README.md` credits you, and `SKILL.md` does not name you or your company
- [ ] No API keys, passwords, personal data or private company information
- [ ] You tried it yourself in Claude Code
- [ ] You added a row to the skills table in `README.md`

By contributing, you agree your skill is shared under the repo's [MIT license](LICENSE).
