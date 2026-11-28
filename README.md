<div align="center">

<img src="assets/icon.png" width="112" alt="i-just-want-to-code icon: a smiling face with headphones, in focus mode">

# i-just-want-to-code

**You came to write code. justcode does the rest.**

<sub>Pull requests · tickets · timesheets · standups · release notes · builds · team messages</sub>

<br>

[Install](#-install) · [Quick start](#quick-start) · [Commands](#commands) · [Guide](docs/guide.md)

</div>

<br>

Shipping a branch should not take seven tabs. Push, open the PR, add reviewers, move the ticket, log the hour, tell the team: that is one line now.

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

`-n` shows the plan and writes nothing. Drop it when the plan looks right.

<br>

## Commands

<table>
<tr><td><code>ship</code></td><td>push, open the PR, request reviewers, move the ticket, log time, tell the team</td></tr>
<tr><td><code>tpull</code></td><td>pull without surprises; on divergence it explains rebase vs merge and you pick</td></tr>
<tr><td><code>tlog</code></td><td>log time in one line: <code>tlog ABC-123 9-10</code></td></tr>
<tr><td><code>tcheck</code></td><td>see the short days of your week; <code>--fill</code> proposes entries from your commits</td></tr>
<tr><td><code>ticket</code></td><td>turn a short draft file into tickets</td></tr>
<tr><td><code>standup</code></td><td>Yesterday, Today and Blockers, written from your own activity</td></tr>
<tr><td><code>release-notes</code></td><td>the tickets between two tags, grouped and ready to post</td></tr>
<tr><td><code>nudge</code></td><td>one friendly reminder to reviewers who kept you waiting</td></tr>
<tr><td><code>build</code></td><td>build from a clean checkout, upload, announce</td></tr>
<tr><td><code>vpn</code></td><td>check, start and watch your VPN before anything touches the network</td></tr>
</table>

Every command takes `-n` (plan only) and `-h` (help). `justcode` handles setup, health checks and your own commands.

<br>

<a id="-install"></a>

## Install

You need `zsh`, `git`, `curl` and `jq` on macOS or Linux (WSL works too).

**1.** Add the plugin in Claude Code:

```text
/plugin marketplace add yusasarisoy/i-just-want-to-code
/plugin install i-just-want-to-code@i-just-want-to-code
```

**2.** Say *"set up justcode"*. Claude fetches the release pinned to the plugin, checks its sha256, shows you what the installer would do and installs only after your yes.

<details>
<summary>Install the runtime yourself</summary>

<br>

```bash
git clone https://github.com/yusasarisoy/i-just-want-to-code.git
cd i-just-want-to-code
zsh runtime/install.sh -n
zsh runtime/install.sh
```

`-n` lists every file it would copy and link. The full walkthrough without Claude is in the [guide](docs/guide.md).

</details>

<br>

## Quick start

Setup reads your remote, your branch names and your tools, asks a few questions, shows the whole config and writes nothing until you agree. Then it connects your tools one at a time and proves each one with a dry run.

After that, just say what you need:

> *"ship this as a draft, reviewer bob"*<br>
> *"how many hours am I missing this week?"*<br>
> *"fill my missing hours from my commits"*<br>
> *"write my standup, blocker: waiting for the API keys"*<br>
> *"remind reviewers about my waiting PRs"*

Claude shows the plan first and runs it on your yes. If a line starts with `✗`, ask about it: every failure has a fix in [connect.md](plugin/skills/i-just-want-to-code/references/connect.md).

<br>

## Built to be trusted

**Plan first.** Every run can be a dry run, and Claude always shows one before the real thing.<br>
**Tokens stay in your keychain.** Never on a command line, in a log or in the chat.<br>
**Nothing is sent without a yes.** Standups, nudges and release notes wait for you.<br>
**Fails closed.** A wrong account or an unreachable host stops it before anything is written.<br>
**No surprise merges.** Auto-merge waits for checks; justcode never merges by itself.<br>
**Repo config needs your trust**, the way direnv does.

<br>

## Works with

<table>
<tr><td><b>Code</b></td><td>GitHub, GitLab, Bitbucket Cloud (Enterprise and self-hosted too)</td></tr>
<tr><td><b>Tickets</b></td><td>Jira Cloud, Jira Data Center, Linear</td></tr>
<tr><td><b>Time</b></td><td>Tempo Cloud, Tempo DC, Toggl Track, Clockify</td></tr>
<tr><td><b>Builds</b></td><td>TestFlight, Google Play, any command</td></tr>
<tr><td><b>Messages</b></td><td>Slack, Microsoft Teams, any webhook, the clipboard</td></tr>
<tr><td><b>VPN</b></td><td>any client with a CLI or an app</td></tr>
</table>

Yours is missing? A provider is one small file; ask Claude to write it with you.

<br>

## Read more

[Guide](docs/guide.md): setup without Claude, configuration, teams, custom commands, contributing<br>
[Connecting your tools](plugin/skills/i-just-want-to-code/references/connect.md): where each token comes from, what each error means<br>
[Every setting](plugin/skills/i-just-want-to-code/references/config.md)

<br>

---

**Disclaimer.** justcode acts on your real accounts: it can push, merge, change tickets, log time, upload builds and post to your team. It comes **as is, with no warranty**; you are responsible for every run you approve, so read the `-n` output first. justcode is not affiliated with or endorsed by GitHub, GitLab, Atlassian, Linear, Tempo, Toggl, Clockify, Apple, Google, Slack, Microsoft or any other vendor; their names and trademarks belong to their owners. Your use of each service follows its own terms and rate limits. Full text: [DISCLAIMER.md](DISCLAIMER.md).

[MIT License](LICENSE)
