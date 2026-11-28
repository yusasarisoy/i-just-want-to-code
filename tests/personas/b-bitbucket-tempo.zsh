#!/usr/bin/env zsh
# Persona B: Bitbucket Cloud, Jira Cloud, Tempo Cloud, Google Play, a VPN
# command preset, Teams messages.
source ${0:A:h}/../lib/env.zsh
p_init
p_repo https://bitbucket.org/alice/myapp.git feature/ABC-123-login
p_secret justcode-code-token "alice:fake-secret-bb"
p_secret justcode-tracker-token fake-secret-jira-b
p_secret justcode-time-token fake-secret-tempo-b
p_secret justcode-play-json-key fake-secret-play-b
p_secret justcode-teams-webhook "$MOCK/hooks/teams?sig=fake-secret-teams-b"
p_config "CODE_PROVIDER=bitbucket
CODE_API_URL=$MOCK/bitbucket/2.0
CODE_USER=alice
DEFAULT_REVIEWERS=(bob)
TRACKER_PROVIDER=jira-cloud
TRACKER_URL=$MOCK/jira-cloud
TRACKER_USER=alice@example.com
TICKET_PROJECT=ABC
TIME_PROVIDER=tempo-cloud
TIME_URL=$MOCK/tempo
TIME_USER=acc-alice
TIME_TYPE_ATTRIBUTE=_Activity_
typeset -A TIME_TYPES=( code Development meeting Meeting )
DEPLOY_PROVIDER=play
GRADLE_TASK_PATTERN=':app:bundle{Env}Release'
PLAY_PACKAGE=com.example.myapp
BUILD_OUTPUT_DIR=$T/builds
VPN_PROVIDER=command
VPN_STATUS_CMD='fakevpn status'
VPN_UP_CMD='fakevpn up'
VPN_DOWN_CMD='fakevpn down'
SHIP_POST_TO=teams
TEAMS_PAYLOAD=adaptive-card"
today=$(zsh -c 'zmodload zsh/datetime; strftime %Y-%m-%d $EPOCHSECONDS')

print "ship"
p_mark; p_run ship -n -a -l 10-11
t_eq "ship -n exits 0" $RC 0
t_eq "ship -n sends no writes" "$(p_writes)" ""
t_has "plans the time log" "$OUT" "[dry-run] log 1h on ABC-123, $today 10:00 (code)"
t_has "auto-merge unsupported is a skip" "$OUT" "[dry-run] enable auto-merge"
p_run ship -n -l 9-10
t_has "duplicate worklog is skipped" "$OUT" "• time: 1h on ABC-123 at 09:00 already logged"
p_run ship -n -l 1h
t_has "a duration starts after the day's last entry" "$OUT" "$today 10:00"
p_mark; p_run ship -l 1h
t_has "first ship -l 1h logs at 10:00" "$OUT" "✓ time: 1h on ABC-123, $today 10:00"
p_fail logged-10
p_mark; p_run ship -l 1h
t_eq "ship -l 1h re-run exits 0" $RC 0
t_has "ship -l 1h re-run finds its own entry" "$OUT" "• time: 1h on ABC-123 at 10:00 already logged"
t_lacks "ship -l 1h re-run logs nothing" "$(p_writes)" "/worklogs"
git commit -q --allow-empty -m "More work"
p_run ship -n -l 1h
t_has "ship -l 1h after a new commit is new work" "$OUT" "[dry-run] log 1h on ABC-123, $today 11:00"
p_fail ''
p_fail 500@/worklogs/user
p_mark; p_run ship -l 10-11
t_eq "time list fails: exit 1" $RC 1
t_has "time list fails: clear message" "$OUT" "cannot read $today's worklogs; nothing logged"
t_lacks "time list fails: nothing logged" "$(p_writes)" "/worklogs"
t_has "a failed step holds back the message" "$OUT" "• message not sent: a step failed"
p_fail ''

print "bitbucket reviewers and assignees"
p_mark; p_run ship -r 'bob,Carol White,nobody,557058:erin' -u alice
put=$(grep '^PUT /bitbucket/2.0/repositories/alice/myapp/pullrequests/7 ' $SHIM_STATE/requests.log | tail -1)
t_has "a nickname becomes its account id" "$put" '"account_id":"557058:bob"'
t_has "a display name on the second page of members is found" "$put" '"account_id":"557058:carol"'
t_has "an account id is sent as it is" "$put" '"account_id":"557058:erin"'
t_has "an unknown name is a skip" "$OUT" "• bitbucket: no member 'nobody' in the workspace"
t_has "only the people added are reported" "$OUT" "✓ reviewers: bob, Carol White, 557058:erin"
t_has "bitbucket has no assignees" "$OUT" "• assignees not supported by bitbucket"
p_fail has-people
p_mark; p_run ship -r Carol
put=$(grep '^PUT /bitbucket/2.0/repositories/alice/myapp/pullrequests/7 ' $SHIM_STATE/requests.log | tail -1)
t_has "the reviewer already on the PR is sent again" "$put" '"reviewers":[{"account_id":"557058:bob"},{"account_id":"557058:carol"}]'
p_fail ''
p_mark; p_run ship -r nobody
t_lacks "only unknown names: no update sent" "$(p_writes)" "pullrequests/7"
t_lacks "only unknown names: no ✓ line" "$OUT" "✓ reviewers"

print "tempo cloud without TIME_USER"
p_mark; p_run env JUSTCODE_SET='TIME_USER=' ship -n -l 10-11
t_eq "empty TIME_USER: ship -n exits 0" $RC 0
t_has "empty TIME_USER is read from Jira" "$(<$SHIM_STATE/requests.log)" "GET /jira-cloud/rest/api/3/myself"
t_has "the account ID from Jira is used for the worklogs" "$(<$SHIM_STATE/requests.log)" "/tempo/4/worklogs/user/acc-alice"
p_run env JUSTCODE_SET='TIME_USER=' justcode doctor
t_has "doctor names the account ID it read" "$OUT" "tempo-cloud: account ID acc-alice (from Jira)"

print "tlog and tcheck"
p_mark; p_run tlog -n ABC-123 10-11
t_eq "tlog -n exits 0" $RC 0
t_eq "tlog -n sends no writes" "$(p_writes)" ""
p_run tlog -n ABC-123 9-10
t_has "tlog duplicate skipped" "$OUT" "already logged"
p_mark; p_run tlog ABC-123 10-11 2026-11-31
t_eq "tlog impossible date stops" $RC 1
t_has "tlog impossible date: clear message" "$OUT" "bad day '2026-11-31'"
t_eq "tlog impossible date logs nothing" "$(p_writes)" ""
p_run tlog -n ABC-123 10-11 2.5x review
t_has "tlog comment starting with a number stays a comment" "$OUT" "[dry-run] log"
p_run tlog -n -e 9 ABC-123 11-12
t_has "tlog -e plans the move" "$OUT" "[dry-run] move ABC-123 $today 09:00 -> 11:00"
p_run tlog -n -e 14 ABC-123 15-16
t_eq "tlog -e without a match stops" $RC 1
p_mark; p_run tcheck
t_has "tcheck prints a total" "$OUT" "total:"
t_eq "tcheck sends no writes" "$(p_writes)" ""

print "ticket, build, doctor, config"
print -r -- $'Offline banner\nShow a banner when offline.' >$T/d.txt
p_mark; p_run ticket -n -t Task $T/d.txt
t_eq "ticket -n exits 0" $RC 0
t_eq "ticket -n sends no writes" "$(p_writes)" ""
p_run build -n beta 1.2.3 7
t_has "build -n plans the Play upload" "$OUT" "fastlane supply"
t_has "build -n plans the Gradle task" "$OUT" ":app:bundleBetaRelease -Pjustcode.versionName=1.2.3 -Pjustcode.versionCode=7"
t_lacks "build -n ran no Gradle" "$(<$SHIM_STATE/calls.log)" "gradle "
p_run justcode doctor
t_has "doctor checks the VPN preset" "$OUT" "vpn: connect command set"
t_has "doctor checks Tempo" "$OUT" "tempo-cloud: worklogs readable"
p_run justcode config
t_has "config shows the map" "$OUT" "TIME_TYPES                   ( code Development meeting Meeting )"

t_lacks "no secret value in any curl argv" "$(<$SHIM_STATE/curl.argv)" fake-secret
print "nudge"
p_mark; p_run nudge -n
t_eq "nudge -n exits 0" $RC 0
t_eq "nudge -n sends no writes" "$(p_writes)" ""
t_has "bitbucket: the reviewer who has not approved" "$OUT" "reviewers bob"
t_lacks "bitbucket: an approved reviewer is not nudged" "$OUT" "@carol"
t_lacks "bitbucket: a participant is not a reviewer" "$OUT" "@dave"

t_done
