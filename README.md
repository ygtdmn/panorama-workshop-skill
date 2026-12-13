# panorama-workshop

An agent skill for working the Panorama Season 4 Workshop at admin.panorama.garden for an artist: the day's story, pictures, Dav's music takes, builds and the scene editor. `SKILL.md` is the entry point; `references/` holds the detail and `scripts/pano.sh` makes the API calls.

Install it by cloning into the agent's skills folder, for Claude Code:

```bash
git clone https://github.com/ygtdmn/panorama-workshop-skill ~/.claude/skills/panorama-workshop
```

The agent needs the artist's admin secret in `PANORAMA_ADMIN_SECRET`. Never commit it.
