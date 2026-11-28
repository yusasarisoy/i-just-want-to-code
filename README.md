![i-just-want-to-code icon: a smiling face with headphones, in focus mode](assets/icon.png)

# i-just-want-to-code

**The work around your code, one command each.**

Pull requests, tickets, timesheets, builds, standups and team messages, handled by **justcode** on the tools your team already uses. Claude sets it up with you; you stay in your editor.

`ship` · `tpull` · `tlog` · `tcheck` · `ticket` · `standup` · `release-notes` · `nudge` · `build` · `vpn`

---

## 😮‍💨 Before / after

> **Before:** push, open the code host, create the PR, paste the title, add reviewers, flip auto-merge, open the tracker, move the ticket, open the timesheet, log an hour, copy the link, paste it in the team channel. Seven tabs, four copy-pastes, one forgotten timesheet.

> **After:** `ship -l 9-10 -a`

Add `-n` to see the plan first. It reads everything and writes nothing:

```console
$ ship -n -l 9-10 -a
✓ signed in as alice
✓ target main
[dry-run] git push -u origin feature/ABC-123-login
[dry-run] create pull request feature/ABC-123-login -> main: "Add login screen"
[dry-run] request reviewers: bob
[dry-run] enable auto-merge (squash) when checks pass
[dry-run] move ABC-123: 'In Progress' -> 'In Review'
[dry-run] log 1h on ABC-123, 2026-11-28 09:00
[dry-run] post to slack: <new pull request>
```

**✓** done · **•** skipped · **✗** failed. Every command is safe to run twice.

## 🧰 Commands

| | command | what it does |
|---|---|---|
| 🚀 | `ship` | pushes, opens the PR with reviewers, moves the ticket, logs the time, tells the team |
| ⬇️ | `tpull` | pulls safely; on divergence it recommends rebase or merge and you choose |
| ⏱️ | `tlog` | logs time in one line: `tlog ABC-123 9-10` |
| 📅 | `tcheck` | shows the short days of your week; `--fill` proposes entries from your commits |
| 🎫 | `ticket` | creates tickets from a short draft file |
| 🗣️ | `standup` | writes Yesterday, Today and Blockers from your own activity |
| 📝 | `release-notes` | turns the tickets between two tags into notes |
| 🔔 | `nudge` | sends one friendly reminder to reviewers who have kept you waiting |
| 📦 | `build` | builds from a clean checkout, uploads, announces it |
| 🔐 | `vpn` | checks, starts and watches your VPN |

Plus `justcode` (setup, doctor, config, trust, custom commands) and `justcode-post` (send any text to Slack, Teams, a webhook or the clipboard). Every command takes `-n` and `-h`.

## 📥 Install

Two parts: the **plugin** (teaches Claude justcode) and the **runtime** (the shell commands). Needs `zsh`, `git`, `curl` and `jq` on macOS or Linux (WSL works too).

**1. Plugin, in Claude Code**

```text
/plugin marketplace add yusasarisoy/i-just-want-to-code
/plugin install i-just-want-to-code@i-just-want-to-code
```

**Claude app:** from the plugin directory, once i-just-want-to-code is listed there.

**2. Runtime.** Ask Claude to "set up justcode". It fetches the release that matches the plugin, checks it against the pinned sha256, shows you what the installer would do and installs only after your yes.

Rather do it yourself? Read `runtime/install.sh` if you like, then:

```bash
git clone https://github.com/yusasarisoy/i-just-want-to-code.git
cd i-just-want-to-code
zsh runtime/install.sh -n
zsh runtime/install.sh
```

## ⚡ Quick start

Say this to Claude:

> set up justcode

It looks at your remote, your branch names and your tools, asks a few clickable questions, shows the whole config and writes nothing until you say yes. Then it connects each tool with you, one at a time, and proves it works with a dry run.

Then just talk to it:

| you say | Claude does |
|---|---|
| "ship this as a draft, reviewer bob" | shows `ship -n`, ships on your yes |
| "how many hours am I missing this week?" | runs `tcheck` |
| "fill my missing hours from my commits" | proposes the entries, logs them on your yes |
| "write my standup, blocker: waiting for the API keys" | drafts it, sends it on your yes |
| "remind reviewers about my waiting PRs" | shows the one message and who it pings |

See a `✗`? Ask Claude about it. Every one has a fix in [`connect.md`](plugin/skills/i-just-want-to-code/references/connect.md), and Claude walks you through it.

## 🛡️ Safe by default

- **Dry run first, always.** Claude shows `-n` and asks again before every real run.
- **Your tokens stay in your keychain.** Never in a command line, a log or a chat. justcode never asks you for one.
- **Nothing goes out without a yes.** Standups, nudges and release notes are shown first.
- **Fails closed.** A mismatched account, a failed search or an unreachable host stops it before anything is written.
- **No surprise merges.** Auto-merge waits for checks, and justcode never merges by itself.
- **Repo config runs only once you trust it**, like direnv.

## 🔌 Works with

| | |
|---|---|
| Code | GitHub (incl. Enterprise) · GitLab (incl. self-hosted) · Bitbucket Cloud |
| Tickets | Jira Cloud · Jira Data Center · Linear |
| Time | Tempo Cloud · Tempo DC · Toggl Track · Clockify |
| Builds | TestFlight · Google Play · any command |
| Messages | Slack · Microsoft Teams · webhook · clipboard |
| VPN | any client with a CLI or an app |

Missing yours? Ask Claude to add a provider, or write one: it is a single small file.

## 📚 More

- [Guide](docs/guide.md): setup without Claude, every way to configure, teams, custom commands, contributing
- [Connecting your tools](plugin/skills/i-just-want-to-code/references/connect.md): where each token comes from, and what each error means
- [Every setting](plugin/skills/i-just-want-to-code/references/config.md)

## ⚠️ Disclaimer

justcode acts on your real accounts: it can push, merge, change tickets, log time, upload builds and post to your team. It comes **as is, with no warranty**; you are responsible for every run you approve, so read the `-n` output first. justcode is not affiliated with or endorsed by GitHub, GitLab, Atlassian, Linear, Tempo, Toggl, Clockify, Apple, Google, Slack, Microsoft or any other vendor; their names and trademarks belong to their owners. Your use of each service follows its own terms and rate limits. Full text: [DISCLAIMER.md](DISCLAIMER.md).

## 📄 License

[MIT](LICENSE)
