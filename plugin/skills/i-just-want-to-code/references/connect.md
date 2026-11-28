# Connecting your tools

One section per service: where to create the credential, what it needs, which keys to set, how to store it and how to check it. Then a table of every failure line justcode prints and what to do about it.

Every credential goes into the OS keychain under an entry name (`CODE_TOKEN_SECRET`, `TRACKER_TOKEN_SECRET`, ...). `justcode doctor` prints the exact store command for your OS when an entry is missing; run it and paste the value when the keychain asks. justcode and Claude never see the value. Menus move between releases: when a step does not match what you see, search the service's settings for the quoted name.

The check for every service is the same: `justcode doctor` (one `✓` or `✗` line per service), then the command you use with `-n`.

## Code hosts

### `github`
1. GitHub, your avatar, Settings, Developer settings, Personal access tokens, **Fine-grained tokens**, Generate new token.
2. Resource owner: the user or organisation that owns the repository; Repository access: only the repositories you ship from.
3. Repository permissions: **Pull requests: Read and write**, **Contents: Read** (Metadata: Read is added for you). For `SHIP_LABELS`, also **Issues: Read and write**.
4. An organisation with SAML SSO: after creating it, use Configure SSO on the token and authorise the organisation. An organisation that approves tokens: wait for the approval.
5. Keys: `CODE_PROVIDER=github`, `CODE_USER=<your login>`; GitHub Enterprise also `CODE_API_URL=https://<host>/api/v3`. Reviewers are logins or `org/team`; `DEFAULT_ASSIGNEES=(<your login>)` assigns your pull requests to you.
6. Store it under `CODE_TOKEN_SECRET` (default `justcode-code-token`).

Already signed in with the GitHub CLI (`gh auth status`)? `CODE_TOKEN_SECRET=gh` uses that login and needs no token. A classic token with the `repo` scope also works.

Check: `✓ github: token belongs to <login>` and `✓ github: repository <owner>/<name>`. Auto-merge also needs Settings, General, "Allow auto-merge" in the repository.

### `gitlab`
1. GitLab (gitlab.com or your own instance), your avatar, Edit profile, **Access tokens** (Personal access tokens), Add new token.
2. Scope: **`api`**. `read_api` is not enough, ship writes merge requests. Set an expiry date you will remember.
3. Use a **personal** token. A project or group access token belongs to a bot user, so `CODE_USER` would have to be that bot's name.
4. Keys: `CODE_PROVIDER=gitlab`, `CODE_USER=<your username>` (the `@name` on your profile, without `@`; at some companies an employee number such as `00730454`). `DEFAULT_REVIEWERS` and `DEFAULT_ASSIGNEES` take usernames the same way (`DEFAULT_ASSIGNEES=(00730454)` assigns your merge requests to you). A self-hosted GitLab is found from the remote; set `CODE_API_URL=https://<host>/api/v4` only when the API lives elsewhere.
5. Store it under `CODE_TOKEN_SECRET`.

Check: `✓ gitlab: token belongs to <username>` and `✓ gitlab: project <group>/<name>`. Behind a VPN: list the host in `VPN_HOSTS` (network.md).

### `bitbucket`
1. Bitbucket Cloud, settings (cog), Atlassian account settings, Security, **Create API token with scopes**, app Bitbucket.
2. Scopes: read user, read workspace, read and write repositories, read and write pull requests (in the token screen: `read:user:bitbucket`, `read:workspace:bitbucket`, `read:repository:bitbucket`, `read:pullrequest:bitbucket`, `write:pullrequest:bitbucket`). Reading the workspace lets justcode find reviewers by name.
3. The secret value is **`<your Atlassian email>:<token>`**, both parts with the colon. An older `username:app-password` value keeps working while Bitbucket still accepts it.
4. Keys: `CODE_PROVIDER=bitbucket`, `CODE_USER=<your Bitbucket username>`; reviewers in `DEFAULT_REVIEWERS` are written as their nickname or display name (`DEFAULT_REVIEWERS=(bob 'Carol Smith')`). Bitbucket pull requests have no assignee.

Check: `✓ bitbucket: token belongs to <username>`.

## Trackers

### `jira-cloud`
1. Atlassian account (id.atlassian.com), Security, **Create and manage API tokens**, **Create API token** (the plain one, not "with scopes": a scoped token works only through Atlassian's API gateway, not at your site URL).
2. Keys: `TRACKER_PROVIDER=jira-cloud`, `TRACKER_URL=https://<site>.atlassian.net`, `TRACKER_USER=<the email of that Atlassian account>`, `TICKET_PROJECT=<key>` (`ABC`). Sprints and estimates: `TICKET_BOARD=<board id>` (the number in the board's URL).
3. Store the token under `TRACKER_TOKEN_SECRET`.

Check: `✓ jira-cloud: signed in as <email>` and `✓ jira-cloud: project <key>`.

### `jira-dc`
1. Jira, your avatar, Profile, **Personal Access Tokens**, Create token (Jira 8.14 or newer).
2. Keys: `TRACKER_PROVIDER=jira-dc`, `TRACKER_URL=https://jira.example.com` (your Jira's address), no `TRACKER_USER`. Usually behind a VPN: add the host to `VPN_HOSTS`.
3. Store it under `TRACKER_TOKEN_SECRET`.

### `linear`
1. Linear, Settings, **Security and access**, Personal API keys, New key; give it read and write access.
2. Keys: `TRACKER_PROVIDER=linear`, `TICKET_PROJECT=<team key>` (`ENG`). `TRACKER_URL` can stay empty.
3. Store it under `TRACKER_TOKEN_SECRET`.

## Time trackers

### `tempo-cloud`
1. Jira, Apps, Tempo, Settings, **API integration**, New token; allow viewing and managing worklogs.
2. Keys: `TIME_PROVIDER=tempo-cloud`. Jira Cloud must be the tracker too (worklogs need the issue id), and justcode reads your account ID from it, so `TIME_USER` stays empty. To log for another account, set `TIME_USER` to its account ID (the last part of its Jira profile address, `.../people/<account id>`).
4. Store it under `TIME_TOKEN_SECRET`.

Check: `✓ tempo-cloud: account ID <id> (from Jira)` and `✓ tempo-cloud: worklogs readable`.

### `tempo-dc`
1. The same Jira personal access token as `jira-dc` works; a separate one is fine too.
2. Keys: `TIME_PROVIDER=tempo-dc`; `TIME_URL` defaults to `TRACKER_URL`. justcode reads your worker key (`JIRAUSER...`) from the token, so `TIME_USER` stays empty unless you log for another worker.

### `toggl`
1. Toggl Track, Profile settings, **API Token** at the bottom of the page.
2. The secret value is **`<token>:api_token`** (literally the word `api_token` after the colon).
3. Keys: `TIME_PROVIDER=toggl`. `TIME_WORKSPACE` stays empty for your default workspace; for another one, the number in the address of its settings.

### `clockify`
1. Clockify, Profile settings (Preferences), **Advanced**, Manage API keys, Generate new.
2. Keys: `TIME_PROVIDER=clockify`; `TIME_WORKSPACE` and `TIME_USER` stay empty for your active workspace and yourself. `TIME_TYPES` takes tag names as you see them (`typeset -A TIME_TYPES=(code Development meeting Meeting)`).

## Message targets

### `slack`
1. Open api.slack.com/apps, **Create New App**, From scratch, pick the workspace.
2. Features, **Incoming Webhooks**, turn them on, **Add New Webhook to Workspace**, choose the channel, Allow.
3. Copy the webhook URL (`https://hooks.slack.com/services/...`). The URL is the secret: store it under `SLACK_WEBHOOK_SECRET` (default `justcode-slack-webhook`).
4. Set `<CMD>_POST_TO=slack` for the commands that should post (`SHIP_POST_TO`, `STANDUP_POST_TO`, ...). One webhook posts to one channel. A workspace that limits apps may need an admin to approve yours.

Check: `print -r -- "justcode test" | justcode-post slack` posts one real message (do it only when you want that message in the channel).

Mentions: a webhook cannot look people up, so `@bob` arrives as plain text and notifies nobody. For `nudge` to notify, map each reviewer to their Slack member ID: in Slack, their profile, More (`⋮`), **Copy member ID** (`U0123ABC`), then `typeset -A NUDGE_MENTIONS=(bob '<@U0123ABC>')`.

### `teams`
1. In the channel: More options (`...`), **Workflows**, the template "Post to a channel when a webhook request is received", finish the steps, copy the URL it shows.
2. Store that URL under `TEAMS_WEBHOOK_SECRET` and set `TEAMS_PAYLOAD=adaptive-card` (Workflows expect a card). An older Office 365 incoming webhook URL takes `TEAMS_PAYLOAD=text`.
3. Mentions: a Teams webhook posts names as plain text and notifies nobody; a nudge there reaches people only by being read in the channel.

### `webhook`
Any URL that takes a JSON POST (`{"text": ..., "html": ...}`): Discord, Mattermost, Google Chat or your own service. Store the full URL, token included, under `WEBHOOK_SECRET`.

### `clipboard`
Nothing to set up. Linux needs `wl-copy` or `xclip` installed.

## Build and distribution

### `play`
1. Google Cloud console: a service account with a JSON key.
2. Play Console, Users and permissions, invite the service account's email with release rights for the app.
3. Store the whole JSON file content under `PLAY_JSON_KEY_SECRET`; install fastlane for the upload.

### `testflight`
Nothing to store when Xcode is signed in to your Apple account. For an App Store Connect API key, set `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_PATH` (distribution.md).

## When something fails

Find the line justcode printed, then do what the right column says. After a fix, run `justcode doctor` again, then the command with `-n`.

| you see | it means | do this |
|---|---|---|
| `secret <name> missing; store it with: ...` | the keychain has no entry with that name | create the credential (section above) and run the printed command |
| `HTTP 401 ... the token was rejected` | wrong, expired or revoked token; for Jira Cloud also a `TRACKER_USER` that is not the token's email, or a scoped token | create a new token, store it again under the same name; check `TRACKER_USER` |
| `HTTP 403 ... lacks a permission` | the token is valid but misses a scope, the repository or project, or an SSO authorisation | compare with the permissions listed above; GitLab needs `api`; GitHub: repository selected, SSO authorised |
| `HTTP 404` on a repository or project | wrong `CODE_REPO`, `TICKET_PROJECT` or API URL, or a private repository the token cannot see (GitHub answers 404 then) | `justcode config` shows what was used; fix the key or the token's repository access |
| `token belongs to 'x', CODE_USER is 'y'` | the token is someone else's, or `CODE_USER` has a typo | set `CODE_USER=x`, or store your own token |
| `<host> not reachable` / `curl exit 6` / `curl exit 7` | DNS or network: VPN off, wrong URL, proxy | `vpn up` (network.md), check the URL in `justcode config` |
| `curl exit 28, timeout` | the host is too slow or a firewall drops the request | retry; raise `NETWORK_WAIT_SECS`; check VPN |
| `curl exit 60` | your company replaces TLS certificates and curl does not trust its CA | add the company CA to the system trust store (ask IT) |
| `message to slack failed` and `slack: HTTP 404` or `403` | the webhook was removed, or its app was uninstalled | create a new webhook (section above) and store the new URL |
| `message to teams failed` and `HTTP 400` | payload does not match the URL type | Workflows URL: `TEAMS_PAYLOAD=adaptive-card`; old connector URL: `text` |
| `unknown <layer> provider '<name>'` | a typo in `*_PROVIDER` | use a name from this file (`tempo-cloud`, not `tempo`) |
| `• auto-merge not enabled` | GitHub: the PR can merge now, or the repository does not allow auto-merge | enable "Allow auto-merge", or merge by hand |
| `git push rejected: ... has commits you do not have` | someone (or you, from another machine) pushed to this branch | `tpull`, choose rebase or merge, then `ship` again |
| `nothing to ship: ... has no commits` | the branch has no commits beyond its target | commit your work, then `ship` again |
| `• N uncommitted or untracked file(s) stay local` | those changes are not in any commit, so the pull request will not have them | commit them if they belong in it; otherwise ignore the line |
| `• ... not supported by <provider>` | the service cannot do that step (Bitbucket labels, GitLab before 15.9 reviewers) | nothing to fix; the rest of the command still ran |

Still stuck: run the command again with `-n` and share its output with Claude; it names no secret values, so it is safe to paste.
