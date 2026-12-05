-- NORM-9: more activities that always belong to one category, whatever colour their events have in Google. Taken from
-- the colours these titles have in the calendar (§2.1 and Nov–Dec 2026). Applied on import, as NORM-7 is.
--
-- A prefix rule covers a family of titles: the title itself and every title that continues after it with a space.
-- `jp -` covers `jp - srs` and `jp - listening (anime)`, but not `jp setup`. An exact rule wins over a prefix rule,
-- and a longer prefix over a shorter one.
--
-- Categories are found by name: a rule whose category has been renamed is skipped. Rules already in the table are
-- kept as they are. Existing entries are not changed, so nothing is pushed to Google.
alter table title_categories add column prefix boolean not null default false;

insert into title_categories (title, category_id, prefix)
  select r.title, c.id, r.prefix
    from (values
      ('wake up',                           'Wake up',               false),
      ('eat',                               'Food',                  true),  -- eat snack, eat lunch, eat pre-workout…
      ('make + eat',                        'Food',                  true),  -- make + eat lunch, make + eat dinner…
      ('jp -',                              'Japanese study',        true),  -- jp - srs, jp - writing, jp - anki…
      ('wanikani + kaniwani + marumori srs', 'Japanese study',       false),
      ('stream',                            'Content / creative',    false),
      ('stream prep',                       'Content / creative',    false),
      ('make stream tools',                 'Content / creative',    false),
      ('make short',                        'Content / creative',    false),
      ('storyboard',                        'Content / creative',    false),
      ('livestream thumbnail',              'Content / creative',    false),
      ('make bgs',                          'Content / creative',    false),
      ('chill',                             'Leisure',               false),
      ('pjsk',                              'Leisure',               false), -- exact: `pjsk event story summary - …` is not leisure
      ('journal',                           'Leisure',               false),
      ('doomscroll',                        'Leisure',               false),
      ('read manga',                        'Leisure',               false),
      ('tiering',                           'Leisure',               false),
      ('work',                              'Work',                  false),
      ('metro',                             'Errands / outings',     false),
      ('grocery shopping',                  'Errands / outings',     true),  -- grocery shopping - metro…
      ('flea market',                       'Errands / outings',     false),
      ('food psychotherapy',                'Health appointments',   false),
      ('shower',                            'Self-care / logistics', false),
      ('put in contacts',                   'Self-care / logistics', false),
      ('make lunch',                        'Self-care / logistics', false), -- unlike `make + eat lunch` (Food)
      ('meal prep',                         'Self-care / logistics', true),  -- meal prep - pack chicken…
      ('unpack',                            'Self-care / logistics', false)
    ) as r (title, category, prefix)
    join categories c on c.name = r.category
  on conflict (title) do nothing;
