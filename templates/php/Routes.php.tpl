<?php

declare(strict_types=1);

namespace {{NAMESPACE}};

final class Routes {
    public static function register(): void {
        add_action('init', [self::class, 'addRewriteRules']);
        add_action('init', [self::class, 'maybeFlushRules'], 99);
        add_filter('template_include', [self::class, 'handleTemplate']);
        add_filter('query_vars', [self::class, 'addQueryVars']);
        add_action('rest_api_init', [self::class, 'registerRestRoutes']);
    }

    public static function registerRestRoutes(): void {
        register_rest_route('{{PREFIX_LOWER}}/v1', '/logout', [
            'methods' => 'POST',
            'callback' => [self::class, 'handleLogout'],
            'permission_callback' => 'is_user_logged_in',
        ]);
    }

    public static function handleLogout(): \WP_REST_Response {
        wp_logout();
        return new \WP_REST_Response([
            'success' => true,
            'redirect' => wp_login_url(self::getAppUrl()),
        ]);
    }

    public static function maybeFlushRules(): void {
        $current_path = self::getAppPath();
        $store_value = $current_path === '' ? '__root__' : $current_path;
        $stored_path = get_option('{{PREFIX_LOWER}}_app_path', '');

        if ($stored_path !== $store_value) {
            update_option('{{PREFIX_LOWER}}_app_path', $store_value);
            flush_rewrite_rules();
        }
    }

    public static function addRewriteRules(): void {
        $path = self::getAppPath();

        if ($path === '') {
            add_rewrite_rule(
                '^(?!wp-admin|wp-json|wp-login|wp-content).*',
                'index.php?{{PREFIX_LOWER}}_app=1',
                'top'
            );
        } else {
            add_rewrite_rule(
                '^' . preg_quote($path, '/') . '/?.*',
                'index.php?{{PREFIX_LOWER}}_app=1',
                'top'
            );
        }
    }

    public static function getAppPath(): string {
        $configured = defined('{{CONSTANT_PREFIX}}_APP_PATH') ? {{CONSTANT_PREFIX}}_APP_PATH : '{{APP_PATH}}';
        if ($configured === null || $configured === '' || $configured === '/') {
            return '';
        }
        return trim($configured, '/');
    }

    public static function getAppUrl(): string {
        $path = self::getAppPath();
        return home_url($path === '' ? '/' : '/' . $path);
    }

    public static function addQueryVars(array $vars): array {
        $vars[] = '{{PREFIX_LOWER}}_app';
        return $vars;
    }

    public static function handleTemplate(string $template): string {
        $is_app = get_query_var('{{PREFIX_LOWER}}_app');

        if (!$is_app && self::getAppPath() === '' && (is_front_page() || is_home())) {
            $is_app = true;
        }

        if ($is_app) {
            if (!is_user_logged_in()) {
                $login_url = wp_login_url(self::getAppUrl());
                wp_redirect($login_url);
                exit;
            }

            $app_template = {{CONSTANT_PREFIX}}_PLUGIN_DIR . 'templates/app.php';

            if (file_exists($app_template)) {
                return $app_template;
            }
        }

        return $template;
    }

    public static function flush(): void {
        self::addRewriteRules();
        flush_rewrite_rules();
    }
}
