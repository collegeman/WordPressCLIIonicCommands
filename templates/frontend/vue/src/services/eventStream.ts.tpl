export interface AppEvent {
  id: number;
  event_type: string;
  object_type: string;
  object_id: number;
  user_id: number;
  payload: Record<string, unknown>;
  created_at: string;
}

export type EventHandler = (event: AppEvent) => void;
export type ConnectionHandler = (connected: boolean) => void;

export interface EventStreamOptions {
  onEvent: EventHandler;
  onConnectionChange?: ConnectionHandler;
  pollFallbackInterval?: number;
  objectTypes?: string[];
}

export class EventStream {
  private eventSource: EventSource | null = null;
  private pollTimer: number | null = null;
  private lastEventTime: string;
  private options: EventStreamOptions;
  private usePolling = false;
  private sseFailCount = 0;
  private readonly MAX_SSE_FAILURES = 3;

  constructor(options: EventStreamOptions) {
    this.options = options;
    this.lastEventTime = new Date().toISOString();
  }

  start(): void {
    if (this.usePolling) {
      this.startPolling();
    } else {
      this.startSSE();
    }
  }

  stop(): void {
    if (this.eventSource) {
      this.eventSource.close();
      this.eventSource = null;
    }
    if (this.pollTimer) {
      clearInterval(this.pollTimer);
      this.pollTimer = null;
    }
    this.options.onConnectionChange?.(false);
  }

  private startSSE(): void {
    const wpApiUrl = (window as any).WP_API_URL || '/wp-json/';
    const nonce = (window as any).WP_NONCE || '';

    const baseUrl = wpApiUrl.startsWith('http')
      ? wpApiUrl
      : `${window.location.origin}${wpApiUrl}`;

    const url = new URL('{{PREFIX_LOWER}}/v1/events', baseUrl);
    url.searchParams.set('since', this.lastEventTime);
    url.searchParams.set('_wpnonce', nonce);

    if (this.options.objectTypes) {
      url.searchParams.set('types', this.options.objectTypes.join(','));
    }

    this.eventSource = new EventSource(url.toString(), {
      withCredentials: true,
    });

    this.eventSource.addEventListener('connected', () => {
      this.sseFailCount = 0;
      this.options.onConnectionChange?.(true);
    });

    this.eventSource.addEventListener('error', () => {
      this.sseFailCount++;
      this.options.onConnectionChange?.(false);

      if (this.sseFailCount >= this.MAX_SSE_FAILURES) {
        console.warn('SSE failed multiple times, falling back to polling');
        this.usePolling = true;
        this.eventSource?.close();
        this.eventSource = null;
        this.startPolling();
      }
    });

    // Listen for common event types
    const eventTypes = ['created', 'updated', 'deleted', 'trashed'];

    for (const type of eventTypes) {
      this.eventSource.addEventListener(type, (e: MessageEvent) => {
        const event: AppEvent = JSON.parse(e.data);
        this.lastEventTime = event.created_at;
        this.options.onEvent(event);
      });
    }
  }

  private startPolling(): void {
    const interval = this.options.pollFallbackInterval ?? 3000;

    const poll = async () => {
      try {
        const wpApiUrl = (window as any).WP_API_URL || '/wp-json/';
        const nonce = (window as any).WP_NONCE || '';

        const baseUrl = wpApiUrl.startsWith('http')
          ? wpApiUrl
          : `${window.location.origin}${wpApiUrl}`;

        const url = new URL('{{PREFIX_LOWER}}/v1/events', baseUrl);
        url.searchParams.set('since', this.lastEventTime);
        url.searchParams.set('_wpnonce', nonce);

        if (this.options.objectTypes) {
          url.searchParams.set('types', this.options.objectTypes.join(','));
        }

        const response = await fetch(url.toString(), {
          credentials: 'same-origin',
          headers: { 'X-WP-Nonce': nonce },
        });

        if (response.ok) {
          const data = await response.json();
          this.options.onConnectionChange?.(true);

          for (const event of data.events || []) {
            this.lastEventTime = event.created_at;
            this.options.onEvent(event);
          }
        }
      } catch (err) {
        console.error('Polling error:', err);
        this.options.onConnectionChange?.(false);
      }
    };

    poll();
    this.pollTimer = window.setInterval(poll, interval);
  }
}
