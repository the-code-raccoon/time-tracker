import { describe, expect, it } from 'vitest';
import { canonicalTitle, classifyEvent, fixedCategory, remoteHash, UNTITLED } from './mapping.js';

const aliases = new Map([['gym', 'exercise']]);
const colours = { byColor: new Map([['7', 'leisure']]), defaultCategoryId: 'self-care' };
const base = { id: 'x', summary: 'Gym', start: { dateTime: '2026-10-05T09:00:00-04:00' }, end: { dateTime: '2026-10-05T10:00:00-04:00' } };

describe('mapping', () => {
  it('canonicalises titles', () => {
    expect(canonicalTitle(' GYM ', aliases)).toBe('exercise');
    expect(canonicalTitle(undefined, aliases)).toBe(UNTITLED);
    expect(canonicalTitle('x'.repeat(300), aliases)).toHaveLength(200);
  });

  it('maps colours to categories, with the default for no colour', () => {
    expect(classifyEvent({ ...base, colorId: '7' }, aliases, colours)).toMatchObject({ kind: 'entry', fields: { category_id: 'leisure' } });
    expect(classifyEvent(base, aliases, colours)).toMatchObject({ kind: 'entry', fields: { category_id: 'self-care', title: 'exercise', raw_title: 'Gym' } });
    expect(classifyEvent({ ...base, colorId: '3' }, aliases, colours)).toMatchObject({ kind: 'entry', fields: { category_id: null } });
  });

  it('lets a fixed title category win over the colour (NORM-7)', () => {
    const withTitles = { ...colours, byTitle: new Map([['exercise', 'exercise-cat']]) };
    expect(classifyEvent({ ...base, colorId: '7' }, aliases, withTitles)).toMatchObject({ kind: 'entry', fields: { title: 'exercise', category_id: 'exercise-cat' } });
  });

  it('matches title families by their first words, exact rules first (NORM-9)', () => {
    const rules = {
      byTitle: new Map([['jp - tutor', 'tutor-cat']]),
      byTitlePrefix: new Map([
        ['jp -', 'jp'],
        ['eat', 'food'],
        ['make + eat', 'food-made'],
        ['make', 'made'],
      ]),
    };
    expect(fixedCategory('jp - srs', rules)).toBe('jp');
    expect(fixedCategory('jp - srs + new vocab + anki', rules)).toBe('jp');
    expect(fixedCategory('jp -', rules)).toBe('jp');
    expect(fixedCategory('jp setup', rules)).toBeNull();
    expect(fixedCategory('jp', rules)).toBeNull();
    expect(fixedCategory('jp - tutor', rules)).toBe('tutor-cat'); // exact wins
    expect(fixedCategory('eat', rules)).toBe('food');
    expect(fixedCategory('eat snack', rules)).toBe('food');
    expect(fixedCategory('eating', rules)).toBeNull(); // whole words only
    expect(fixedCategory('make + eat lunch', rules)).toBe('food-made'); // longest prefix wins
    expect(fixedCategory('make short', rules)).toBe('made');
    expect(fixedCategory('chill', rules)).toBeNull();
    expect(fixedCategory('chill', {})).toBeNull();
  });

  it('lets a title family win over the colour (NORM-9)', () => {
    const withFamilies = { ...colours, byTitlePrefix: new Map([['jp -', 'jp']]) };
    const event = { ...base, summary: 'JP- Listening', colorId: '7' };
    expect(classifyEvent(event, aliases, withFamilies)).toMatchObject({ kind: 'entry', fields: { title: 'jp - listening', category_id: 'jp' } });
    expect(classifyEvent({ ...event, summary: 'jp setup' }, aliases, withFamilies)).toMatchObject({ kind: 'entry', fields: { category_id: 'leisure' } });
  });

  it('classifies cancelled, all-day and zero-length events', () => {
    expect(classifyEvent({ id: 'x', status: 'cancelled' }, aliases, colours)).toEqual({ kind: 'removed' });
    expect(classifyEvent({ ...base, start: { date: '2026-10-05' }, end: { date: '2026-10-06' } }, aliases, colours)).toEqual({ kind: 'skip', reason: 'all-day' });
    expect(classifyEvent({ ...base, end: base.start }, aliases, colours)).toEqual({ kind: 'skip', reason: 'zero-length' });
  });

  it('hashes only the fields the app uses', () => {
    expect(remoteHash({ ...base, updated: 'a' })).toBe(remoteHash({ ...base, updated: 'b' }));
    expect(remoteHash({ ...base, colorId: '7' })).not.toBe(remoteHash(base));
  });
});
