<?php

declare(strict_types=1);

namespace {{NAMESPACE}};

final class Plugin {
    private bool $initialized = false;

    public function init(): void {
        if ($this->initialized) {
            return;
        }

        $this->loadTextDomain();
        $this->registerHooks();

        $this->initialized = true;
    }

    private function loadTextDomain(): void {
        load_plugin_textdomain(
            '{{TEXT_DOMAIN}}',
            false,
            dirname({{CONSTANT_PREFIX}}_PLUGIN_BASENAME) . '/languages'
        );
    }

    private function registerHooks(): void {
        add_action('init', [$this, 'onInit']);
        Routes::register();
        Events\EventDispatcher::register();
        Events\SSEController::register();
    }

    public function onInit(): void {
        $this->registerPostTypes();
        $this->registerTaxonomies();
    }

    private function registerPostTypes(): void {
        // Register your post types here
        // PostTypes\YourPostType::register();
    }

    private function registerTaxonomies(): void {
        // Register your taxonomies here
        // Taxonomies\YourTaxonomy::register();
    }

    public function getVersion(): string {
        return {{CONSTANT_PREFIX}}_VERSION;
    }
}
