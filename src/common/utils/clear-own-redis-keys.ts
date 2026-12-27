const OWN_KEY_PATTERNS = ['rmnwv:*', 'ioraw:*', 'nmicro:*', 'bull:*'];

interface RedisKeys {
    scan(
        cursor: string,
        match: 'MATCH',
        pattern: string,
        count: 'COUNT',
        size: number,
    ): Promise<[string, string[]]>;
    unlink(...keys: string[]): Promise<number>;
}

// The database is shared with the Telegram bot, so FLUSHDB would erase its state as well.
export async function clearOwnRedisKeys(redis: RedisKeys): Promise<number> {
    let removed = 0;

    for (const pattern of OWN_KEY_PATTERNS) {
        let cursor = '0';
        do {
            const [next, keys] = await redis.scan(cursor, 'MATCH', pattern, 'COUNT', 1000);
            if (keys.length > 0) removed += await redis.unlink(...keys);
            cursor = next;
        } while (cursor !== '0');
    }

    return removed;
}
