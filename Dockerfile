FROM wordpress:6.7.2-php8.3-apache
RUN set -eux; \
    curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp; \
    chmod +x /usr/local/bin/wp; \
    wp --info
COPY wp-content/plugins/shahnameh-atlas /opt/shahnameh-plugin
COPY docker/entrypoint.sh /usr/local/bin/shahnameh-entrypoint
RUN chmod +x /usr/local/bin/shahnameh-entrypoint
ENTRYPOINT ["/usr/local/bin/shahnameh-entrypoint"]
CMD ["apache2-foreground"]
