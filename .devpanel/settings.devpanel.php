<?php

/**
 * @file
 * DevPanel Drupal settings overrides.
 */

use Symfony\Component\HttpFoundation\Request;

$databases['default']['default']['database'] = getenv('DB_NAME');
$databases['default']['default']['username'] = getenv('DB_USER');
$databases['default']['default']['password'] = getenv('DB_PASSWORD');
$databases['default']['default']['host'] = getenv('DB_HOST');
$databases['default']['default']['port'] = getenv('DB_PORT');
$databases['default']['default']['driver'] = getenv('DB_DRIVER');
$databases['default']['default']['isolation_level'] = 'READ COMMITTED';
$settings['config_sync_directory'] ??= '../config/sync';
$settings['file_private_path'] ??= $app_root . '/../private';
$realpath = realpath($settings['file_private_path']);
if (!empty($realpath)) {
  $settings['file_private_path'] = $realpath;
}
$hash_salt_file = $settings['file_private_path'] . '/hash_salt.txt';
if (empty($settings['hash_salt']) && is_readable($hash_salt_file)) {
  $settings['hash_salt'] = trim(file_get_contents($hash_salt_file));
}
$config['simple_oauth.settings']['public_key'] = $settings['file_private_path'] . '/oauth/public.key';
$config['simple_oauth.settings']['private_key'] = $settings['file_private_path'] . '/oauth/private.key';
if (getenv('DP_HOSTNAME')) {
  $settings['trusted_host_patterns'][] = '^' . preg_quote(getenv('DP_HOSTNAME'), '/') . '$';
}
elseif (getenv('DDEV_HOSTNAME')) {
  foreach (explode(',', getenv('DDEV_HOSTNAME')) as $name) {
    $settings['trusted_host_patterns'][] = '^' . preg_quote(trim($name), '/') . '$';
  }
}
else {
  $settings['trusted_host_patterns'][] = '.*';
}
$settings['enable_html5_validation'] = FALSE;

if (getenv('IS_DDEV_PROJECT') === 'true') {
  $settings['container_yamls'][] = __DIR__ . '/services.cors.yml';
}

// When running in a development container, trust reverse proxy headers.
if (getenv('DRUPALFORGE_DEVCONTAINER') && isset($_SERVER['HTTP_X_FORWARDED_HOST'], $_SERVER['REMOTE_ADDR'])) {
  $settings['reverse_proxy'] = TRUE;
  $settings['reverse_proxy_addresses'] = [$_SERVER['REMOTE_ADDR']];
  $settings['reverse_proxy_trusted_headers'] =
    Request::HEADER_X_FORWARDED_HOST |
    Request::HEADER_X_FORWARDED_PROTO |
    Request::HEADER_X_FORWARDED_PORT;
}
