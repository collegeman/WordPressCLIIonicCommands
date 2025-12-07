<?php
/**
 * Plugin Name: {{NAME}}
 * Plugin URI:
 * Description: {{DESCRIPTION}}
 * Version: 1.0.0
 * Requires at least: 6.4
 * Requires PHP: 8.2
 * Author: {{AUTHOR}}
 * Author URI: {{AUTHOR_URI}}
 * License: GPL v2 or later
 * License URI: https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain: {{TEXT_DOMAIN}}
 * Domain Path: /languages
 */

declare(strict_types=1);

namespace {{NAMESPACE}};

if (!defined('ABSPATH')) {
    exit;
}

define('{{CONSTANT_PREFIX}}_VERSION', '1.0.0');
define('{{CONSTANT_PREFIX}}_PLUGIN_FILE', __FILE__);
define('{{CONSTANT_PREFIX}}_PLUGIN_DIR', plugin_dir_path(__FILE__));
define('{{CONSTANT_PREFIX}}_PLUGIN_URL', plugin_dir_url(__FILE__));
define('{{CONSTANT_PREFIX}}_PLUGIN_BASENAME', plugin_basename(__FILE__));

if (!defined('{{CONSTANT_PREFIX}}_APP_PATH')) {
    define('{{CONSTANT_PREFIX}}_APP_PATH', '{{APP_PATH}}');
}

require_once {{CONSTANT_PREFIX}}_PLUGIN_DIR . 'vendor/autoload.php';

function {{PREFIX_LOWER}}(): Plugin {
    static $instance = null;

    if ($instance === null) {
        $instance = new Plugin();
    }

    return $instance;
}

register_activation_hook(__FILE__, [Activator::class, 'activate']);
register_deactivation_hook(__FILE__, [Deactivator::class, 'deactivate']);

add_action('plugins_loaded', function() {
    {{PREFIX_LOWER}}()->init();
});
