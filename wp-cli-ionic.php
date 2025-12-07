<?php
/**
 * Plugin Name: WP-CLI Ionic Commands
 * Plugin URI: https://github.com/collegeman/WordPressCLIIonicCommands
 * Description: WP-CLI commands for scaffolding Ionic-WordPress plugins
 * Version: 1.0.0
 * Requires at least: 6.4
 * Requires PHP: 8.2
 * Author: Aaron Collegeman
 * Author URI: https://github.com/collegeman
 * License: GPL v2 or later
 * License URI: https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain: wp-cli-ionic
 * Domain Path: /languages
 */

declare(strict_types=1);

namespace Collegeman\WPCLIIonic;

if (!defined('ABSPATH')) {
    exit;
}

define('WPCLI_IONIC_VERSION', '1.0.0');
define('WPCLI_IONIC_PLUGIN_FILE', __FILE__);
define('WPCLI_IONIC_PLUGIN_DIR', plugin_dir_path(__FILE__));
define('WPCLI_IONIC_PLUGIN_URL', plugin_dir_url(__FILE__));

require_once WPCLI_IONIC_PLUGIN_DIR . 'vendor/autoload.php';

if (defined('WP_CLI') && WP_CLI) {
    \WP_CLI::add_command('ionic', Commands\IonicCommand::class);
}
