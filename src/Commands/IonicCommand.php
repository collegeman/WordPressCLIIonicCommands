<?php

declare(strict_types=1);

namespace Collegeman\WPCLIIonic\Commands;

use WP_CLI;
use WP_CLI\Utils;

/**
 * Scaffold Ionic-WordPress plugins following the architecture pattern.
 */
class IonicCommand {

    /**
     * Scaffold a new Ionic-WordPress plugin.
     *
     * Creates a complete plugin structure including:
     * - PHP backend with Plugin class, Activator, Deactivator, Routes
     * - Custom post types and taxonomies support structure
     * - REST API controller structure
     * - Real-time events system (SSE)
     * - Ionic Vue frontend with Vite, Capacitor
     * - WordPress template for serving the SPA
     *
     * ## OPTIONS
     *
     * <slug>
     * : The plugin slug (e.g., my-awesome-plugin)
     *
     * [--name=<name>]
     * : Human-readable plugin name. Defaults to title-cased slug.
     *
     * [--namespace=<namespace>]
     * : PHP namespace for the plugin. Defaults to PascalCase of slug.
     *
     * [--prefix=<prefix>]
     * : Prefix for constants and post types. Defaults to uppercase abbreviation.
     *
     * [--description=<description>]
     * : Plugin description.
     *
     * [--author=<author>]
     * : Plugin author name.
     *
     * [--author-uri=<author-uri>]
     * : Plugin author URI.
     *
     * [--app-path=<app-path>]
     * : URL path where the app will be served. Defaults to slug.
     *
     * [--skip-frontend]
     * : Skip creating the frontend app structure.
     *
     * [--framework=<framework>]
     * : Frontend framework to use. Default: vue
     * ---
     * default: vue
     * options:
     *   - vue
     *   - react
     * ---
     *
     * [--force]
     * : Overwrite existing files.
     *
     * ## EXAMPLES
     *
     *     # Create a new plugin with default settings
     *     $ wp ionic scaffold my-travel-app
     *
     *     # Create a plugin with custom namespace and prefix
     *     $ wp ionic scaffold my-travel-app --namespace=MyCompany\\TravelApp --prefix=MTA
     *
     *     # Create a plugin served at the root URL
     *     $ wp ionic scaffold my-app --app-path=/
     *
     * @when after_wp_load
     */
    public function scaffold(array $args, array $assoc_args): void {
        $slug = $args[0];

        if (!preg_match('/^[a-z][a-z0-9-]*$/', $slug)) {
            WP_CLI::error('Plugin slug must start with a letter and contain only lowercase letters, numbers, and hyphens.');
        }

        $name = $assoc_args['name'] ?? $this->slugToName($slug);
        $namespace = $assoc_args['namespace'] ?? 'Collegeman\\' . $this->slugToNamespace($slug);
        $prefix = $assoc_args['prefix'] ?? $this->slugToPrefix($slug);
        $description = $assoc_args['description'] ?? "A modern WordPress plugin with Ionic frontend";
        $author = $assoc_args['author'] ?? '';
        $author_uri = $assoc_args['author-uri'] ?? '';
        $app_path = $assoc_args['app-path'] ?? $slug;
        $skip_frontend = Utils\get_flag_value($assoc_args, 'skip-frontend', false);
        $framework = $assoc_args['framework'] ?? 'vue';
        $force = Utils\get_flag_value($assoc_args, 'force', false);

        $plugins_dir = WP_PLUGIN_DIR;
        $plugin_dir = $plugins_dir . '/' . $slug;

        if (is_dir($plugin_dir) && !$force) {
            WP_CLI::error("Plugin directory already exists: {$plugin_dir}. Use --force to overwrite.");
        }

        WP_CLI::log("Creating plugin: {$name}");
        WP_CLI::log("  Slug: {$slug}");
        WP_CLI::log("  Namespace: {$namespace}");
        WP_CLI::log("  Prefix: {$prefix}");
        WP_CLI::log("  App Path: {$app_path}");
        WP_CLI::log("  Framework: {$framework}");
        WP_CLI::log("");

        $replacements = [
            '{{SLUG}}' => $slug,
            '{{NAME}}' => $name,
            '{{NAMESPACE}}' => $namespace,
            '{{NAMESPACE_ESCAPED}}' => str_replace('\\', '\\\\', $namespace),
            '{{PREFIX}}' => $prefix,
            '{{PREFIX_LOWER}}' => strtolower($prefix),
            '{{DESCRIPTION}}' => $description,
            '{{AUTHOR}}' => $author,
            '{{AUTHOR_URI}}' => $author_uri,
            '{{APP_PATH}}' => trim($app_path, '/'),
            '{{TEXT_DOMAIN}}' => $slug,
            '{{CONSTANT_PREFIX}}' => strtoupper($prefix),
            '{{POST_TYPE_PREFIX}}' => strtolower($prefix),
        ];

        $this->createDirectoryStructure($plugin_dir, $skip_frontend);
        $this->generatePHPFiles($plugin_dir, $replacements);

        if (!$skip_frontend) {
            $this->generateFrontendFiles($plugin_dir, $replacements, $framework);
        }

        $this->generateComposerJson($plugin_dir, $replacements);
        $this->generateGitignore($plugin_dir, $skip_frontend);

        WP_CLI::success("Plugin scaffolded successfully at: {$plugin_dir}");
        WP_CLI::log("");
        WP_CLI::log("Next steps:");
        WP_CLI::log("  1. cd {$plugin_dir}");
        WP_CLI::log("  2. composer install");
        if (!$skip_frontend) {
            WP_CLI::log("  3. cd app && npm install");
            WP_CLI::log("  4. npm run dev (for development)");
        }
        WP_CLI::log("");
        WP_CLI::log("Activate the plugin:");
        WP_CLI::log("  wp plugin activate {$slug}");
    }

    private function createDirectoryStructure(string $plugin_dir, bool $skip_frontend): void {
        $dirs = [
            '',
            '/src',
            '/src/PostTypes',
            '/src/Taxonomies',
            '/src/Rest',
            '/src/Events',
            '/templates',
            '/languages',
        ];

        if (!$skip_frontend) {
            $dirs = array_merge($dirs, [
                '/app',
                '/app/src',
                '/app/src/components',
                '/app/src/composables',
                '/app/src/router',
                '/app/src/services',
                '/app/src/views',
                '/app/src/theme',
            ]);
        }

        foreach ($dirs as $dir) {
            $path = $plugin_dir . $dir;
            if (!is_dir($path)) {
                mkdir($path, 0755, true);
                WP_CLI::log("  Created: {$dir}/");
            }
        }
    }

    private function generatePHPFiles(string $plugin_dir, array $replacements): void {
        $templates_dir = WPCLI_IONIC_PLUGIN_DIR . 'templates/php';

        $files = [
            'plugin-main.php.tpl' => "/{$replacements['{{SLUG}}']}.php",
            'Plugin.php.tpl' => '/src/Plugin.php',
            'Activator.php.tpl' => '/src/Activator.php',
            'Deactivator.php.tpl' => '/src/Deactivator.php',
            'Routes.php.tpl' => '/src/Routes.php',
            'EventStore.php.tpl' => '/src/Events/EventStore.php',
            'EventDispatcher.php.tpl' => '/src/Events/EventDispatcher.php',
            'SSEController.php.tpl' => '/src/Events/SSEController.php',
            'app-template.php.tpl' => '/templates/app.php',
        ];

        foreach ($files as $template => $dest) {
            $template_path = $templates_dir . '/' . $template;
            $dest_path = $plugin_dir . $dest;

            if (!file_exists($template_path)) {
                WP_CLI::warning("Template not found: {$template}");
                continue;
            }

            $content = file_get_contents($template_path);
            $content = strtr($content, $replacements);

            file_put_contents($dest_path, $content);
            WP_CLI::log("  Created: {$dest}");
        }
    }

    private function generateFrontendFiles(string $plugin_dir, array $replacements, string $framework): void {
        $templates_dir = WPCLI_IONIC_PLUGIN_DIR . 'templates/frontend';
        $framework_dir = $templates_dir . '/' . $framework;

        if (!is_dir($framework_dir)) {
            WP_CLI::warning("Frontend templates not found for framework: {$framework}");
            return;
        }

        $this->copyTemplateDirectory($framework_dir, $plugin_dir . '/app', $replacements);
    }

    private function copyTemplateDirectory(string $source, string $dest, array $replacements): void {
        $iterator = new \RecursiveIteratorIterator(
            new \RecursiveDirectoryIterator($source, \RecursiveDirectoryIterator::SKIP_DOTS),
            \RecursiveIteratorIterator::SELF_FIRST
        );

        foreach ($iterator as $item) {
            $relative_path = substr($item->getPathname(), strlen($source));
            $dest_path = $dest . $relative_path;

            if ($item->isDir()) {
                if (!is_dir($dest_path)) {
                    mkdir($dest_path, 0755, true);
                }
            } else {
                $filename = basename($dest_path);

                if (str_ends_with($filename, '.tpl')) {
                    $dest_path = substr($dest_path, 0, -4);
                    $content = file_get_contents($item->getPathname());
                    $content = strtr($content, $replacements);
                    file_put_contents($dest_path, $content);
                } else {
                    copy($item->getPathname(), $dest_path);
                }

                $relative = substr($dest_path, strlen($dest) - 3);
                WP_CLI::log("  Created: app{$relative}");
            }
        }
    }

    private function generateComposerJson(string $plugin_dir, array $replacements): void {
        $namespace_escaped = $replacements['{{NAMESPACE_ESCAPED}}'];

        $composer = [
            'name' => 'collegeman/' . $replacements['{{SLUG}}'],
            'description' => $replacements['{{DESCRIPTION}}'],
            'type' => 'wordpress-plugin',
            'license' => 'GPL-2.0-or-later',
            'authors' => [],
            'require' => [
                'php' => '>=8.2',
            ],
            'autoload' => [
                'psr-4' => [
                    $replacements['{{NAMESPACE}}'] . '\\' => 'src/',
                ],
            ],
            'config' => [
                'optimize-autoloader' => true,
                'sort-packages' => true,
            ],
        ];

        if (!empty($replacements['{{AUTHOR}}'])) {
            $composer['authors'][] = [
                'name' => $replacements['{{AUTHOR}}'],
            ];
        }

        $content = json_encode($composer, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
        file_put_contents($plugin_dir . '/composer.json', $content . "\n");
        WP_CLI::log("  Created: /composer.json");
    }

    private function generateGitignore(string $plugin_dir, bool $skip_frontend): void {
        $lines = [
            '/vendor/',
            '.DS_Store',
            '*.log',
        ];

        if (!$skip_frontend) {
            $lines = array_merge($lines, [
                '/app/node_modules/',
                '/app/dist/',
                '/app/.env',
                '/app/.env.local',
            ]);
        }

        file_put_contents($plugin_dir . '/.gitignore', implode("\n", $lines) . "\n");
        WP_CLI::log("  Created: /.gitignore");
    }

    private function slugToName(string $slug): string {
        return ucwords(str_replace('-', ' ', $slug));
    }

    private function slugToNamespace(string $slug): string {
        $parts = explode('-', $slug);
        return implode('', array_map('ucfirst', $parts));
    }

    private function slugToPrefix(string $slug): string {
        $parts = explode('-', $slug);

        if (count($parts) === 1) {
            return strtoupper(substr($slug, 0, 3));
        }

        return strtoupper(implode('', array_map(fn($p) => $p[0], $parts)));
    }
}
