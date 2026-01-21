#!/usr/bin/env bash
set -euo pipefail

DB_NAME="${WP_TEST_DB_NAME:-wordpress_test}"
DB_USER="${WP_TEST_DB_USER:-wp}"
DB_PASS="${WP_TEST_DB_PASS:-wp}"
DB_HOST="${WP_TEST_DB_HOST:-wp_test_db}"
DB_ROOT_PASS="${WP_TEST_DB_ROOT_PASS:-root}"

WP_VERSION="${WP_VERSION:-latest}"
WP_CORE_DIR="${WP_CORE_DIR:-/tmp/wordpress}"
WP_TESTS_DIR="${WP_TESTS_DIR:-/tmp/wordpress-tests-lib}"

echo "==> WP core:       ${WP_CORE_DIR}"
echo "==> WP tests-lib:  ${WP_TESTS_DIR}"
echo "==> DB:           ${DB_NAME} @ ${DB_HOST}"

# Download WordPress core (cached via volume)
if [ ! -f "${WP_CORE_DIR}/wp-load.php" ]; then
  echo "==> Downloading WordPress (${WP_VERSION})..."
  mkdir -p "${WP_CORE_DIR}"
  find "${WP_CORE_DIR}" -mindepth 1 -maxdepth 1 -exec rm -rf {} +

  if [ "${WP_VERSION}" = "latest" ]; then
    curl -sSLo /tmp/wordpress.tar.gz "https://wordpress.org/latest.tar.gz"
  else
    curl -sSLo /tmp/wordpress.tar.gz "https://wordpress.org/wordpress-${WP_VERSION}.tar.gz"
  fi

  tar -xzf /tmp/wordpress.tar.gz -C /tmp
  mv /tmp/wordpress/* "${WP_CORE_DIR}/"
fi

# Download wordpress-tests-lib (cached via volume)
if [ ! -d "${WP_TESTS_DIR}/includes" ]; then
  echo "==> Checking out wordpress-tests-lib (SVN trunk)..."
  mkdir -p "${WP_TESTS_DIR}"
  find "${WP_TESTS_DIR}" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  svn co --quiet "https://develop.svn.wordpress.org/trunk/" "${WP_TESTS_DIR}"

fi

# Create wp-tests-config.php if missing
if [ ! -f "${WP_TESTS_DIR}/wp-tests-config.php" ]; then
  echo "==> Creating wp-tests-config.php"
  cp "${WP_TESTS_DIR}/wp-tests-config-sample.php" "${WP_TESTS_DIR}/wp-tests-config.php"

  sed -i "s/youremptytestdbnamehere/${DB_NAME}/" "${WP_TESTS_DIR}/wp-tests-config.php"
  sed -i "s/yourusernamehere/${DB_USER}/" "${WP_TESTS_DIR}/wp-tests-config.php"
  sed -i "s/yourpasswordhere/${DB_PASS}/" "${WP_TESTS_DIR}/wp-tests-config.php"
  sed -i "s|localhost|${DB_HOST}|" "${WP_TESTS_DIR}/wp-tests-config.php"
fi

echo "==> Ensuring test DB exists + grants"
mysql --protocol=tcp --ssl=0 -h"${DB_HOST}" -uroot -p"${DB_ROOT_PASS}" -e "CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;"
mysql --protocol=tcp --ssl=0 -h"${DB_HOST}" -uroot -p"${DB_ROOT_PASS}" -e "GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}'; FLUSH PRIVILEGES;"

echo "==> Installing composer deps"
composer install --no-interaction --prefer-dist

echo "==> Done."
