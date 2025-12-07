<?php

declare(strict_types=1);

namespace {{NAMESPACE}}\Events;

final class EventDispatcher {
    private static array $tracked_post_types = [];

    public static function register(): void {
        add_action('rest_after_insert_post', [self::class, 'handlePostInsert'], 10, 3);
        add_action('delete_post', [self::class, 'handlePostDelete'], 10, 2);
        add_action('wp_trash_post', [self::class, 'handlePostTrash']);
    }

    public static function trackPostType(string $post_type): void {
        self::$tracked_post_types[] = $post_type;
    }

    public static function handlePostInsert(\WP_Post $post, \WP_REST_Request $request, bool $creating): void {
        if (!in_array($post->post_type, self::$tracked_post_types, true)) {
            return;
        }

        $event_type = $creating ? 'created' : 'updated';

        EventStore::insert(
            $event_type,
            $post->post_type,
            $post->ID,
            get_current_user_id(),
            [
                'title' => $post->post_title,
                'status' => $post->post_status,
            ]
        );
    }

    public static function handlePostDelete(int $post_id, \WP_Post $post): void {
        if (!in_array($post->post_type, self::$tracked_post_types, true)) {
            return;
        }

        EventStore::insert(
            'deleted',
            $post->post_type,
            $post_id,
            get_current_user_id(),
            [
                'title' => $post->post_title,
            ]
        );
    }

    public static function handlePostTrash(int $post_id): void {
        $post = get_post($post_id);
        if (!$post || !in_array($post->post_type, self::$tracked_post_types, true)) {
            return;
        }

        EventStore::insert(
            'trashed',
            $post->post_type,
            $post_id,
            get_current_user_id(),
            [
                'title' => $post->post_title,
            ]
        );
    }

    public static function dispatch(string $event_type, string $object_type, int $object_id, array $payload = []): int {
        return EventStore::insert($event_type, $object_type, $object_id, get_current_user_id(), $payload);
    }
}
