Files in the `.devpanel` directory control DevPanel deployment for this app.


## Startup scripts

- [`custom_package_installer.sh`](custom_package_installer.sh): Installs
  extra system software. Runs as root. This is called by
  /scripts/apache-start.sh before Apache starts.
- [`init.sh`](init.sh): Startup. Installs the site from config/sync on the first start.
  Supporting files:
  - [`composer_setup.sh`](composer_setup.sh): Generates composer.json. Not
    needed if you supply it yourself, as this template does. The first
    `composer install` writes composer.lock.
  - [`settings.devpanel.php`](settings.devpanel.php): Settings for running
    Drupal as a DevPanel app.
  - [`drupal-settings.patch`](drupal-settings.patch): Patch for settings.php
    to include settings.devpanel.php. Installed by the post-drupal-scaffold-cmd
    script. Make sure this works with your Composer project.
  - [`warm`](warm): Loads any path to build caches. If no path is provided,
    defaults to /.
- [`Dockerfile`](Dockerfile): Provides the `COMPOSER_HOME` variable required by
  the Drupal Automatic Updates web UI.


## Git integration

- [`config.yml`](config.yml): Defines tasks to run when Git is configured to
  update the app automatically.

