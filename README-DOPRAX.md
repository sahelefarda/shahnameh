# Shahnameh Atlas — Doprax deployment overlay

این بسته شامل فایل‌های جایگزین برای استقرار Doprax است. فایل‌های آن را در ریشهٔ مخزن GitHub قرار دهید و فایل‌های هم‌نام را جایگزین کنید. پوشهٔ موجود `wp-content/plugins/shahnameh-atlas/` را نگه دارید؛ Dockerfile آن را داخل image کپی می‌کند.

## Doprax
1. مخزن `sahelefarda/shahnameh` و شاخه `main` را انتخاب کنید.
2. Compose تک‌سرویسی پیش‌فرض Doprax را با `docker-compose.yml` ریشهٔ مخزن جایگزین کنید؛ دو Compose را با هم اجرا نکنید.
3. متغیرهای زیر را در Env Vars مربوط به App Space ثبت کنید: `DB_NAME=shahnameh`, `DB_USER=shahnameh`, `DB_PASSWORD`, `DB_ROOT_PASSWORD`, `WP_ADMIN_USER=atlasadmin`, `WP_ADMIN_PASSWORD`, `WP_ADMIN_EMAIL`, `WP_SITE_URL` (دامنهٔ HTTPS واقعی Doprax), `WP_SITE_TITLE=اطلس شاهنامه`.
4. مسیر عمومی را به سرویس `wordpress` و پورت داخلی `80` وصل کنید. MariaDB نباید public باشد.
5. Deploy کنید.

## Storage
- `db_data` فقط در سرویس `db` و مسیر `/var/lib/mysql` است.
- `wordpress_data` فقط در سرویس `wordpress` و مسیر `/var/www/html` است.
- برای جلوگیری از تداخل mount، هیچ bind mount محلی برای افزونه یا uploads وجود ندارد. افزونه داخل image قرار می‌گیرد و uploads در volume وردپرس پایدار می‌ماند.

این بسته به‌تنهایی روی Doprax اجرا نشده؛ سازگاری نهایی به امکانات Compose و Build حساب Doprax وابسته است.
