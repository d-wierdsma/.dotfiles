# Spaceship Prompt configuration (~/.config/spaceship.zsh)
# Docs: https://spaceship-prompt.sh/config/prompt/

# ------------------------------------------------------------------------------
# Prompt layout (divider rule + box frame to clearly separate prompt from output)
# ------------------------------------------------------------------------------
SPACESHIP_PROMPT_ADD_NEWLINE=true
SPACESHIP_PROMPT_SEPARATE_LINE=true
SPACESHIP_PROMPT_ASYNC=true

SPACESHIP_PROMPT_ORDER=(
  prompt_rule   # Subtle full-width horizontal divider
  frame_top     # Opening box corner (╭─)
  user          # Username (shown when root or SSH)
  host          # Hostname (shown when SSH)
  dir           # Current directory
  git           # Git branch + dirty/ahead/behind status (async)
  tf_workspace  # Terraform workspace (red badge when *prod*)
  aws_profile   # AWS_PROFILE (green normally, red badge when *prod*)
  # kubectl     # Uncomment to show active k8s context/namespace
  # gcloud      # Uncomment to show active GCP configuration
  venv          # Python virtualenv
  exec_time     # Execution time of long-running commands
  async         # Async loading indicator
  line_sep      # Line break
  frame_bottom  # Closing box corner (╰─)
  jobs          # Background jobs
  exit_code     # Non-zero exit code indicator
  char          # Prompt character (turns red on error)
)

# ------------------------------------------------------------------------------
# Built-in section tweaks
# ------------------------------------------------------------------------------
SPACESHIP_DIR_PREFIX=""
SPACESHIP_DIR_COLOR="39"          # Bright sky blue (distinct from ls cyan)
SPACESHIP_DIR_TRUNC_REPO=false

# Git: branch + uncommitted/unpushed indicators
SPACESHIP_GIT_SHOW=true
SPACESHIP_GIT_ASYNC=true
SPACESHIP_GIT_BRANCH_COLOR="green"
SPACESHIP_GIT_STATUS_COLOR="yellow"
# Default git_status symbols:
#   ? untracked | + staged | ! modified | » renamed | ✘ deleted
#   $ stashed   | = unmerged | ⇡ unpushed/ahead | ⇣ behind | ⇕ diverged

# Prompt character & exit code
SPACESHIP_EXIT_CODE_SHOW=true
SPACESHIP_CHAR_SYMBOL="❯ "
SPACESHIP_CHAR_COLOR_SUCCESS="green"
SPACESHIP_CHAR_COLOR_FAILURE="red"

# Uncomment if you enable kubectl above:
# SPACESHIP_KUBECTL_SHOW=true

# ------------------------------------------------------------------------------
# Visual framing sections (sync, zero external commands)
# ------------------------------------------------------------------------------
SPACESHIP_PROMPT_RULE_ASYNC=false
spaceship_prompt_rule() {
  local width=$(( ${COLUMNS:-80} - 1 ))
  (( width < 1 )) && width=1
  local rule="${(l:$width::─:)}"

  spaceship::section::v4 \
    --color "238" \
    --prefix "" \
    --suffix $'\n' \
    "$rule"
}

SPACESHIP_FRAME_TOP_ASYNC=false
spaceship_frame_top() {
  spaceship::section::v4 \
    --color "244" \
    --prefix "" \
    --suffix " " \
    "╭─"
}

SPACESHIP_FRAME_BOTTOM_ASYNC=false
spaceship_frame_bottom() {
  spaceship::section::v4 \
    --color "244" \
    --prefix "" \
    --suffix " " \
    "╰─"
}

# ------------------------------------------------------------------------------
# Custom section: Terraform workspace (yellow-on-red badge when *prod*)
# ------------------------------------------------------------------------------
SPACESHIP_TF_WORKSPACE_SHOW=true
SPACESHIP_TF_WORKSPACE_ASYNC=false
SPACESHIP_TF_WORKSPACE_PREFIX="via "
SPACESHIP_TF_WORKSPACE_SUFFIX=" "
SPACESHIP_TF_WORKSPACE_SYMBOL="🛠️ "
SPACESHIP_TF_WORKSPACE_COLOR="105"

spaceship_tf_workspace() {
  [[ $SPACESHIP_TF_WORKSPACE_SHOW == false ]] && return

  local tf_env=""
  if [[ -n "$TF_WORKSPACE" ]]; then
    tf_env="$TF_WORKSPACE"
  else
    local tf_file="$(spaceship::upsearch .terraform/environment)"
    [[ -n "$tf_file" && -r "$tf_file" ]] || return
    tf_env="$(<"$tf_file")"
  fi

  # Trim surrounding whitespace/newlines
  tf_env="${tf_env//$'\n'/}"
  tf_env="${tf_env// /}"
  [[ -z "$tf_env" ]] && return

  if [[ "${tf_env:l}" == *prod* ]]; then
    spaceship::section::v4 \
      --color "yellow" \
      --prefix "$SPACESHIP_TF_WORKSPACE_PREFIX" \
      --suffix "$SPACESHIP_TF_WORKSPACE_SUFFIX" \
      "%K{red}%F{yellow} ${SPACESHIP_TF_WORKSPACE_SYMBOL}${tf_env} %f%k"
  else
    spaceship::section::v4 \
      --color "$SPACESHIP_TF_WORKSPACE_COLOR" \
      --prefix "$SPACESHIP_TF_WORKSPACE_PREFIX" \
      --suffix "$SPACESHIP_TF_WORKSPACE_SUFFIX" \
      --symbol "$SPACESHIP_TF_WORKSPACE_SYMBOL" \
      "$tf_env"
  fi
}

# ------------------------------------------------------------------------------
# Custom section: AWS_PROFILE (green normally, yellow-on-red badge when *prod*)
# Ported from your agnoster prompt_aws()
# ------------------------------------------------------------------------------
SPACESHIP_AWS_PROFILE_SHOW=true
SPACESHIP_AWS_PROFILE_ASYNC=false
SPACESHIP_AWS_PROFILE_PREFIX="on "
SPACESHIP_AWS_PROFILE_SUFFIX=" "
SPACESHIP_AWS_PROFILE_SYMBOL="☁️ "
SPACESHIP_AWS_PROFILE_COLOR="green"

spaceship_aws_profile() {
  [[ $SPACESHIP_AWS_PROFILE_SHOW == false || "$SHOW_AWS_PROMPT" == false ]] && return

  local profile="${AWS_PROFILE:-$AWS_VAULT}"
  [[ -z "$profile" ]] && return

  if [[ "${profile:l}" == *prod* ]]; then
    spaceship::section::v4 \
      --color "yellow" \
      --prefix "$SPACESHIP_AWS_PROFILE_PREFIX" \
      --suffix "$SPACESHIP_AWS_PROFILE_SUFFIX" \
      "%K{red}%F{yellow} ${SPACESHIP_AWS_PROFILE_SYMBOL}AWS:${profile} %f%k"
  else
    spaceship::section::v4 \
      --color "$SPACESHIP_AWS_PROFILE_COLOR" \
      --prefix "$SPACESHIP_AWS_PROFILE_PREFIX" \
      --suffix "$SPACESHIP_AWS_PROFILE_SUFFIX" \
      --symbol "$SPACESHIP_AWS_PROFILE_SYMBOL" \
      "AWS:$profile"
  fi
}
