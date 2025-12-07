<?php

declare(strict_types=1);

namespace {{NAMESPACE}};

final class Activator {
    public static function activate(): void {
        if (!current_user_can('activate_plugins')) {
            return;
        }

        self::checkRequirements();
        self::createDatabaseTables();
        self::setDefaultOptions();

        Routes::flush();
    }

    private static function checkRequirements(): void {
        if (version_compare(PHP_VERSION, '8.2', '<')) {
            deactivate_plugins({{CONSTANT_PREFIX}}_PLUGIN_BASENAME);
            wp_die(
                esc_html__('This plugin requires PHP 8.2 or higher.', '{{TEXT_DOMAIN}}'),
                esc_html__('Plugin Activation Error', '{{TEXT_DOMAIN}}'),
                ['back_link' => true]
            );
        }
    }

    private static function createDatabaseTables(): void {
        Events\EventStore::createTable();
    }

    private static function setDefaultOptions(): void {
        $defaults = [
            '{{PREFIX_LOWER}}_version' => {{CONSTANT_PREFIX}}_VERSION,
        ];

        foreach ($defaults as $key => $value) {
            if (get_option($key) === false) {
                add_option($key, $value);
            }
        }
    }
}
