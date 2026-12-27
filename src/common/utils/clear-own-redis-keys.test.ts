// A panel start must not erase the bot's keys in the shared Redis database. Run via:
//   npx ts-node --transpile-only -P tsconfig.json src/common/utils/clear-own-redis-keys.test.ts

import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

import { clearOwnRedisKeys } from './clear-own-redis-keys';

function fakeRedis(names: string[], pageSize = 2) {
    const keys = new Set(names);
    return {
        keys,
        async scan(cursor: string, _m: 'MATCH', pattern: string): Promise<[string, string[]]> {
            const all = names.slice(Number(cursor), Number(cursor) + pageSize);
            const next = Number(cursor) + pageSize;
            const prefix = pattern.slice(0, -1);
            return [
                next >= names.length ? '0' : String(next),
                all.filter((key) => keys.has(key) && key.startsWith(prefix)),
            ];
        },
        async unlink(...gone: string[]): Promise<number> {
            return gone.filter((key) => keys.delete(key)).length;
        },
    };
}

describe('clearOwnRedisKeys', () => {
    it('removes the cache, stream and queue keys of the panel over several pages', async () => {
        const redis = fakeRedis([
            'rmnwv::a',
            'other',
            'rmnwv:b',
            'ioraw:c',
            'x',
            'nmicro:d',
            'bull:usersJobs:1',
        ]);

        assert.equal(await clearOwnRedisKeys(redis), 5);
        assert.deepEqual([...redis.keys], ['other', 'x']);
    });

    it('keeps the keys of the bot', async () => {
        const names = ['taskiq', 'pending_payment_nudge', 'fsm:1:1:data', 'price_notice_done:a:b'];
        const redis = fakeRedis(names);

        assert.equal(await clearOwnRedisKeys(redis), 0);
        assert.deepEqual([...redis.keys], names);
    });
});
