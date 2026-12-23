#!/usr/bin/env bash
export PATH="$APP_ROOT/vendor/bin:$PATH"
if [ -n "${DEBUG_SCRIPT:-}" ]; then
  set -x
fi
set -eu -o pipefail
cd $APP_ROOT

LOG_FILE="logs/init-$(date +%F-%T).log"
exec > >(tee $LOG_FILE) 2>&1

TIMEFORMAT=%lR
# For faster performance, don't install dev dependencies.
export COMPOSER_NO_DEV=1

#== Remove root-owned files.
echo
echo Remove root-owned files.
time sudo rm -rf lost+found

#== Composer install.
echo
if [ -f composer.json ]; then
  if composer show cweagans/composer-patches ^2 &> /dev/null; then
    echo 'Update patches.lock.json.'
    time composer prl
    echo
  fi
else
  echo 'Generate composer.json.'
  time source .devpanel/composer_setup.sh
  echo
fi
time composer -n install --no-progress
# Report security advisories without stopping the start.
# Abandoned packages are ignored, as in the keep-updated skill's check.
if ! composer -n audit --locked --abandoned=ignore; then
  echo 'WARNING: composer audit reported security advisories; run composer audit'
fi

#== Create the private files directory.
if [ ! -d private ]; then
  echo
  echo 'Create the private files directory.'
  time mkdir -m 2775 private
fi

#== Create this site's own hash salt, once; settings.devpanel.php reads it.
HASH_SALT_FILE="$APP_ROOT/private/hash_salt.txt"
if [ ! -f "$HASH_SALT_FILE" ]; then
  echo
  echo 'Create the hash salt.'
  (umask 077 && head -c 48 /dev/urandom | base64 -w 0 > "$HASH_SALT_FILE")
fi

#== Create the config sync directory.
if [ ! -d config/sync ]; then
  echo
  echo 'Create the config sync directory.'
  time mkdir -pm 2775 config/sync
fi

#== Install Drupal.
echo
if [ -z "$(drush status --field=db-status)" ]; then
  echo 'Install Drupal.'
  SI_ARGS=()
  if [ -f config/sync/core.extension.yml ]; then
    SI_ARGS=(--existing-config)
  fi
  # Outside the Drupal Forge dev container (including DDEV), fail immediately on the first install error.
  if [ -z "${DRUPALFORGE_DEVCONTAINER:-}" ]; then
    time drush -n si "${SI_ARGS[@]}"
  else
    until time drush -n si "${SI_ARGS[@]}"; do
      :
    done
  fi
  # Only on install, so a Home link the person deletes stays deleted.
  echo
  echo 'Apply the main-menu recipe.'
  time drush recipe ../recipes/main-menu
elif [ "$(drush state:get install_task 2>/dev/null)" != 'done' ]; then
  # A failed install can leave tables behind, and drush still reports a
  # successful bootstrap; the installer sets install_task to done only at the end.
  echo 'ERROR: the database has tables but the Drupal install did not finish. Recover with: ddev drush sql:drop -y && ddev restart'
  exit 1
else
  echo 'Update database.'
  time drush -n updb
fi

#== Create the OAuth signing keys and the nextjs client.
# generate-keys deletes existing keys in its folder, so run it only when they are absent.
OAUTH_KEY_DIR="$APP_ROOT/private/oauth"
if [ ! -f "$OAUTH_KEY_DIR/private.key" ]; then
  echo
  echo 'Generate the OAuth signing keys.'
  mkdir -p "$OAUTH_KEY_DIR"
  time drush simple-oauth:generate-keys "$OAUTH_KEY_DIR"
fi
echo
echo 'Apply the oauth-client recipe.'
time drush recipe ../recipes/oauth-client

#== Warm up caches.
echo
echo 'Run cron.'
time drush cron
echo
echo 'Populate caches.'
time drush cache:warm &> /dev/null || :
time .devpanel/warm
time .devpanel/warm /user/login

#== Fix ownership for strict permissions.
# Under DDEV the web user is the host user, and www-data ownership would block drush config:export.
if [ "${IS_DDEV_PROJECT:-}" != "true" ]; then
  echo
  echo 'Fix ownership for strict permissions.'
  time sudo chmod 2775 -R web/sites/default/files private config/sync
  time sudo chown -R ${APACHE_RUN_USER:=www-data}:${APACHE_RUN_GROUP:=www-data} web/sites/default/files private config/sync
  time sudo chmod 600 "$OAUTH_KEY_DIR/private.key" "$OAUTH_KEY_DIR/public.key" "$HASH_SALT_FILE"
fi

#== Finish measuring script time.
INIT_DURATION=$SECONDS
INIT_HOURS=$(($INIT_DURATION / 3600))
INIT_MINUTES=$(($INIT_DURATION % 3600 / 60))
INIT_SECONDS=$(($INIT_DURATION % 60))
printf "\nTotal elapsed time: %d:%02d:%02d\n" $INIT_HOURS $INIT_MINUTES $INIT_SECONDS
