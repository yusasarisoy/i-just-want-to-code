# Time provider: Clockify (API v1). Auth: X-Api-Key header.
# TIME_WORKSPACE is the workspace id (empty = your active workspace), TIME_USER
# the user id (empty = token owner). Entries are stored in UTC; the description
# is "<KEY> <comment>"; TIME_TYPES values are tag names or tag ids.

_ck() { local m=$1 p=$2; shift 2; df_http "$TIME_TOKEN_SECRET" header:X-Api-Key $m "${${TIME_URL:-https://api.clockify.me/api/v1}%/}$p" "$@" }
_ck_json() { _ck $1 $2 -H 'Content-Type: application/json' --data-binary "$3" }

# _ck_prep: fills an empty TIME_WORKSPACE with the active workspace and turns
# tag names in TIME_TYPES into the tag ids Clockify stores (once per process).
typeset -gi _CK_READY=0
_ck_prep() {
  (( _CK_READY )) && return 0
  if [[ -z $TIME_WORKSPACE ]]; then
    _ck GET /user || return 1
    TIME_WORKSPACE=$(jq -r '.activeWorkspace // .defaultWorkspace // empty' <<<$DF_HTTP_BODY)
    [[ -n $TIME_WORKSPACE ]] || { df_err "Clockify did not say your workspace; set TIME_WORKSPACE"; return 1 }
  fi
  local k v id tags=''
  for k v in ${(kv)TIME_TYPES}; do
    [[ -z $v || $v == [0-9a-f](#c24) ]] && continue
    if [[ -z $tags ]]; then _ck GET "/workspaces/$TIME_WORKSPACE/tags?page-size=500" || return 1; tags=$DF_HTTP_BODY; fi
    id=$(jq -r --arg n "${v:l}" 'first(.[] | select((.name | ascii_downcase) == $n) | .id) // empty' <<<$tags)
    [[ -n $id ]] || { df_err "no Clockify tag '$v' in workspace $TIME_WORKSPACE (TIME_TYPES[$k])"; return 1 }
    TIME_TYPES[$k]=$id
  done
  _CK_READY=1
}
_ck_uid() {
  [[ -n $TIME_USER ]] && { print -r -- $TIME_USER; return }
  _ck GET /user || return 1
  jq -r .id <<<$DF_HTTP_BODY
}

_ck_range() {
  local uid from=$(df_iso_utc $(df_epoch $1)) to=$(df_iso_utc $(df_epoch $(df_add_days $2 1)))
  _ck_prep || return 1
  uid=$(_ck_uid) || return 1
  _ck GET "/workspaces/$TIME_WORKSPACE/user/$uid/time-entries?start=$(df_urlencode $from)&end=$(df_urlencode $to)&page-size=500" || return 1
  jq -c --argjson types "$(df_time_types_json)" --arg re "^${TICKET_KEY_REGEX}" '[.[] | select(.timeInterval.end != null) |
      (.timeInterval.start | sub("\\.[0-9]+"; "") | fromdateiso8601) as $s |
      (.timeInterval.end | sub("\\.[0-9]+"; "") | fromdateiso8601) as $e |
      ((.description // "") | capture("^(?<k>\\S+)\\s*(?<c>.*)$") // {k:"", c:""}) as $d |
      {id, key:(if ($d.k | test($re; "i")) then ($d.k|ascii_upcase) else "" end),
       comment:(if ($d.k | test($re; "i")) then $d.c else (.description // "") end),
       day:($s | strflocaltime("%Y-%m-%d")), start:($s | strflocaltime("%H:%M")), secs:($e - $s),
       type:((.tagIds // [])[0] as $v | ($types | to_entries | map(select(.value == $v and $v != null)) | .[0].key) // $v // "")}]' <<<$DF_HTTP_BODY
}

_ck_body() {
  local key=$1 day=$2 start=$3 secs=$4 type=$5 comment=$6 tag=$(df_time_type_value $5) e
  e=$(df_epoch $day $start)
  jq -nc --arg d "$key $comment" --arg s "$(df_iso_utc $e)" --arg en "$(df_iso_utc $(( e + secs )))" --arg tag "$tag" \
    '{description:$d, start:$s, end:$en, tagIds:(if $tag != "" then [$tag] else [] end)}'
}

time_list() { _ck_range $1 $1 }
time_create() { _ck_prep && _ck_json POST "/workspaces/$TIME_WORKSPACE/time-entries" "$(_ck_body "$@")" && jq -r .id <<<$DF_HTTP_BODY }
time_update() { local id=$1; shift; _ck_prep && _ck_json PUT "/workspaces/$TIME_WORKSPACE/time-entries/$id" "$(_ck_body "$@")" }
time_day_total() { time_list $1 | df_sum_secs }
time_week_totals() { _ck_range $1 $2 | df_group_days }

time_doctor() {
  local given=$TIME_WORKSPACE
  _ck_prep || { df_fail "clockify: $(df_last_error)"; return 1 }
  [[ -z $given ]] && df_ok "clockify: workspace $TIME_WORKSPACE (your active one)"
  _ck GET /user && df_ok "clockify: signed in as $(jq -r .email <<<$DF_HTTP_BODY)" || { df_fail "clockify: $DF_HTTP_ERR"; return 1 }
}
