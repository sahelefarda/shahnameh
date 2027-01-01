#!/bin/bash
set -Eeuo pipefail

: "${WORDPRESS_DB_HOST:=db:3306}"
: "${WORDPRESS_DB_NAME:=shahnameh}"
: "${WORDPRESS_DB_USER:=shahnameh}"
: "${WORDPRESS_DB_PASSWORD:?WORDPRESS_DB_PASSWORD is required}"
: "${WP_SITE_URL:=http://localhost}"
: "${WP_SITE_TITLE:=اطلس شاهنامه}"
: "${WP_ADMIN_USER:=atlasadmin}"
: "${WP_ADMIN_PASSWORD:?WP_ADMIN_PASSWORD is required}"
: "${WP_ADMIN_EMAIL:=admin@example.com}"

echo "[shahnameh] Starting official WordPress entrypoint..."
docker-entrypoint.sh "$@" &
WP_PID=$!
trap 'kill "$WP_PID" 2>/dev/null || true' EXIT

echo "[shahnameh] Waiting for WordPress files and wp-config.php..."
for i in $(seq 1 90); do
  if [ -f /var/www/html/wp-config.php ] && [ -f /var/www/html/wp-includes/version.php ]; then break; fi
  if ! kill -0 "$WP_PID" 2>/dev/null; then wait "$WP_PID"; exit 1; fi
  sleep 2
done
if [ ! -f /var/www/html/wp-config.php ]; then echo "[shahnameh] Timed out waiting for wp-config.php." >&2; exit 1; fi

mkdir -p /var/www/html/wp-content/plugins
if [ -d /opt/shahnameh-plugin ]; then
  rm -rf /var/www/html/wp-content/plugins/shahnameh-atlas
  cp -a /opt/shahnameh-plugin /var/www/html/wp-content/plugins/shahnameh-atlas
  chown -R www-data:www-data /var/www/html/wp-content/plugins/shahnameh-atlas
fi

echo "[shahnameh] Waiting for database..."
for i in $(seq 1 90); do
  if wp db check --path=/var/www/html --allow-root >/dev/null 2>&1; then break; fi
  sleep 3
done
if ! wp db check --path=/var/www/html --allow-root >/dev/null 2>&1; then echo "[shahnameh] Database is not reachable; check DB service and credentials." >&2; exit 1; fi

if ! wp core is-installed --path=/var/www/html --allow-root >/dev/null 2>&1; then
  wp core install --path=/var/www/html --url="$WP_SITE_URL" --title="$WP_SITE_TITLE" --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASSWORD" --admin_email="$WP_ADMIN_EMAIL" --skip-email --allow-root
fi
wp plugin activate shahnameh-atlas --path=/var/www/html --allow-root

ensure_page() {
  local slug="$1" title="$2" shortcode="$3" page_id
  page_id="$(wp post list --post_type=page --name="$slug" --field=ID --path=/var/www/html --allow-root | head -n 1 || true)"
  if [ -z "$page_id" ]; then
    page_id="$(wp post create --post_type=page --post_status=publish --post_title="$title" --post_name="$slug" --post_content="[$shortcode]" --porcelain --path=/var/www/html --allow-root)"
    echo "[shahnameh] Created page: $slug (ID $page_id)"
  else echo "[shahnameh] Page already exists: $slug (ID $page_id)"; fi
}
ensure_page home "خانه | اطلس شاهنامه" shahnameh_landing
ensure_page atlas "اطلس شاهنامه" shahnameh_atlas
ensure_page contribute "مشارکت در اطلس" shahnameh_contribute
HOME_ID="$(wp post list --post_type=page --name=home --field=ID --path=/var/www/html --allow-root | head -n 1 || true)"
if [ -n "$HOME_ID" ]; then
  wp option update show_on_front page --path=/var/www/html --allow-root
  wp option update page_on_front "$HOME_ID" --path=/var/www/html --allow-root
fi

echo "[shahnameh] Initialization complete."
wait "$WP_PID"
