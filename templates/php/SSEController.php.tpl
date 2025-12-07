<?php

declare(strict_types=1);

namespace {{NAMESPACE}}\Events;

final class SSEController {
    private const HEARTBEAT_INTERVAL = 2;
    private const CONNECTION_TIMEOUT = 25;

    public static function register(): void {
        add_action('rest_api_init', [self::class, 'registerRoutes']);
    }

    public static function registerRoutes(): void {
        register_rest_route('{{PREFIX_LOWER}}/v1', '/events', [
            'methods' => 'GET',
            'callback' => [self::class, 'streamEvents'],
            'permission_callback' => 'is_user_logged_in',
            'args' => [
                'since' => [
                    'type' => 'string',
                    'required' => false,
                    'default' => '',
                ],
                'types' => [
                    'type' => 'string',
                    'required' => false,
                    'default' => '',
                ],
            ],
        ]);
    }

    public static function streamEvents(\WP_REST_Request $request): void {
        $since = $request->get_param('since');
        $types_param = $request->get_param('types');

        if (empty($since)) {
            $since = gmdate('Y-m-d H:i:s', strtotime('-1 minute'));
        }

        $object_types = null;
        if (!empty($types_param)) {
            $object_types = array_map('trim', explode(',', $types_param));
        }

        while (ob_get_level() > 0) {
            ob_end_clean();
        }

        header('Content-Type: text/event-stream');
        header('Cache-Control: no-cache');
        header('Connection: keep-alive');
        header('X-Accel-Buffering: no');

        $start_time = time();
        $last_event_time = $since;

        self::sendEvent('connected', ['time' => gmdate('Y-m-d H:i:s')]);

        while ((time() - $start_time) < self::CONNECTION_TIMEOUT) {
            if (connection_aborted()) {
                break;
            }

            $events = EventStore::getEventsSince($last_event_time, $object_types);

            foreach ($events as $event) {
                self::sendEvent($event['event_type'], $event);
                $last_event_time = $event['created_at'];
            }

            if (empty($events)) {
                self::sendEvent('heartbeat', ['time' => gmdate('Y-m-d H:i:s')]);
            }

            if (ob_get_level() > 0) {
                ob_flush();
            }
            flush();

            sleep(self::HEARTBEAT_INTERVAL);
        }

        self::sendEvent('timeout', ['reconnect' => true, 'since' => $last_event_time]);

        if (ob_get_level() > 0) {
            ob_flush();
        }
        flush();

        exit;
    }

    private static function sendEvent(string $event, array $data): void {
        echo "event: {$event}\n";
        echo "data: " . wp_json_encode($data) . "\n\n";
    }
}
