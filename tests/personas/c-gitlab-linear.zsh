#!/usr/bin/env zsh
# Persona C: self-hosted GitLab, Linear, Toggl, a deploy command, no VPN, clipboard.
source ${0:A:h}/../lib/env.zsh
p_init
p_repo https://git.example.com/alice/myapp.git alice/eng-42-login
p_secret justcode-code-token fake-secret-gl-c
p_secret justcode-tracker-token fake-secret-linear-c
p_secret justcode-time-token "fake-secret-toggl-c:api_token"
p_config "CODE_PROVIDER=gitlab
CODE_API_URL=$MOCK/gitlab/api/v4
CODE_USER=alice
DEFAULT_REVIEWERS=(bob)
CI_NUDGE_JOB=nudge
TRACKER_PROVIDER=linear
TRACKER_URL=$MOCK/linear
TICKET_PROJECT=ENG
STATUS_ON_SHIP='In Review'
TIME_PROVIDER=toggl
TIME_URL=$MOCK/toggl/api/v9
TIME_WORKSPACE=1
DEPLOY_PROVIDER=command
DEPLOY_COMMAND='print building \$JUSTCODE_VERSION'
BUILD_OUTPUT_DIR=$T/builds
SHIP_POST_TO=clipboard"

print "ship"
p_mark; p_run ship -n -a -l 1h
t_eq "ship -n exits 0" $RC 0
t_eq "ship -n sends no writes and no GraphQL mutation" "$(p_writes)" ""
t_has "lowercase branch key is found" "$OUT" "move ENG-42: 'In Progress' -> 'In Review'"
t_has "plans the CI nudge" "$OUT" "[dry-run] play then cancel manual job 'nudge'"
p_mark; p_run ship -a
t_eq "real ship exits 0" $RC 0
t_eq "real ship writes" "$(p_writes)" "POST /gitlab/api/v4/projects/alice%2Fmyapp/merge_requests
PUT /gitlab/api/v4/projects/alice%2Fmyapp/merge_requests/7
POST /gitlab/api/v4/projects/alice%2Fmyapp/jobs/21/play
POST /gitlab/api/v4/projects/alice%2Fmyapp/jobs/21/cancel
PUT /gitlab/api/v4/projects/alice%2Fmyapp/merge_requests/7/merge
POST /linear/graphql"
p_fail preparing-briefly
p_mark; p_run ship -a
t_has "new MR still preparing: auto-merge enabled after a re-read" "$OUT" "✓ auto-merge enabled"
t_has "new MR still preparing: merge-when-pipeline-succeeds sent" "$(p_writes)" "merge_requests/7/merge"
p_fail ''

print "tlog, tcheck, ticket, build"
p_mark; p_run tlog -n ENG-42 14-15
t_eq "tlog -n exits 0" $RC 0
t_eq "tlog -n sends no writes" "$(p_writes)" ""
p_run tcheck -w 1
t_has "tcheck covers last week" "$OUT" "Mon"
print -r -- $'Dark mode\nSupport the system setting.' >$T/d.txt
p_mark; p_run ticket -n -t Bug $T/d.txt
t_eq "linear ticket -n exits 0" $RC 0
t_eq "linear ticket -n sends no mutation" "$(p_writes)" ""
t_has "linear ticket -n plans the create" "$OUT" "[dry-run] create in ENG: \"Dark mode\""
p_fail search-fails
p_mark; p_run ticket -t Bug $T/d.txt
t_eq "linear search failure stops" $RC 1
t_eq "linear search failure creates nothing" "$(p_writes)" ""
p_fail ''
p_run build -n qa 1.2.3 7
t_has "build -n plans the deploy command" "$OUT" "JUSTCODE_VERSION=1.2.3"
p_run justcode doctor
t_has "doctor checks gitlab" "$OUT" "gitlab: token belongs to alice"
t_has "doctor checks linear" "$OUT" "linear: signed in as alice@example.com"
p_run justcode config
t_has "config shows the provider" "$OUT" "TRACKER_PROVIDER             linear"

t_lacks "no secret value in any curl argv" "$(<$SHIM_STATE/curl.argv)" fake-secret
print "nudge"
p_mark; p_run nudge -n
t_eq "nudge -n exits 0" $RC 0
t_eq "nudge -n sends no writes" "$(p_writes)" ""
t_has "gitlab: drafts skipped" "$OUT" "(1 draft skipped)"
t_has "gitlab: the unreviewed reviewer" "$OUT" "reviewers bob"
t_lacks "gitlab: a reviewer who reviewed is not nudged" "$OUT" "@carol"
p_fail no-reviewers-api
p_run nudge -n
t_eq "gitlab without the reviewers API: exit 0" $RC 0
t_has "gitlab without the reviewers API: a skip" "$OUT" "• pending reviewers not supported by gitlab"
p_fail ''

print "gitlab reviewers and assignees"
p_mark; p_run ship -r '01234567,3,@dave,nobody,999' -u alice,ghost
put=$(grep '^PUT /gitlab/api/v4/projects/alice%2Fmyapp/merge_requests/7 ' $SHIM_STATE/requests.log)
t_has "an employee-number username becomes its user id" "$put" '{"reviewer_ids":[53,3,4]}'
t_has "the assignee is sent by user id" "$put" '{"assignee_ids":[1]}'
t_has "an unknown username is a skip" "$OUT" "• gitlab: no user 'nobody'"
t_has "an unknown numeric id is a skip" "$OUT" "• gitlab: no user '999'"
t_has "only the reviewers added are reported" "$OUT" "✓ reviewers: 01234567, 3, @dave"
t_has "only the assignees added are reported" "$OUT" "✓ assignees: alice"
t_has "an unknown assignee is a skip" "$OUT" "• gitlab: no user 'ghost'"
p_run env JUSTCODE_SET='DEFAULT_ASSIGNEES=alice' ship -n
t_has "DEFAULT_ASSIGNEES is planned in a dry run" "$OUT" "[dry-run] assign: alice"
p_fail has-people
p_mark; p_run ship -r 01234567 -u alice
t_has "the reviewers already on the MR are sent again" "$(grep '^PUT /gitlab/api/v4/projects/alice%2Fmyapp/merge_requests/7 ' $SHIM_STATE/requests.log | tail -1)" '{"reviewer_ids":[2,53]}'
t_lacks "an assignee already on the MR is not sent again" "$(tail -n +$(( P_MARK + 1 )) $SHIM_STATE/requests.log)" "assignee_ids"
p_fail 500@/users
p_mark; p_run ship -r bob
t_has "a failing user lookup is a failure, not a skip" "$OUT" "✗ reviewers failed"
p_fail ''

print "toggl without TIME_WORKSPACE"
p_mark; p_run env JUSTCODE_SET='TIME_WORKSPACE=' tlog ENG-42 14-15
t_eq "empty TIME_WORKSPACE: tlog exits 0" $RC 0
t_has "the default workspace is used" "$(p_writes)" "POST /toggl/api/v9/workspaces/1/time_entries"
p_run env JUSTCODE_SET='TIME_WORKSPACE=' justcode doctor
t_has "doctor names the workspace it read" "$OUT" "toggl: workspace 1 (your default)"

print "clockify by tag name, workspace read from the token"
clockify() {
  p_config "CODE_PROVIDER=gitlab
CODE_API_URL=$MOCK/gitlab/api/v4
CODE_USER=alice
TRACKER_PROVIDER=linear
TRACKER_URL=$MOCK/linear
TICKET_PROJECT=ENG
TIME_PROVIDER=clockify
TIME_URL=$MOCK/clockify/api/v1
typeset -A TIME_TYPES=( code '$1' meeting f6e5d4c3b2a1f6e5d4c3b2a1 )"
}
clockify development
p_mark; p_run tlog -t code ENG-42 14-15
t_eq "clockify tag name: tlog exits 0" $RC 0
t_has "the active workspace is used" "$(p_writes)" "POST /clockify/api/v1/workspaces/ws-1/time-entries"
t_has "a tag name becomes its id, case ignored" "$(grep '^POST /clockify/api/v1/workspaces/ws-1/time-entries ' $SHIM_STATE/requests.log)" '"tagIds":["a1b2c3d4e5f6a1b2c3d4e5f6"]'
clockify 'Code review'
p_mark; p_run tlog -t code ENG-42 15-16
t_eq "unknown clockify tag: tlog stops" $RC 1
t_has "unknown clockify tag: clear message" "$OUT" "no Clockify tag 'Code review' in workspace ws-1 (TIME_TYPES[code])"
t_lacks "unknown clockify tag: nothing logged" "$(p_writes)" "time-entries"

t_done
