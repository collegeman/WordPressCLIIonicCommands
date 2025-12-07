<?php

declare(strict_types=1);

namespace {{NAMESPACE}}\Events;

final class EventStore {
    public static function getTableName(): string {
        global $wpdb;
        return $wpdb->prefix . '{{PREFIX_LOWER}}_events';
    }

    public static function createTable(): void {
        global $wpdb;

        $table_name = self::getTableName();
        $charset_collate = $wpdb->get_charset_collate();

        $sql = "CREATE TABLE {$table_name} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            event_type varchar(100) NOT NULL,
            object_type varchar(100) NOT NULL,
            object_id bigint(20) unsigned NOT NULL,
            user_id bigint(20) unsigned DEFAULT NULL,
            payload longtext,
            created_at datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY  (id),
            KEY event_type (event_type),
            KEY object_type_id (object_type, object_id),
            KEY created_at (created_at)
        ) {$charset_collate};";

        require_once ABSPATH . 'wp-admin/includes/upgrade.php';
        dbDelta($sql);
    }

    public static function insert(string $event_type, string $object_type, int $object_id, ?int $user_id = null, array $payload = []): int {
        global $wpdb;

        $wpdb->insert(
            self::getTableName(),
            [
                'event_type' => $event_type,
                'object_type' => $object_type,
                'object_id' => $object_id,
                'user_id' => $user_id,
                'payload' => wp_json_encode($payload),
                'created_at' => current_time('mysql'),
            ],
            ['%s', '%s', '%d', '%d', '%s', '%s']
        );

        return (int) $wpdb->insert_id;
    }

    public static function getEventsSince(string $since, ?array $object_types = null, int $limit = 100): array {
        global $wpdb;

        $table = self::getTableName();

        $where = $wpdb->prepare("created_at > %s", $since);

        if ($object_types !== null && count($object_types) > 0) {
            $placeholders = implode(',', array_fill(0, count($object_types), '%s'));
            $where .= $wpdb->prepare(" AND object_type IN ({$placeholders})", $object_types);
        }

        $sql = "SELECT * FROM {$table} WHERE {$where} ORDER BY created_at ASC LIMIT %d";
        $results = $wpdb->get_results($wpdb->prepare($sql, $limit), ARRAY_A);

        return array_map(function ($row) {
            $row['payload'] = json_decode($row['payload'] ?? '{}', true);
            return $row;
        }, $results);
    }

    public static function cleanup(int $days_old = 7): int {
        global $wpdb;

        $table = self::getTableName();
        $cutoff = gmdate('Y-m-d H:i:s', strtotime("-{$days_old} days"));

        return (int) $wpdb->query(
            $wpdb->prepare("DELETE FROM {$table} WHERE created_at < %s", $cutoff)
        );
    }
}
