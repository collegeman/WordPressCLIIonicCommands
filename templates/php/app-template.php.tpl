<?php
/**
 * Template for serving the Ionic app
 */

if (!defined('ABSPATH')) {
    exit;
}

$dev_server_url = 'http://localhost:5173';
$is_dev_mode = false;

$context = stream_context_create([
    'http' => [
        'timeout' => 1,
        'ignore_errors' => true
    ]
]);

if (@file_get_contents($dev_server_url, false, $context) !== false) {
    $is_dev_mode = true;
}

$app_path = \{{NAMESPACE}}\Routes::getAppPath();

$wp_config = sprintf(
    '<script>window.WP_API_URL = %s; window.WP_NONCE = %s; window.{{CONSTANT_PREFIX}}_APP_PATH = %s;</script>',
    wp_json_encode(rest_url()),
    wp_json_encode(wp_create_nonce('wp_rest')),
    wp_json_encode($app_path)
);

if ($is_dev_mode) {
    ?>
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="viewport-fit=cover, width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=no" />
        <meta name="format-detection" content="telephone=no" />
        <meta name="msapplication-tap-highlight" content="no" />
        <title>{{NAME}}</title>
        <base href="/" />
        <?php echo $wp_config; // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped ?>
        <script type="module" src="<?php echo esc_url($dev_server_url); ?>/@vite/client"></script>
        <script type="module" src="<?php echo esc_url($dev_server_url); ?>/src/main.ts"></script>
    </head>
    <body>
        <div id="app"></div>
    </body>
    </html>
    <?php
} else {
    $app_dir = {{CONSTANT_PREFIX}}_PLUGIN_DIR . 'app/dist/';
    $app_url = {{CONSTANT_PREFIX}}_PLUGIN_URL . 'app/dist/';
    $index_file = $app_dir . 'index.html';

    if (!file_exists($index_file)) {
        wp_die(
            '<h1>App Not Built</h1>' .
            '<p>The Ionic app has not been built yet. Please run:</p>' .
            '<pre>cd ' . esc_html({{CONSTANT_PREFIX}}_PLUGIN_DIR) . 'app && npm run build</pre>',
            'App Not Built',
            ['response' => 500]
        );
    }

    $html = file_get_contents($index_file);

    $html = str_replace(
        '<base href="/" />',
        '<base href="' . $app_url . '" />',
        $html
    );

    $html = str_replace('</head>', $wp_config . '</head>', $html);

    // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped
    echo $html;
}
