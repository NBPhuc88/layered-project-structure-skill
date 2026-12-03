# Layered Project Structure

An Agent Skill for organizing features along clear entry-point, business-logic, and data-access boundaries. The skill follows your project's existing conventions and includes examples for ASP.NET Core, Spring Boot, NestJS, FastAPI, Laravel, Go, React, and Vue.

- [Main guide](skills/layered-project-structure/SKILL.md) describes each layer's responsibilities, request/response/DTO contracts, and file layout.
- [Framework examples](skills/layered-project-structure/references/framework-mappings.md) illustrates the same operation across multiple stacks.
- [Data access guide](skills/layered-project-structure/references/data-access.md) covers SQL/ORM queries, search, pagination, indexes, migrations, transactions, retries, and verification on the target database engine.

## Install the skill into a project

From a local clone of this skill repository, run the command below on Linux or macOS. Replace the path with the root directory of your target project.

```sh
./install.sh /path/to/target-repo
```

Result in the target project:

```text
.agents/skills/layered-project-structure/
├── SKILL.md
└── references/
    ├── data-access.md
    └── framework-mappings.md
```

Open the target project in Codex and invoke `$layered-project-structure`. To ensure your whole team gets the same version on pull, commit the skill directory in the target repo. To update, pull the latest changes in this skill repo and re-run the install command. If the installed copy in your project differs, the command will report its path so you can review before replacing it. [Codex documentation on where local skills are loaded](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

## Let an agent read directly

Give the agent read access to a local clone of this repository and the target project. The agent can find the entry point via [AGENTS.md](AGENTS.md), or you can pass the path to `SKILL.md` directly in your prompt.

```text
Read /path/to/layered-project-structure-skill/skills/layered-project-structure/SKILL.md
and apply it to the orders module in /path/to/target-repo.
```

For agents that support loading skills, provide the entire `skills/layered-project-structure/` directory so links to reference documents continue to work.

## Install once for use across multiple repos

Clone this repository and run the following from the clone's root directory on Linux or macOS. Copy the entire skill directory to keep all accompanying references intact.

```sh
skill_root="$HOME/.agents/skills"
mkdir -p "$skill_root"
cp -R skills/layered-project-structure "$skill_root/"
```

If Codex already loads this skill from another personal directory, update the copy in that directory instead. To get a newer version, run `git pull` in your clone and copy the skill directory to the same location again. [Codex documentation on where local skills are loaded](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

## Invoke the skill

Open the target project in Codex and mention the skill name in your prompt.

```text
Use $layered-project-structure to organize the orders module following the repo's conventions.
Use $layered-project-structure to review list queries, composite indexes, and order write transactions.
```
