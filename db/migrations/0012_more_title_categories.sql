-- NORM-9: more activities that always belong to one category, whatever colour their events have in Google. Taken from
-- the colours these titles have had in the calendar, most recent first (5,239 entries, Apr–Dec 2026). Applied on
-- import, as NORM-7 is. Hustling shares Google colour 6 with Japanese study, so without a rule a Hustling event is
-- imported as Japanese study.
--
-- A prefix rule covers a family of titles: the title itself and every title that continues after it with a space.
-- `jp -` covers `jp - srs` and `jp - listening (anime)`, but not `jp setup`. An exact rule wins over a prefix rule,
-- and a longer prefix over a shorter one. A title has one row, so it can't be both an exact rule and a prefix rule.
--
-- Rules apply to new events, and to an event whose title or colour is changed in Google. An event that is only moved
-- keeps its category, so a category picked in the app is not undone.
--
-- Categories are found by name: a rule whose category has been renamed is skipped. Every name was checked against the
-- production categories on 2026-12-05. Rules already in the table are kept as they are. This migration changes no
-- entry, so nothing is pushed to Google.
alter table title_categories add column prefix boolean not null default false;

insert into title_categories (title, category_id, prefix)
  select r.title, c.id, r.prefix
    from (values
      ('wake up',                           'Wake up',              false),
      ('wakeup',                            'Wake up',              false),
      ('eat',                               'Food',                 true),  -- eat snack, eat lunch, eat + anime…
      ('make + eat',                        'Food',                 true),  -- make + eat lunch, make + eat dinner…
      ('make breakfast + eat',              'Food',                 false),
      ('make lunch + eat',                  'Food',                 false),
      ('make dinner + eat',                 'Food',                 false),
      ('make snack',                        'Food',                 false),
      ('make coffee',                       'Food',                 false),
      ('jp -',                              'Japanese study',       true),  -- jp - srs, jp - writing, jp - anki…
      ('jp',                                'Japanese study',       false),
      ('jp srs',                            'Japanese study',       false),
      ('jp listening practice',             'Japanese study',       false),
      ('japanese',                          'Japanese study',       false),
      ('japanese lesson',                   'Japanese study',       false),
      ('marumori + srs',                    'Japanese study',       false),
      ('wanikani + kaniwani + marumori srs', 'Japanese study', false),
      ('hustling',                          'Hustling',             false),
      ('vibe coding',                       'Hustling',             false),
      ('vibe code',                         'Hustling',             false),
      ('product design',                    'Hustling',             false),
      ('claude misc',                       'Hustling',             false),
      ('stream',                            'Content / creative',   false),
      ('stream prep',                       'Content / creative',   false),
      ('make stream tools',                 'Content / creative',   false),
      ('make short',                        'Content / creative',   false),
      ('post short',                        'Content / creative',   false),
      ('upload short',                      'Content / creative',   false),
      ('shorts editing',                    'Content / creative',   false),
      ('editing',                           'Content / creative',   false),
      ('script writing',                    'Content / creative',   false),
      ('storyboard',                        'Content / creative',   false),
      ('livestream thumbnail',              'Content / creative',   false),
      ('livestream thumbnails',             'Content / creative',   false),
      ('livestream thumbnails + post',      'Content / creative',   false),
      ('make bgs',                          'Content / creative',   false),
      ('davinci optimizing',                'Content / creative',   false),
      ('read pjsk stories',                 'Content / creative',   false),
      ('read pjsk event stories',           'Content / creative',   false),
      ('summarize pjsk stories',            'Content / creative',   false),
      ('summarize pjsk event stories',      'Content / creative',   false),
      ('work on pjsk event story script',   'Content / creative',   false),
      ('pjsk event story summary',          'Content / creative',   true),  -- pjsk event story summary - make bg…
      ('chill',                             'Leisure',              false),
      ('pjsk',                              'Leisure',              false),  -- exact: `pjsk event story summary - …` is content
      ('pjsk - tiering',                    'Leisure',              false),
      ('tiering',                           'Leisure',              false),
      ('journal',                           'Leisure',              false),
      ('doomscroll',                        'Leisure',              false),
      ('doomscrolling',                     'Leisure',              false),
      ('read manga',                        'Leisure',              false),
      ('nap',                               'Leisure',              false),
      ('walk',                              'Leisure',              false),
      ('walking',                           'Leisure',              false),
      ('crk',                               'Leisure',              false),
      ('vrchat',                            'Leisure',              false),
      ('anime',                             'Leisure',              false),
      ('drawing',                           'Leisure',              false),
      ('work',                              'Work',                 false),
      ('metro',                             'Errands / outings',    false),
      ('grocery shopping',                  'Errands / outings',    true),  -- grocery shopping - metro…
      ('flea market',                       'Errands / outings',    false),
      ('bulk barn',                         'Errands / outings',    false),
      ('walk to office',                    'Errands / outings',    false),
      ('shower',                            'Self-care / logistics',false),
      ('unpack + shower',                   'Self-care / logistics',false),
      ('get ready for gym',                 'Self-care / logistics',false),
      ('put in contacts',                   'Self-care / logistics',false),
      ('make lunch',                        'Self-care / logistics',false),  -- unlike `make + eat lunch` (Food)
      ('make bread',                        'Self-care / logistics',false),
      ('dishes',                            'Self-care / logistics',false),
      ('meal prep',                         'Self-care / logistics',true),  -- meal prep - pack chicken…
      ('unpack',                            'Self-care / logistics',false)
    ) as r (title, category, prefix)
    join categories c on c.name = r.category
  on conflict (title) do nothing;
