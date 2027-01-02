# Changelog

## [22.15.0-rc.2] - 2027-01-02

### Added
- uploads are checked against e621's upload guidelines before anything is
  sent: too few tags, a missing source and DNP-related tags are pointed out,
  and "Simulate publish" shows the post as the server would judge it (#76)
- upload drafts: a filled upload form can be saved as a draft, the drafts
  box in the app bar resumes or deletes them, and an upload the server
  rejects for a reached upload limit is kept as a draft on its own (#76)
- an upload quota banner shows the remaining upload slots and leads to the
  pending posts (#76)

### Fixed
- the release workflow checks that the tag was pushed before it starts
  building; a tag created late by the workflow itself is refused by GitHub
  once master has moved on, which cost the previous release its run

## [22.15.0-rc.1] - 2027-01-02

### Added
- engaged readers get one small dialog asking for a GitHub star or a bug
  report — after a week and five launches, at most once every ninety days,
  never over an open page, and "Don't show again" is permanent (#70)
- comments, replies and forum posts keep drafts: a submit that fails saves
  the text, a history button in the editor lists the saved drafts with
  their time and restores them, and a submit that succeeds retires its
  draft again (#74, #76)
- a pool can be followed from its app bar: a tap subscribes (an inactive
  pool is kept as a bookmark), a long press switches notifications on or
  off, and following a pool lifts it from the denylist
- the subscriptions page has a mark-read button in its app bar that shows
  the unseen count and clears exactly the follows it counted
- the upload form takes tags through the tag input with suggestions, and
  strips negations, search metatags and duplicates before sending, naming
  what it dropped (#68)
- an export unlocked with its password can bring its saved logins back:
  the import asks whether to restore them (the answer is no unless you
  say otherwise), and a plain export never carries them

### Fixed
- downloads prove every resumed byte comes from the same file: a transfer
  that changes underneath is discarded and fetched again, a segmented
  transfer that answers an error falls back to the single stream, and a
  finished file is checked against its full length
- the api client spaces its request starts and backs off when the server
  asks for a pause, so tag lookups no longer arrive three at a time; a
  shared cancel token is counted per request, so one finished request no
  longer cancels its siblings
- the log file survives a failed write, no longer merges different errors
  into one line, records the failures of every page-backed list, keeps
  the stack trace of every warning, and redacts authorization headers,
  bearer tokens, api keys and passwords; the failures features used to
  swallow are written to the log
- on Android the local network permission is answered on every exit of its
  dialog and is not asked again within a session once refused; a proxy
  host in IPv6 form is understood; on iOS the backup exclusion covers the
  database's journal and staged import files and is reapplied when the
  app returns to the foreground
- DeepL translates to Traditional Chinese under the right code, translation
  keys are trimmed once for every engine, and an empty key no longer sends
  an authorization header
- a refused denylist sync no longer turns into an endless series of
  retries, and a queued account push keeps the fields a pull wrote while
  it waited
- the follow sync no longer overwrites a tally cleared or a title edited
  while it was running; an interactive favorite refreshes the favorites
  lists; history groups visits by the local day; a long translation
  splits without recomputing the whole text for every segment
- the follow editor names a failed update in the reader's language, a
  denylist edit that fails unexpectedly no longer reads as saved, and the
  follow background task is registered again after a failed attempt
- a cleared secure setting is not revived from disk by the next start; a
  misaligned resume in the installer restarts from the right offset; the
  task engine's api lane no longer stalls after an error; dates and
  registration times are shown in the local timezone; a reused video
  player gets the first-frame fallback and a failed open shows a failure
  card instead of an endless loader; the markup editor no longer crashes
  on a bold or quote tap without a selection; the login dialog can no
  longer lock its form forever; the report page no longer updates after
  it closed; the action sheet's old error timer no longer closes a retry

### Removed
- internals nothing ran: a query storage that was never wired in (the
  database schema drops its empty table), a legacy tag suggestion engine,
  a notification type never shown, and two dependencies no file imported

## [22.14.5] - 2026-12-31

### Fixed
- remote videos open through the player transport again: the network
  budget 22.14.2 raised to thirty seconds was written in milliseconds
  where mpv takes plain seconds, and the oversized value could not be
  applied at all — every open failed before a socket was even
  attempted, and every video took the app channel's full download
  before it would play (#71)

## [22.14.4] - 2026-12-31

### Fixed
- the Edge translation engine translates again: its endpoint answers
  with a text/plain content type, which the transport leaves
  undecoded, and the engine crashed reading the raw text as the array
  it expected — the engine has not worked since the endpoint switch.
  It now decodes the answer itself, and a body that is not the
  endpoint's own says what it is (#75)

## [22.14.3] - 2026-12-31

### Fixed
- reports finally reach the site: the server answers any request that
  carries account credentials on a bare html path with 401 before the
  report is even looked at, so every report failed — the client now
  posts to the .json route the credentials are accepted on, with the
  report reason in the form body instead of a request line (#77)
- a failed translation says what failed: the transport reports a cut
  handshake or a refused connection without any words of its own, and
  the engines printed "null" at the user instead — every engine now
  names the actual cause, and translation failures also land in the
  app log (#75)
- a video that fails to open gets a second opinion: the player's
  network stack is its own, and a host it cannot reach may still answer
  the app's download channel — a failed open probes that channel once
  and plays the media through it when it answers, the transport's own
  words about a failure are quoted in the app log, and a failed video
  stops re-loading in a storm on every rebuild (#71)

## [22.14.2] - 2026-12-29

### Fixed
- reports finally go through: the ticket endpoint answers a created
  report with a redirect, and the client was following it into the
  ticket's page — a path some devices refuse — instead of taking the
  redirect itself as the answer, so every report came back as failed
  (#77)
- the Edge translation engine works again: Microsoft retired the
  free auth endpoint it rode on, and the engine now speaks the
  tokenless endpoint that replaced it (#75)
- the translation engine list pins the built-in engine to the top,
  where it stays findable when an external engine breaks
- a fullscreen video keeps its rotation: the orientation lock no
  longer lets go on its own after the screen settles, so a landscape
  video stops snapping back upright — and the two sideways variants
  stay free to flip between (#72)
- videos load steadier on slow networks: the transport's network
  budget rose from five to thirty seconds, and a hardware decoder
  that hands off to software decoding — the video keeps playing —
  no longer trips the failure card (#71)

## [22.14.1] - 2026-12-28

### Changed
- the post editor's tag section opens straight into the preview: tags
  sit under category headings, every heading carries its own add
  button — the artist row is always there, so a post without an artist
  can gain one — and tags that were typed in can be removed straight
  from their chip, without switching to the raw editor
- tag chips in the editor render translated names like the ones on the
  post detail page, so a tag can be added by typing what it reads as

## [22.14.0] - 2026-12-28

Everything user-facing the 22.14.0 release candidates carried since
22.13.3, plus the follow-up fixes below.

### Added
- upload posts straight from the drawer: the sheet takes ratings, tags
  and sources, tracks progress, and reports each file's result
- collections read like a book: swipe through an entire pool with the
  reader remembering where you stopped
- follows gained subscription buckets — pools, artists, tag queries —
  and their pull-to-refresh now reports a failed sync instead of
  pretending it worked
- the downloads page split into a downloading tab and a local tab:
  finished downloads keep a copy on disk that can be shared or deleted
  individually or in one sweep, and removing one now asks first, with
  the file kept when you choose
- downloads run large files as four parallel resumable range segments,
  resume through If-Range with ETag/Last-Modified validators, reject
  content that changed or arrived truncated, and report progress,
  completion and failure as system notifications
- downloads stay out of the system gallery by default, with a per-file
  unhide that exports the original back
- settings search results are grouped by section
- the thumbnail quality tiers carry more headroom, and the high tier
  decodes grid stills from the full-size file
- fullscreen videos gained a two-layer anti-misclick lock — a floating
  lock button and a "disable swipe on fullscreen videos" setting — and
  the progress bar was redrawn to stay readable on bright videos

### Fixed
- a dead video decoder is reloaded from the carried position instead of
  flashing a failure card on the way back, mpv warnings no longer fail
  a video, and the mute control no longer appears for pseudo-track
  lists
- the TLS context keeps the system's trusted roots alongside the
  bundled ones, restoring certificate validation on networks that
  need both
- clearing the local cache touches only completed tasks' files
- the log redactor replaces unknown objects with a placeholder so
  models carrying auth headers cannot leak into logs

## [22.14.0-rc.5] - 2026-12-26

### Added
- signed-in users can upload local images and videos to the site from
  the drawer's new upload section: ratings, tags, sources, parent post
  and description fields, upload progress with cancel, and a note when
  the server queues a video for processing instead of a post
- collection detail pages gained a swipe reader that remembers the last
  post you reached and offers to resume there next time
- a "hide downloads from the gallery" setting keeps finished downloads
  in private app storage, so system galleries cannot index them; it is
  on by default and can be turned off under settings, interactions,
  downloads, while the local tab's unhide action exports single files
  back with their original names

- fullscreen videos gained a two-layer anti-misclick lock: a floating
  lock button freezes post swipes and hides every control until it is
  unlocked, and a new "disable swipe on fullscreen videos" setting
  applies the same protection automatically; the video progress bar
  was redrawn with a soft dark scrim and white controls
- download notifications speak the app's language with a dedicated
  status-bar icon, and removing a local cache entry asks first, with
  an option to keep the file on disk
- settings search results are grouped by section

### Changed
- single-stream downloads persist the server's ETag or Last-Modified
  validator and resume through If-Range: content that changed under a
  partial download is discarded instead of appended, and a response
  that arrives shorter than its own length fails the download instead
  of saving a truncated file
- the log redactor replaces unknown objects with a placeholder instead
  of printing them, so models carrying auth headers cannot leak into
  logs

### Fixed
- the mute control no longer appears for videos whose track list only
  carries the player's synthetic "auto" and "no" pseudo-tracks
- the TLS context keeps the system's trusted roots alongside the
  bundled ones, restoring certificate validation on networks that need
  both

## [22.14.0-rc.4] - 2026-12-25

### Changed
- restored the app icons on every platform to their pre-redesign artwork,
  from the launcher and splash screens to the store icons

## [22.14.0-rc.3] - 2026-12-24

### Added
- large downloads now run as four parallel range segments, each resumable
  on its own, and fall back to a single stream when a server ignores
  ranges mid-flight
- download progress, completion and failure surface as system
  notifications: the ongoing progress entry is withdrawn on cancel and on
  every terminal path, download ids live in a space apart from the follow
  notifications so neither can replace the other, and the permission
  prompt fires at most once per install and not at all for users who
  already declined notifications

### Changed
- clearing the local cache now touches only completed tasks' files

## [22.14.0-rc.2] - 2026-12-24

### Added
- finished downloads keep a copy on disk: the downloads page splits
  into a **downloading** tab — active, failed and now canceled tasks —
  and a **local** tab that lists the kept files with their size, a
  share that hands the file to the system, a delete that removes the
  copy together with its task, and a one-tap clear of the whole cache

### Changed
- the release watch tolerates twenty macOS pool starvation windows
  before giving up (the 22.14.0-rc.1 release needed eleven reruns)

## [22.14.0-rc.1] - 2026-12-23

### Added
- subscription management buckets follows into pools, artists and
  tag queries, with a chip row that counts each bucket (issue #5)
- downloads resume from a stable `.part` file across recoverable
  failures and cancels, and a download can report its progress
  through a local notification (Android 13+ shows one only once the
  POST_NOTIFICATIONS permission is granted)
- the thumbnail quality tiers carry more headroom, and the high tier
  decodes grid stills from the full-size file

### Fixed
- a video that failed under the fullscreen route no longer gets its
  dead decoder poked with seeks on the way back: the pool reloads it
  from the carried position, so returning to the page underneath
  comes back to the loading state instead of a flash of the failure
  card
- mpv property warnings no longer mark a video as failed, and the
  failure card's retry resumes from the last playback position

## [22.13.3] - 2026-12-21

### Added
- the comments page speaks the translation switch: its own translate
  button appears beside the reply button, and a failed translation
  says so on the page itself instead of failing silently

### Fixed
- the file type filter counts once whichever way it was set — its
  plain `type` tag or the group tokens it writes — so the filter
  button and the filter panel always agree
- a comments page that enables translation for only part of its texts
  still fetches its late arrivals while the global switch is off

### Changed
- the adaptive icon's monochrome layer redraws to match the
  foreground, with per-side insets so the mask no longer clips it

## [22.13.2] - 2026-12-20

### Added
- update downloads resume from where they stopped: an interrupted
  download keeps its partial file, and the next attempt continues from
  the byte it reached instead of starting over; a full partial that
  already proves its digest installs without any network at all

### Fixed
- cancelling the first save dialog of an encrypted desktop export no
  longer opens a second dialog and crash on its confirmation
- the cookie capture subframes must speak http or https: same-site
  frames may not downgrade to plain http, and the challenge's
  cloudflare frames must use https
- a failed streaming export closes its file handle, so a later export
  on windows is no longer blocked by a half-written file

### Changed
- a proven install file is remembered by its modification time, size
  and mode together

## [22.13.1] - 2026-12-20

### Added
- a settings tile explains the silence when notifications were denied,
  with the way to the system settings
- an optional strict mode restores the password-style keyboard for
  readers whose old keyboards ignore the incognito flag
- a cleartext http translation endpoint asks before it is saved, and
  the endpoint cache keys carry their path

### Fixed
- the hot query paths carry database indexes; a batched task-queue
  dedupe also fixes duplicate queue entries inside one batch
- translation failures are classified — network timeouts, refused
  credentials and spent quotas no longer retry text by text
- a page's translations release their texts when it closes, and the
  held answers respect a memory cap
- encrypted database exports stream to disk instead of holding the
  whole file in memory
- the cookie capture page allows only subframes of the challenge's own
  hosts
- every post display type names an offline first page for what it is
- a system back during onboarding walks a step backwards instead of
  leaving the app
- the secure display window flag rides the activity's first frame
  (LineageOS behaviour pending real-device confirmation)

### Changed
- the remaining hand-written strings moved into the translation
  workflow: all thirteen languages share the full interface
- vote buttons, the anonymous favorite heart, the pin backspace and
  the onboarding dots carry accessibility labels
- the big decodes run on their own isolates, and the favorites
  cleanup, the follow alias lookups and the id-list fetches run
  through bounded pools

## [22.13.0] - 2026-12-19

### Added
- videos remember where they stopped: playback resumes from its saved
  position, the seek bar previews the frame it scrubs toward, and the
  player takes gestures — the horizontal drag seeks, the edges drive
  brightness and volume, the center double-taps play, and holding
  boosts the speed (issues #46 and #47)
- a personalized home feed rides on order:recommended — the likes,
  follows, favorites and history rank the page on device
  (Discussion #34), with three recommendation modes, a filter that
  hides posts you already viewed, and followed artists feeding the
  ranking weights directly
- pool series grow a chapter bar with previous and next buttons that
  reads Roman and Chinese numerals (issues #50 and #66)
- the search bar opens a pasted post, pool or wiki link directly, and
  a plain post id (`#123`, `post:123` or a bare number) opens the post
- clipboard link detection: returning to the foreground holding an
  e621 link offers to open it (issue #32)
- the eye-care reminder grows a draggable countdown pill (issue #29)
  and a custom 10-120 minute interval with a rest card and a snooze
  (issue #45)
- pools join the denylist — `pool:<id>` hides a pool everywhere — and
  artists whose posts carry a trigger tag can be blocked on sight
  (issues #28 and #25)
- favorites get a one-tap cleaner for deleted or undisplayable posts,
  and a selection of posts gains a block action (issues #14 and #44)
- every post can carry a local note (issue #55), and local collections
  group posts by purpose (issue #56)
- the settings page gains search, and the about page's version tap
  opens a diagnostics page for bug reports
- the translate menu can switch engines for this page only and cancel
  in-flight translations; Microsoft Edge joins the engine list as a
  free, key-less engine and leads the picker
- forum topics can be created from the topics page — title, category
  and DText body (issue #62)
- translation asks for consent before it first sends page text to a
  third-party service

### Changed
- the eye-care countdown pill moves below the toolbar, and the overlay
  stops waking every second while the pill is hidden
- video scrubbing previews wait for a short pause before capturing a
  frame so dragging stays smooth, halve their budget on 32-bit
  devices, and the fullscreen orientation lock releases once the
  rotation settles so system auto-rotate keeps working while watching
- the video playback dialog builds when opened, and flipping the
  layout mirror settles for one relayout
- the followed-artist badge disappears where it says nothing new:
  inside pools and on single-artist searches (issue #65)

### Fixed
- the fullscreen orientation lock went out on every rebuild and wedged
  the orientation; it now goes out once, after the frame, and only a
  page that turned the screen hands it back
- the Google engine no longer garbles multi-text batches, machine
  translation leaves artist names alone, and every engine fails
  cleanly on unreachable hosts
- a failed first page retries the whole query across every list, and
  the browsing-history seeds of the recommendation profile are
  actually collected
- switching translation settings no longer lets old requests block the
  new configuration
- several async windows no longer touch dead widgets: the connection
  probe timer, the biometric lock, the post edit forms, the window
  frame and the translation disclaimer

## [22.13.0-rc.5] - 2026-12-18

### Added
- Microsoft Edge joins the engine list as a free, key-less translation
  engine and leads the picker
- forum topics can be created from the topics page — title, category
  and DText body (issue #62)
- translation asks for consent before it first sends page text to a
  third-party service, with a "don't show again" escape hatch

### Changed
- the eye-care countdown pill moves below the toolbar, and the overlay
  stops waking every second while the pill is hidden
- video scrubbing previews halve their frame and byte budget on
  32-bit Android devices
- the video playback dialog builds when opened, not on every bar
  rebuild

### Fixed
- the Google engine garbled multi-text batches into one answer; it now
  translates them one text at a time
- the connection probe timer kept running with no listener attached
- the biometric lock and the post edit forms could touch dead widgets
  after an await
- machine translation no longer mangles artist names on tags and post
  details
- all translation engines now fail cleanly on unreachable hosts instead
  of hanging on the OS TCP timeout

## [22.13.0-rc.4] - 2026-12-18

### Added
- the home feed answers a three-way recommendation mode — focused,
  balanced and explore — and a filter that hides posts you already
  viewed, both in a new recommendations settings section
- the eye-care reminder grows a custom interval (10-120 minutes), a
  rest card after each blink with a 5-minute snooze, and a countdown
  that no longer rounds back up after pausing (issue #45)
- the settings page gains search: every preference is reachable by
  typing, in Chinese or English
- tapping the version on the about page opens a diagnostics page with
  app, system, display and preference facts for bug reports
- the translate menu can switch engines for this page only, without
  touching the global setting, and can cancel in-flight translations

### Changed
- followed artists feed the engine's author weights directly, and
  every page of the feed blends top-ranked discovery posts under the
  mode's share

### Fixed
- the browsing-history seeds of the recommendation profile were never
  collected: a regex sent to a plain-text filter matched nothing, so
  history-based taste was silently missing
- a failed first page now retries the whole query instead of a no-op
  next-page call, across post, pool, comment, topic, reply, follow and
  history lists

## [22.13.0-rc.3] - 2026-12-17

### Added
- every post can carry a local note: a badge on the tile, a card on the
  detail page and a dialog from the post menu, all stored on the device
  and shared across accounts (issue #55)
- local collections group posts by purpose: create, rename and delete
  them from the favorites drawer, add posts one by one from the post
  menu or many at once from the selection bar (issue #56)
- pool chapters read Roman (`series_ch_IV`) and Chinese
  (`系列_第四章`) numerals, and a pool's description links to its
  neighbours become the prev/next chapter buttons when the name gives
  no chapter away (issue #66)

### Changed
- the followed-artist badge disappears inside pools and on
  single-artist searches, where it said nothing new (issue #65)
- the home feed is always personalized and blends a slice of top-ranked
  posts into every page so it cannot go stale, with followed artists
  weighted up and a quality floor against zero-score noise
- flipping the layout mirror switch settles for one relayout instead
  of one per tap

### Fixed
- switching translation settings no longer lets requests from the old
  configuration block the new one

## [22.13.0-rc.2] - 2026-12-16

### Added
- the search bar now understands more than tags: a pasted post, pool or
  wiki link opens it directly, a plain post id (`#123`, `post:123` or a
  bare 5-digit number) opens the post, and everything else stays a tag
  search
- clipboard link detection: when the app returns to the foreground
  holding an e621 link it did not copy itself, it offers to open it;
  the toggle lives in the interactions settings and defaults off on
  iOS, where every read raises the paste banner (issue #32)
- the eye-care overlay grows an optional countdown pill showing the
  time to the next blink; drag it anywhere on screen (issue #29)
- pools join the denylist: `pool:<id>` hides a pool everywhere, and
  the pool page and its prompt grow block and unblock actions
  (issue #28)
- artists whose posts carry a trigger tag (say `ai_generated`) can be
  blocked on sight: the trigger tags are editable in the trait
  settings and the discovered artists are listed beside them
  (issue #25)
- favorites get a one-tap cleaner: it scans the recent pages for
  deleted or undisplayable posts, removes them in one go and can undo
  (issue #14)
- a selection of posts gains a block action: confirm once and every
  selected post lands in the denylist as its own `id:` entry, with
  undo on the snackbar (issue #44)

### Fixed
- the artist-tag block discovers a whole page at once and writes the
  found artists back in one batch, instead of one settings write per
  post
- the selection block keeps the selection on a failed push so the
  batch can be retried, matching the download and favorite actions
- the invalid-favorites scan says so when it stopped at the page cap
  instead of passing for a full sweep, and it can be canceled
  mid-scan
- removed favorites that were already deleted note that they cannot
  be re-favorited, and the undo hides when nothing restorable remains

## [22.13.0-rc.1] - 2026-12-15

### Added
- videos remember where they stopped: a playback resumes from its saved
  position, the seek bar previews the frame it scrubs toward, and the
  finished ones stop counting (issue #46)
- the player takes gestures: the horizontal drag seeks, the left edge
  drags brightness, the right one volume, the center double-taps play,
  and a long press boosts the speed while it holds (issue #47)
- pool series grow a chapter bar: the previous and the next chapter of
  the same series sit at the bottom of the page (issue #50)
- a personalized feed rides on order:recommended — the likes, follows,
  favorites and history rank the page by their tags, entirely on
  device, falling back to rank while the profile is still cold
  (Discussion #34)

### Fixed
- the upright video bar balances: the timestamps flank the slider and
  the controls take their own centered row
- an explicit update re-check — the about page's pull and its version
  tile tap — reaches the network in debug builds, where the passive
  entry check stays silent
- the fullscreen page re-sent its orientation lock on every rebuild,
  which wedged the orientation after a device rotation; a lock now
  goes out once, after the frame, and only a page that turned the
  screen hands it back
- the recommended page answers the denylist master switch and the
  settings' personalized-recommendations switch, a seek drag measures
  from where it started instead of a moving playhead, the leaving
  fullscreen hands the window brightness back, and the route's
  progress subscriptions die with the route instead of filing the next
  video's positions under the old id

## [22.12.3] - 2026-12-15

### Changed
- the video bar carries two entries to one playback panel: the speed
  label stays beside the mute toggle and the video settings icon
  returns to the trailing group, both opening the combined
  speed-and-quality panel (a follow-up to issues #48 and #49)

### Added
- the denylist answers to a master switch on its page: off, the list
  stays editable data but nothing reads it — no post is hidden on any
  feed, subscription, pool or comment list, and no tag is marked
- a half-finished update install is noticed: the verified file is
  reused when its size and digest still prove themselves, a pending
  record reminds on startup and on every return to the foreground, and
  the reminder re-opens the install without any network
- the galleries claim a band of the screen edges back from the system's
  back gesture (the 200dp cap android grants, centered on the screen),
  so a page turn starts at the edge too; the vertical split stays
  untouched

### Fixed
- a prompt racing the app lock (the vote toast whose action pushes a
  page while the app backgrounds, a dialog open across the
  interruption) outlived the unlock; locking now dismisses the
  floating routes and the toasts
- the vote toast and every other snackbar wear the app's own surfaces
  instead of Material's inverse white
- a MyMemory answer that carries its quota refusal in the body of an
  HTTP 200 no longer renders the warning as the translation, and the
  quota refusal speaks the reader's language (issue #52's report)

### Security
- the favorite-history label no longer builds a regex from a
  server-provided username unescaped
- links and notification taps arriving while the app lock covers the
  screen open nothing behind it and switch no accounts
- a resumed update install re-proves the recorded file's size and
  digest before offering the install, and the desktop download path
  keeps even a crafted asset name inside its directory
- the android gradle wrapper leaves the CVE-affected 8.14 range
  (GHSA-586q-8676-p43g, GHSA-3cfg-jpcr-gfp3)

## [22.12.2] - 2026-12-15

### Added
- the player's speed and quality controls live in one panel now (issues
  #48, #49): the speed button on the bar — labelled with the current
  speed — opens a panel naming every speed from half to double beside
  the video qualities the fullscreen offers, replacing the tap-to-cycle
  control and the separate quality button

### Fixed
- the placeholder scheme survives the engine's own mangling (issue
  #59): the closing rune answers as the opening one, duplicate
  placeholders answer collapsed into one, a pair answers displaced
  from the content it held, and digit debris rides along. The restore
  drops the empty frame a displaced pair leaves instead of rendering
  the text outside it, keeps the opener the source placed when a tag
  answers twice, sweeps the debris hugging a stray rune, and the
  database forgets the rows the older restores wrote degenerate
  (schema 12) — every cached description and comment heals on the
  first page that shows it

## [22.12.1-rc.15] - 2026-12-14

### Fixed
- the placeholder scheme survives the engine's own mangling (issue
  #59): the closing rune answers as the opening one, duplicate
  placeholders answer collapsed into one, a pair answers displaced
  from the content it held, and digit debris rides along. The restore
  drops the empty frame a displaced pair leaves instead of rendering
  the text outside it, keeps the opener the source placed when a tag
  answers twice, sweeps the debris hugging a stray rune, and the
  database forgets the rows the older restores wrote degenerate
  (schema 12) — every cached description and comment heals on the
  first page that shows it

## [22.12.1-rc.14] - 2026-12-14

### Fixed
- an empty answer no longer shows as a blank and no longer rides into
  the cache: an engine that answers nothing gets the source text back
  (issue #57), a blank row an older version left behind is asked again
  on the first page that shows the text, and nothing an engine cannot
  translate is stored as a hole for the tag chips to swallow (issue
  #54)
- han text translates between the two chinese scripts: a simplified
  post reaches a traditional reader and the mirror — the shipped
  zh_Hant audience never saw a translation at all
- a failed batch of one no longer retries itself; the controller's own
  disposal retires the runs it holds; an allowance the engine spent
  answers once (deepl 456, azure 403, the llm 429s) instead of feeding
  the wall with refusals; the fallback retry rides transport failures
  only
- the page's own run defers off the build phase and the late texts it
  translates join the controller's registry — an engine or language
  wipe refetches them instead of stranding them on their originals;
  the failure notice only speaks where translations are showing
- [spoilers] and [section,expanded] pair up again; a tag an engine
  orphaned inside a code block stays the source's literal word; the
  spacing sweep rides the residue's own removal only; [color] and
  [sup]/[sub] nest through the depth cap; a truncated emoji costs one
  replacement character, not the post
- an invalidation landing mid-fetch still refetches; a success's own
  data decides whether another page exists; the connector reads both
  error families; the explicit id search asks for hidden posts; a
  denylist edit re-filters the open comment list; the children strip
  follows the verdicts that flip after the bulk answer
- a recycled player claims initialized only once its new video's first
  frame has rendered, and a post change in the gallery re-leases the
  new post's player at once — the watched video can no longer be
  stopped under the reader by a background prefetch
- the task's snackbar closes itself instead of whatever is current; an
  empty task renders an indeterminate bar; refresh controllers die
  with their lists; F5 refreshes the list on top only; a mouse wheel
  cannot finish a swipe-to-dismiss; an empty drawer builds;
  credentials carrying a plus parse again; follow progress stays
  within 0..1
- the release watch disables itself on the give-up paths, the asset
  count is derived from its own list, and the release metadata trio is
  gated at PR time

## [22.12.1-rc.13] - 2026-12-13

### Fixed
- an engine or language switch no longer strands a page that
  translates on its own: the wipe cleared the page's answers, and
  nothing re-ran them — the controller's own refetch only serves the
  texts registered with it, and a page behind the global switch-off
  keeps its texts to itself — so the page sat on its originals with
  its own switch still on, a state nothing but a page re-toggle
  would recover (issue #52). The controller now names its wipes, and
  a page that translates on its own re-runs its texts through the
  new engine the moment it learns its answers are gone
- the children strip's count now answers the per-post answers that
  its own fallback runs: a family whose bulk query failed falls back
  to one query per child, and a child that resolved under a verdict
  the strip already showed was counted only at the next unrelated
  rebuild — the count named a child the strip had already dropped
  until something else happened to pass by (issue #53)
- a translation run no longer announces its answers from beyond the
  grave: a controller torn down mid-run kept walking its batches,
  and the announcement between them asserted on the disposed
  controller's listeners; its answers land in the cache for whoever
  asks again, in silence

### Added
- a quote a translation engine swallowed the structure of comes
  back as a quote: the engine eats the opening tag's placeholder,
  the balancing used to drop the closing tag with it, and the quoted
  words read as the reply's own — the quote now re-opens at the
  paragraph its content ends in, so the reply's reader can tell the
  quoted words from the reply's own again (issue #41)
- the translation flows the reader reported carry real-route
  regression tests now: the comments route wired the way the app
  wires it, its answers seeded without a network, and the four
  switches that govern it — the global one, the page's own one, the
  comment category one, and the engine one — each proven to move
  the comments the reader is looking at

## [22.12.1-rc.12] - 2026-12-12

### Fixed
- the fullscreen rotation asks the video for its own shape: the post's
  metadata served as the only verdict, and it names the dimensions the
  file was stored under — a clip recorded sideways is stored wide and
  plays upright, so the screen locked the wrong way round for exactly
  the videos that need the turn, which read as rotation firing at
  random; the player's own display dimensions now re-lock the
  orientation and reshape the surface the moment it reports them, and
  the metadata serves only until it does
- the pagers keep their own drags out of the system gesture zones: a
  PageView claimed horizontal drags across its whole width, screen
  edges included — exactly where Android's gesture navigation keeps
  its back swipes — and the system stole such a drag mid-flight once
  it recognized its own gesture, so a page turn started at an edge
  moved, snapped back and left instead, paging near an edge reading
  as random; a drag that starts inside the system gesture insets now
  moves nothing of its own, the edges belong to the system and paging
  starts inboard, the same split the dismiss drag already had
- the fullscreen gallery stops rebuilding itself on every page turn:
  the video pool announced every lease release to every watcher, and
  each of the gallery's pages watches it for its own player, so every
  turn rebuilt every fullscreen frame — appbar, video bar and all —
  behind the swipe the reader was still watching; a release now wakes
  only the pages a refused player owes a retry to, and an eviction
  announces itself to the page that lost its player

### Added
- videos play at a chosen speed: the player bar carries a speed
  control next to the mute toggle that cycles half-speed to double,
  and the choice lands in the settings, so the next video opens at
  the same speed and the ones already playing follow it at once

## [22.12.1-rc.11] - 2026-12-12

### Fixed
- the children strip judges its family as a section: a child the
  denylist or the site itself removed used to collapse its own tile
  while the header, the strip and the divider stayed behind, so a post
  whose every child was hidden kept a blank band on the page and its
  count kept naming children nobody could see (issue #51); the
  section now resolves the family in one bulk query and shows only
  the children that pass the filter — the count names what is on
  screen, a family with nothing left to show leaves nothing behind,
  and a denied parent's row is gone the same way — while a family
  still resolving renders the children the cache already judged right
  away, holds a blank card only for each verdict still out, and a
  bulk query that cannot reach the site keeps those verdicts instead
  of bringing the blank band back

## [22.12.1-rc.10] - 2026-12-11

### Fixed
- a pull-to-refresh no longer spins the end-of-list loader during the
  refresh: the paged list's status never read the loading flag rc.9
  changed — it derives from the pages, the error and the has-next-page
  verdict alone, and a refetching state carries no verdict of its own,
  so the paging default turned every refresh into "the listing
  continues" and the list appended its next-page spinner — and fired
  the request behind it — below the old items (issue #42's second
  spinner, which outlived the rc.9 fix); a plain refetch reads as the
  end of the listing now, and the fresh success names the next page
  again when it lands
- the MyMemory engine stops refusing plain english slang: the source
  detector's marker words carried ten common ones only, and a comment
  like "shoulda been a lion smh" hit none of them, so the one engine
  that needs an explicit source language threw its refusal at the
  whole page the moment it was picked (issue #41: "mymemory cannot
  name a source language for this text", which came back after every
  restart too, until the comment was cached no more than the engine
  that errored on it); the markers carry the common function words
  now, and a pure latin text without any of them rides the same
  english fallback a text too short to judge always had — a
  mixed-script text is still refused out loud, and a source that
  meets its own target answers as itself instead of asking
- the translate switch answers what the page shows: behind a global
  off the page's own button claimed the translations its cache still
  held, so the first tap spent itself on a forced original nothing
  showed and turning a page on took two taps; and a page that had
  once turned itself on kept translating on its own after the global
  switch went off, its comments staying translated whatever the
  settings said, until the global switch turning off now returns such
  a page to following it (issue #41)
- the in-app updater's install button reaches the system installer
  again: the android handoff rode the biometrics channel since rc.8
  while the dart side kept speaking to the install channel, so a
  verified download met no handler and answered "the host does not
  install apks"; the installer discovery also stopped asking
  resolveActivity — package visibility hides installers from it on
  Android 11+ — and tries the intent instead, the way rc.7 already
  did

## [22.12.1-rc.9] - 2026-12-11

### Fixed
- the eye care reminder now counts down through short sessions: every
  trip to the background used to restart its whole interval, so a day
  of sessions shorter than twenty minutes never added up to a single
  blink; the countdown now freezes while the app is away and
  continues where it stopped (issue #45)
- a pull-to-refresh no longer spins a second loading indicator at the
  end of the list: a refresh keeps the old pages on screen and the
  refresh header already reports the fetch, but the paging layer also
  counted it as page loading, so the list's next-page spinner ran
  below the old items during every refresh (issue #42's one spinner
  above, one below)

## [22.12.1-rc.8] - 2026-12-11

### Fixed
- the in-app updater installs its own verified download again: the
  signature pre-check asked android for the downloaded apk's signer
  with a flag most versions only honor for installed packages — the
  archive came back with no signer at all, and the updater refused
  the download it had just verified as a forgery, so a reader on
  rc.6 or rc.7 could not update in-app at all (issue #41's report);
  the check now asks with both flags and reads the legacy signer
  array the old versions fill, and the certificates themselves never
  changed — every release this far carries the same key

## [22.12.1-rc.7] - 2026-12-11

### Added
- the home page's filter drawer carries the page jump the search page
  and the pools keep: the footer's own control hides behind the list's
  infinite scrolling, and the home mix had no reachable jump at all
- a tile whose artist is on the follow list wears an amber star beside
  the file-type tag, one quiet read per tile and never a watch (issue
  #26's grids' half); the about page's version number copies on a tap
  (issue #38); and an install failure offers the retry of the install
  itself before the re-download that throws the bytes away

### Fixed
- translation follows the reader through every change of mind:
  turning the switch on, picking another engine, or switching the
  app's language re-ran nothing — the pages re-registered texts they
  had already registered, and only fresh texts ever moved, so a
  reader was left holding originals until a page that had never
  shown them was opened, or the app was killed; the switch, the
  engine and the language each re-run what the pages still hold now
  (issue #41)
- a translated quote no longer bleeds its syntax: an engine that ate
  a quote tag's placeholder left its partner stranded, and a bare
  [/quote] rendered as literal text; the orphaned tags of every
  paired family — quote, section, spoiler, code — are dropped with
  their lost partner, and the content stays inline, translation and
  all (issue #41)

## [22.12.1-rc.6] - 2026-12-10

### Fixed
- the in-app updater finishes and hands off to the installer on
  android: the install call had never reached the host — the dart
  side spoke to one method channel while the kotlin side listened
  on another, since the feature was born — and the completion
  waited for a close event some networks never deliver; the
  download now completes the moment its bytes arrive, an explicit
  cancel token closes the connection even on success, a stalled
  transfer gives up after sixty quiet seconds instead of ten
  minutes, the bytes land under a temporary name and take the real
  one only after the digest passes, a size that disagrees with the
  release is refused outright, and the install button appears with
  the verification, not with the last chunk (issue #37 — the first
  version carrying the fix)
- users on rc.5 and earlier cannot reach this release through the
  in-app updater on android — the defect lives in every earlier
  version; installing the apk from this release page over the old
  app keeps every setting (same signing key), and once updated,
  the in-app updater works again from this release on
- a text that mixes two scripts is refused out loud instead of
  half-translated: the script census runs before kana or han can
  claim the text alone, so a chinese post quoting a russian line
  reads as unclassified while kana+han and han+latin writing facts
  stay legal merges
- the mymemory engine no longer guesses english for an automatic
  source it can name: the detector's verdict rides the request,
  and a text too short to judge keeps the honest english fallback
- the translation cache no longer inherits a long post's own
  digits: the residue sweep only takes what a swallowed
  square-bracket tag can leave, because every textile marker
  consumed an index too
- a dictionary part-of-speech label only comes off a
  dictionary-shaped answer: the dot must be followed by CJK, and
  the fullwidth-bracket pinyin guide joins the square one
- the entity table carries the typographic set, so a quote or dash
  survives a translation round trip
- the tile's corner mark wears a semantics label in the thirteen
  locales, a black45 mask that holds its 3:1 against a white
  thumbnail, and a 20px icon so a narrow tile never clips it

## [22.12.1-rc.5] - 2026-12-10

### Fixed
- a text that mixes two scripts is translated whole: one source
  language cannot name two scripts — an english text quoting a
  sanskrit line rode sl=en and the engine left the sanskrit standing —
  so such a text now reads as unclassified and the batch rides auto,
  the engine resolving each part on its own
- a bare url in a translation no longer swallows the words that butt
  against it into the link: the body stops at the first non-ascii
  character, where a real url ends anyway
- the mymemory engine no longer reads the dictionary entry for its
  answer: a chinese-target answer's part-of-speech label (n.武器) or
  numbered pinyin guide (音符 [yin1 fu2]) is stripped before it
  reaches the screen; every other language pair keeps its text
  verbatim
- a heading or list marker (h2., * ) in a translated text no longer
  loses its shape to the engine: the markers ride placeholders and
  come back intact, and a marker no longer makes room for a tag an
  engine invented

### Added
- a tile wears the reader's own marks on its corner: an orange check
  for the upvote, a heart for the favorite, riding beside the
  file-type tag; a post without either mark wears nothing

## [22.12.1-rc.4] - 2026-12-10

### Fixed
- the in-app updater finishes when its bytes do: a proxied delivery
  that dropped the connection close left the bar at 100% with the
  dialog stuck on downloading — the served content length now ends the
  download, and the digest check stays the arbiter of what installs
- the update dialog's progress bar wears the brand amber on a track
  the dark themes keep visible
- a failed refresh after a search reached its end no longer shows a
  load-failed footer whose retry never worked: the mapping claimed a
  next page in every non-success state
- a simplified-chinese reader's translations come back simplified:
  the bundled engine's bare zh target left the script to the server,
  which answered traditional
- a translation no longer shows html escapes where the character
  belonged (it&apos;s reads as it's)

### Added
- a text longer than the engine's byte limit rides as sentence
  segments under one protector — a placeholder never breaks — and
  joins back into one answer

## [22.12.1-rc.3] - 2026-12-09

### Added
- an eye care reminder blinks a dark mask over the app every twenty
  minutes of foreground use — hidden time does not count, every touch
  passes through, the lids ease open instead of cutting to black, and
  a toggle in the appearance settings turns the whole thing off (on
  by default, because the request asked for one that could be turned
  off)
- the blacklist page wears a robot button that adds the site's
  canonical ai_generated and ai_assisted tags in one tap — the two
  entries the word "ai" never matched on its own

### Fixed
- the denylist hides its posts everywhere: the lists already dropped
  them, but the detail image area's block placeholder, the fallback
  loading page's blacklisted notice and the relation previews' block
  cards still announced what they hid — all three now render nothing
  at all, and the two unused notice strings left the thirteen locales
- a followed artist's name on the post page carries a star beside it,
  read once per row from the follow table; a live watch per artist row
  held stream queries open for as long as the page stood, which held
  the shared database hostage at close

## [22.12.1-rc.2] - 2026-12-09

### Fixed
- an in-app update's download no longer stalls at 100%: the updater's
  transport rode the cronet engine's response stream, whose completion
  event never reached dart on android — the bar filled, the dialog
  never left "downloading", no install button appeared and the system
  installer never opened. The download now rides the dart http stack
  like every other large download in the app; the sha256 and signature
  verification chain is unchanged
- the update dialog's progress stats split into a count line and a
  speed line: one long run wrapped at the widest word on a scaled
  font and pushed the cancel row far below the bar, which read as the
  dialog coming apart

## [22.12.1-rc.1] - 2026-12-09

### Fixed
- switching accounts no longer reads as offline: a retried query
  against the switched-away account's already-closed connection was
  classified as a network failure because the fixed "connection
  closed" message rides a different field than the classifier read,
  so the offline banner stayed up with nothing to clear it
- a translation run cancelled by its reader stops its request on the
  wire: flipping the page's switch off, changing the language or the
  engine, or closing the page cancels the in-flight request itself —
  its connection, its quota window and the reader's data plan —
  instead of letting it finish out of sight
- the post page's translation switch off covers the comments: the
  comments route a post opens follows the post page's switch, and the
  per-part switches in the page's menu read off behind it so the menu
  agrees with the page
- an anonymous reader's vote or favorite tap answers with a login
  hint and the identity picker instead of silence
- the translate button wears the translate glyph, and a followed
  artist's tile carries a star beside the name

## [22.12.0] - 2026-12-08

The translation feature graduates from its beta flag, and the release
line since 22.11.4 lands as one stable version.

### Added
- post and comment translation through eight engines: the bundled
  google engine, deepl, libretranslate, gemini, microsoft, glm,
  mymemory and any openai-compatible endpoint — with per-page switches
  for descriptions, comments and tag labels, a settings master switch
  that gates them all, and a machine-translation disclaimer
- in-app updates on every platform but iOS: the update dialog checks,
  downloads and installs the next version
- the media file cache holds itself to a budget the user picks in the
  settings, and a per-post block action joins the share and browse
  ones

### Fixed
- the bundled google engine survives its primary endpoint rate
  limiting a whole network range: a failed request retries on a
  fallback endpoint with its own quota
- an engine that eats a placeholder's runes no longer leaves its index
  digit on the screen in front of a quote block
- pool pages offer a page jump again, and the page jump prompt guards
  against double taps and out-of-range pages
- a security sweep of the dependency tree, and the release pipeline
  links against the libraries the linux build needs

## [22.12.0-rc.9] - 2026-12-08

### Added
- the translation settings answer their master switch: everything
  below it — the part toggles, the engine picker and its fields, the
  dictionary import — dims and locks while translations are off, and
  comes back exactly as it was left when the switch flips on
- the translation section carries a machine-translation disclaimer:
  the words under an original text are a machine's guess, not a
  replacement for it

### Fixed
- pool pages offer a page jump again: their context drawer lost it
  when the drawer was rebuilt, and a pool longer than a screen had no
  reachable jump at all — the footer's own hides behind infinite
  scrolling, the same reason the posts search keeps a drawer copy
## [22.12.0-rc.8] - 2026-12-08

### Added
- in-app updates on every platform but iOS: the update dialog now
  downloads the release package itself, verifies it against GitHub's
  own sha256 asset digest and — on Android, additionally against the
  running app's signing certificate — before the system installer
  opens; desktops get the same download and verification, and iOS
  keeps its store link
- the identity form warns before sending a username and api key to a
  plaintext http:// host: the credentials would cross the network
  readable by anyone on the path

### Security
- a crafted database import can no longer smuggle content through the
  migration window (its triggers are dropped before the database is
  even opened) or preload poisoned translation, tag dictionary and
  query cache tables — they are emptied on import like the file cache
  always was
- encrypted database exports now derive their key with 600,000 PBKDF2
  iterations per current OWASP guidance; exports written before the
  bump stay readable, and a too-short export password is refused up
  front instead of silently producing a weakly keyed file
- the translation engine's api key moved from plain preferences into
  the platform's secure storage (Keystore/Keychain); the plain copy is
  migrated away once on boot
- chat translation prompts fence every text with delimiters, so a
  post that reads "ignore the instructions above" cannot pose as a
  prompt line; translations that grow tags the original never carried
  (a crafted link, say) have them stripped instead of rendered

### Fixed
- deeply nested inline markup (ten thousand stacked [b]s) degrades to
  plain text instead of exhausting the parser's stack, like block
  markup already did
- the import dialogs refuse oversized files (8 MiB for a tag
  dictionary, 256 MiB for a database) instead of buffering them whole
- in-app links whose host is not one of the app's sites open in the
  browser instead of matching an in-app route by path alone
- the updater no longer offers releases whose asset list is unknown
  (the Atom fallback) as platform updates
- the user page's pool/artist/wiki/note edit counts, upload karma,
  upload slots, feedback, permissions and status rows speak the app's
  language instead of hardcoded English
- the wide detail page's sidebar shows the translation error notice
  the narrow layout always had

## [22.12.0-rc.7+259] - 2026-12-07

### Added
- the translation settings split their parts: the descriptions, the
  comments and the tag labels each carry their own default switch,
  and a page's own menu flips its parts over them — the page's
  switches answer on their own now, whether the global one is on or
  off
- MyMemory lifts its daily quota tenfold behind a contact email: the
  engine's own settings field carries the address, and anonymous use
  keeps its five thousand characters a day

### Fixed
- the translation switch no longer chains: turning the global switch
  off keeps a page's own translations, and a page's part switches
  translate on their own while the global switch stays off
- the global switch turning on translates what the screens still
  show, not everything the session ever registered — the anonymous
  daily quota of a one-segment engine survives the flip now
- a page's labels register together: one request carries what a
  whole frame of them used to spend one request each on
- an exhausted MyMemory quota stops the run it exhausted: the
  refusals that followed it no longer spend the rest of the day, and
  both of the service's refusal shapes read the same message
- the batcher counts UTF-8 bytes, not characters: a long CJK
  description no longer overflows the engines' wire limits
- a batch's source language rides the detector's verdict — the
  MyMemory engine no longer hardcodes english behind an automatic
  source, so a french or japanese post translates from its own
  language
- a chat model that refuses a text no longer caches its apology as
  the translation: the refusal reads as a failure, the prompt stands
  up for the quoted material, and the earlier engines' caches start
  over under a new key
- the artist line, the reply page's title and the search tile's
  artist label ride the tag label translations; the report and flag
  forms keep the app's own words untranslated

## [22.12.0-rc.6] - 2026-12-07

### Added
- MyMemory joins the engine list: a translation memory that answers
  anonymously for free, with a daily quota per ip address — the
  engine a reader picks when they cannot register anywhere at all

### Fixed
- the like bar, the artist line, the deletion notice and the
  description ride the narrow detail page again (a wide-layout
  change once dropped that whole section from phones), and the
  image display's late progress timer no longer outlives the page
- both pool pages carry the denylist badge on their context drawer
  button, the way the posts search does: the count of hidden posts
  lights up in the top corner

## [22.12.0-rc.5] - 2026-12-07

### Added
- the translation settings name the engines whose api key is
  optional, and the GLM engine's key field carries a note that a
  free Zhipu account key is all it needs

### Fixed
- the user page carries its localized titles and info labels again
  (About, Commission, Info, and the id/joined/rank/posts/edits/
  favorites/comments/forum rows), the relation sections say their
  "see all" in the app's language, and every list footer's retry
  button does too
- a GLM engine without its key no longer fails with a bare "the api
  key is empty": it names the free registration the engine needs

## [22.12.0-rc.4] - 2026-12-07

### Added
- the page's translate button opens a menu now: beside the page's
  own switch, the descriptions, the comments and the tag labels each
  carry their own — a reader keeps the comment section or the tags in
  the original while the rest of the page translates
- a failed translation names itself under the post, in two lines,
  with the whole message behind a long press

### Fixed
- the favorite heart sits beside the vote controls again, as one
  heart: the button answers its tap (the wrapper that ate it is
  gone) and the count rides beside it the way the feed tiles show it
- a half-translated page is whole again: an engine that merges or
  swallows some texts of a batch used to cost the whole batch its
  answers, and every label in it stayed untranslated — a failed
  batch now asks each of its texts on its own
- switching accounts no longer shows the offline banner: the
  cancelled requests of the switched-away account read as
  cancellations now, and their stored pages stay instead of a
  failure that never happened
- blocking a tag reaches both ends of the account: e926 and e621
  share one, and the blacklist mirrors onto the other identity of
  the same username, whose account id the app finally stores
- the comment and reply lists carry their localized empty and error
  states again

## [22.12.0-rc.3] - 2026-12-07

### Added
- a block action beside the share and browse ones on a post's own
  menu, in the detail view and the fullscreen gallery alike: the
  reader picks tags from the post, the account denylist takes them,
  and the same trait update still works while signed out
- the fullscreen gallery now refuses a blacklisted relation the way
  the feed does — a show button no longer sits on a post the reader
  blocked

### Fixed
- the translate toggle is the only floating button on a post's page
  and carries a subtitles glyph, while the favorite heart that used
  to float beside it sits with the vote controls now, where the
  thumb finds it without covering the art
- a half-configured engine no longer silently answers as the bundled
  google one: the settings surface the picked engine's own
  configuration error, microsoft errors carry the structured details
  azure answered with, and a region field rides the key for the
  accounts that need one
- a translation run that a later run replaced can no longer clear
  the replacement's reservations or leave its spinner stranded
- every byte count reads in one set of units — b, kib, mib and gib —
  from the cache budget to the transfer totals, the cache settings
  name the platform a fresh install starts on, and a stored
  automatic pick migrates onto the platform's own budget
## [22.12.0-rc.2] - 2026-12-06

### Added
- four more translation engines beside the bundled one — deepl,
  libretranslate, gemini and microsoft each behind their own key or
  endpoint, and glm, the free flash model of zhipu's open platform,
  for readers behind the great firewall with nothing but a free
  account key
- a translate toggle beside the like button on a post's own page: it
  turns the page's texts into the reader's language without the
  settings' global switch, and back
- the page translations reach further: every read-only piece of dtext
  — a description, a comment, a pool's blurb, a forum post and its
  replies — joins the switch it sits under on its own, and the plain
  labels — a post's tags, a pool's name, a topic's title — ride the
  same flow through a translatable label, while a search still runs
  on the raw tag under a translated one
- a 512 mb tier for the media file cache, whose picker now opens
  scrolled to the size in place instead of at its top

### Fixed
- a mangled tag no longer reads as tofu: an engine may pad a
  translation's tag placeholders with spaces, escape their runes into
  numeric references or swap them, and the restore unescapes what it
  can, matches the rest with room to spare and drops what is beyond
  repair
- a timeline over more than forty followed tags no longer ends on a
  chunk of tags with nothing left: a page now spans every chunk's own
  page of the same site page, so the timeline only ends when every
  chunk did
- two overlapping translation runs no longer ask the engine twice for
  the same text, and the translating state no longer drops with the
  first of two answers
- a proxy published under a .local hostname now asks for android 17's
  local network permission instead of failing without an explanation
## [22.12.0-rc.1] - 2026-12-06

### Added
- the media file cache holds itself to a budget the user picks in the
  settings: the automatic tier keeps the platform split the performance
  research prescribed (a quarter of the desktop budget on phones),
  explicit tiers pin it, a smaller budget frees its over-budget tail at
  once instead of waiting for the store's next cleanup, and the new
  storage section names the cache's current size and empties it on
  request with the freed size reported back
- a beta on-demand translation of a post's description and comments
  into the app's language: the switch lives in the settings (the
  feature is a beta, so a page's app bar never held it), the bundled
  google engine rides the app's proxy-aware client while a
  user-configured openai-compatible endpoint covers ollama and
  self-hosted models with no model shipped in the apk, the markup
  never reaches an engine unprotected (dtext tags travel as
  placeholders and are put back after the answer), every page's texts
  leave as one batched request cached in the database by engine and
  language, and the user's own tag descriptions import from a json
  file next to the bundled dictionaries
## [22.11.4] - 2026-12-05

### Fixed
- importing a backup that opted into carrying browsing history and
  subscriptions wiped both before the import ever installed them: the
  staging sanitize ran with its all-false default selection, and the
  data was gone the moment the file was picked. Staging now sanitizes
  with history and follows kept, while logins stay stripped as they
  always were
- a blacklist line holding only a lone - or ~ matched every post on
  the site: it passed the blank-line and comment guards, lost its only
  token to the prefix parser, and survived as a denier with nothing
  left to deny by. A line with neither a required nor an optional
  token is now treated like a blank line
- the lock screen re-verified guesses typed during a running
  verification the moment its verdict landed, moving twice the guesses
  the backoff exists to throttle: the buffered presses now wait out
  the cooldown they triggered before they replay
- the fingerprint prompt never appeared when the app cold-started
  straight into the pin lock: the sensor probe lands after the first
  frame, and the prompt scheduled in initState missed the rebuild that
  carried it. The pad now prompts once when the sensor turns ready,
  and stands down when typing has already begun
- a host that accepted the connection probe but never answered held
  the probe open forever: the timeout only bounded the TCP handshake,
  the checking guard never fell, and every later probe cycle silently
  retired until the app restarted. The response wait is bounded too
  now, and a missed deadline reads as offline like every other
  transport failure
- two cache managers racing the first download of one file crashed
  with an ArgumentError when the loser's row came up for update: its
  plain insert degraded into an id-less object on the unique index.
  The insert now upserts on that index and hands back the surviving
  row's id

### Added
- the release carries an iOS 14 build again: the flutter 3.47 engine
  raised the app's minimum to iOS 15, which stranded older devices on
  the last 3.44 build. A separate support line builds from a pinned
  3.44 toolchain and ships as e1547-ios14.ipa alongside the main
  packages, so installs on iOS 14 stay possible without holding the
  whole app back

## [22.11.3] - 2026-11-28

### Fixed
- scrolling fast to the end of a long search loaded every thumbnail the
  fling swept past instead of only the tiles it landed on: the lazy
  viewport builds each tile it flies over, and every one of them started
  its download and decode the moment it mounted, crowding the bandwidth
  and the decoders with pixels nobody was looking at and delaying the
  tiles under the resting finger. Tiles now mount behind a settle gate
  that reads the framework's own deferred-loading heuristic — scroll
  velocity above the screen's physical pixel length — and shows their
  placeholder without starting an image stream; a tile the fling destroys
  as it passes never loads at all, one the fling deposits in the resting
  viewport loads the moment the velocity drops, and slow drags stay below
  the threshold so browsing keeps rendering what it passes. The posts
  grid, its comic and feed variants and the pool covers all ride the gate

## [22.11.2] - 2026-11-27

### Fixed
- e621 thumbnails and full images stopped loading on android 7 with the
  broken-image placeholder everywhere while e926 kept working: cloudflare
  rotated the static1.e621.net certificate to a Let's Encrypt chain on
  november 18, and android 7's system CA store predates ISRG Root X1 —
  the root Let's Encrypt chains to — so the cronet engine rejected every
  media request with ERR_CERT_AUTHORITY_INVALID (the api host still
  serves a Google Trust Services chain, which is why only the media
  hosts broke). The app now bundles the current set of public root
  certificates and validates media and download requests against it on
  the dart http stack, so this and future certificate-authority
  rotations cannot break media loading again; nothing about validation
  is loosened, the trust store is simply current
- downloads hit the same frozen-store wall as thumbnails; they validate
  against the bundled roots now too

## [22.11.1] - 2026-11-27

### Fixed
- the screen could still sleep mid-playback: closing the fullscreen
  player released the global screen-wake flag while the detail page
  underneath kept playing the same video, and that page's state
  subscription never re-fires for a state that did not change. The
  flag now re-arms while a surviving lease is still playing, the
  recycled-route paths hand their claim over the same careful way,
  and a route the pool refused no longer leaves the flag latched
- completing a download could crash debug builds: the task's progress
  notifier was disposed while its tile still held a subscription to
  it; the disposal now waits for the frame that unsubscribes
- disposing the download controller could die on the documented cronet
  close race instead of finishing its teardown; the close is guarded
  now, matching the shutdown path every other client uses
- a sanitized database export could still ship a logged-in account:
  a row whose headers were already fully exportable kept its username,
  so the phantom account survived on that path too. The username clears
  for every credential row now, whatever its headers look like
- a crashed export or import left a decrypted, credential-bearing
  database in the temporary directory with nothing to clean it up; the
  boot sequence sweeps the leftover names before anything can read them

### Changed
- the pools and forum screens carry no hardcoded english anymore:
  page titles, empty and error states are translated, and the pools
  page gets its own title string
- 73 translation fixes across the thirteen languages: italian gets its
  pool terms unified on "collezione" and its forum categories
  translated, the french interface settles on the vous-form everywhere,
  korean unifies the post word, vietnamese aligns its pool and post
  vocabulary with the words its own screens already use, the spanish
  and portuguese download prompts regain their pronouns, and the
  simplified/traditional chinese export texts read naturally again
- avatars, history thumbnails, pool covers and task previews decode at
  their display size instead of the full sample resolution — a
  comment page's avatars alone drop from megabytes of bitmap cache to
  a fraction — and the fullscreen video bar coalesces its buffering
  updates so seeks keep their frame budget

## [22.11.0] - 2026-11-27

### Fixed
- repeatedly switching accounts or hosts froze the app on a loading
  ring: every switch disposed a client and a media cache whose engine
  shutdown raced the requests it was still retiring — an uncaught
  IllegalStateException that broke the provider tree mid-build, and
  the cache provider, hanging off the client, blew up with a
  ProviderNotFoundException behind it. The shutdown now drains its
  cancellations before closing the engine, a surviving race is
  swallowed by the disposal, and the cache hangs off the storage so a
  switch no longer rebuilds it at all
- playing a video no longer lets the device sleep: the player's
  built-in wakelock failed silently on aggressive power management
  (MIUI), so the screen flag was never set. Playback now keeps the
  screen awake explicitly, and a platform refusal logs itself
- the fullscreen video bar no longer squeezes its timestamps, slider
  and buttons into slivers in portrait: below the width they need,
  the slider takes its own row and the controls keep one

### Added
- database exports choose what they carry — logins (api keys),
  browsing history and subscriptions — instead of always stripping
  the logins. Logins travel only inside an encrypted file: the export
  stays locked until a password is set, so an exported key can never
  become a ghost account on the importing device
- every interface string now ships translated in all thirteen app
  languages; the ten locales that carried english placeholders are
  filled in, with terms aligned to each locale's existing wording
- dropped the redundant cupertino_http dependency: the native dio
  adapter pulls it in transitively, exactly like its cronet twin

## [22.10.1] - 2026-11-27


### Fixed
- importing a sanitized database no longer leaves behind a phantom
  logged-in account: stripped credentials used to keep the username,
  showing an account whose every vote, favorite and comment the server
  silently bounced with 403 InvalidAuthenticityToken. The identity is
  now honestly signed out when an anonymous row for its host does not
  exist yet
- importing a sanitized database no longer drops the account's data
  when a host carries both an anonymous identity and a logged-in one:
  the follow, history and task rows hang off the identity that gets
  removed, and were left dangling for the orphan sweep to take. The
  account's data now moves onto the surviving anonymous identity
  before the credential row goes, and two accounts on one host merge
  into the first slot the same way
- the subscriptions page no longer reports phantom new posts after
  every restart, and its grid no longer stutters while it scrolls
  (a page-visit connector wrote stale previews as fresh visits, and
  every follow-table emission re-triggered a full sync that re-decoded
  every cover thumbnail)
- closing the media cache or the update checker while a download was
  still running crashed the app with an uncaught IllegalStateException:
  the cronet engine behind the android network stack refuses to shut
  down with running requests. Every dio now cancels its in-flight
  requests before its engine closes
- the drawer's home, hot and search sections swap in place: re-entering one
  of them pushed yet another copy of the page, so the enter animation
  replayed on every tap, the copies stacked above the root, and the appbar
  traded the drawer button for a back arrow. No copy stacks now, no
  animation replays, and tapping the section already on screen just closes
  the drawer
- the page already on screen re-filters when the deny filter changes: the
  rechunk cache keyed on the query's data alone, so toggling the deny switch
  or editing the denylist kept the visible pages serving verdicts computed
  against the old rules until the next refetch — both the rule counts and
  the filtered posts lagged the edit
- artist recommendations load again on both hosts: the similar/artist
  endpoint answers with the legacy flat summaries (file_url, top-level
  dimensions, space-separated tags), which the parser rejected whole — the
  recommendation row went empty or errored on every post. The parser now
  reads both layouts, and the server's own tag grouping survives a
  disagreeing category lookup on grouped payloads
- the recommendation and relation rows lay out on narrow screens: the row
  header ellipsizes long titles instead of overflowing the row, and loaded
  previews render through the same tile the gallery uses
- failed post, reply and topic detail pages offer a retry button like the
  other loading pages
- the query storage eviction estimate no longer double-counts the rows a
  first write flush just inserted, which evicted entries too early
- the update checker honours the system proxy like every other client, and
  rebuilds onto a proxy switched on mid-session
- video playback passes the system proxy to mpv as a full url; some
  backends silently ignore a bare host:port

### Changed
- the update dialog truncates a release's changelog past 1000
  characters at a word boundary; the trailing ellipsis opens the
  release page, which carries the full text

## [22.10.1-rc.5+246] - 2026-11-27


### Fixed
- importing a sanitized database kept the account's data reachable:
  rc.4 deleted a credential identity that shared its host with an
  anonymous one, but the follow, history and task rows hang off the
  deleted id — they were left dangling for the orphan sweep to take
  (or, with foreign keys enforced, the import failed outright). The
  account's data now moves onto the surviving anonymous identity
  before the credential row goes, and two accounts on one host merge
  into the first slot the same way

## [22.10.1-rc.4+245] - 2026-11-27

### Fixed
- the subscriptions page no longer reports phantom new posts after
  every restart: the page-visit connector fired its "mark seen" write
  on error states too, and an offline start served the previous
  session's cached pages through it, writing stale previews and
  tallies as if they were fresh visits. Only a successful load marks
  a follow seen now
- `syncWith` never regresses a follow's `latest` marker on a stale
  cached page, and an explicit `seen: false` no longer clears the
  unseen tally (the old `seen ?? true ? a : b` parsed as
  `(seen ?? true) ? a : b`, making false behave like true)
- the subscriptions grid no longer stutters while it scrolls: every
  follow-table emission — including the ones the sync itself wrote —
  re-triggered a full sync, which re-decoded every cover thumbnail in
  a self-sustaining loop. A sync is now only kicked when the set of
  followed tags itself changed, and the tiles carry stable keys so a
  refresh reuses their image state
- importing a sanitized database no longer leaves behind a phantom
  logged-in account: stripped credentials used to keep the username,
  showing an account whose every vote, favorite and comment the server
  silently bounced with 403 InvalidAuthenticityToken. The identity is
  now honestly signed out (or dropped when an anonymous row for the
  same host already exists, since the pair would collide)

## [22.10.1-rc.2+244] - 2026-11-26

### Fixed
- artist recommendations load again on both hosts: the similar/artist
  endpoint answers with the legacy flat summaries (file_url, top-level
  dimensions, space-separated tags), which the parser rejected whole — the
  recommendation row went empty or errored on every post. The parser now
  reads both layouts, and the server's own tag grouping survives a
  disagreeing category lookup on grouped payloads
- the recommendation and relation rows lay out on narrow screens: the row
  header ellipsizes long titles instead of overflowing the row, and loaded
  previews render through the same tile the gallery uses
- failed post, reply and topic detail pages offer a retry button like the
  other loading pages
- the query storage eviction estimate no longer double-counts the rows a
  first write flush just inserted, which evicted entries too early
- the update checker honours the system proxy like every other client, and
  rebuilds onto a proxy switched on mid-session
- video playback passes the system proxy to mpv as a full url; some
  backends silently ignore a bare host:port

## [22.10.1-rc.1+243] - 2026-11-26

### Fixed
- the drawer's home, hot and search sections swap in place: re-entering one
  of them pushed yet another copy of the page, so the enter animation
  replayed on every tap, the copies stacked above the root, and the appbar
  traded the drawer button for a back arrow. No copy stacks now, no
  animation replays, and tapping the section already on screen just closes
  the drawer
- the page already on screen re-filters when the deny filter changes: the
  rechunk cache keyed on the query's data alone, so toggling the deny switch
  or editing the denylist kept the visible pages serving verdicts computed
  against the old rules until the next refetch — both the rule counts and
  the filtered posts lagged the edit

## [22.10.0+242] - 2026-11-26

### Fixed
- the follow timeline sorts globally newest-first and no longer loses
  unseen counts: the tag search splits follows into chunks of 40 tags
  and the chunk-local orderings glued together read as a broken sort;
  out-of-order batches dropped new posts from the unseen tally
- follow lookups are case sensitive no more, renamed follows no longer
  duplicate themselves, and renaming or unfollowing on one account
  cancels the sync tasks another account queued for the old tag
- android clients route every network path through the resolved
  system proxy — the api client, thumbnails, downloads, login checks
  and the video player all ignored it before, so hosts that only
  resolve through the proxy failed as if the device were offline —
  and the connection probe targets the browsed host (previously it
  probed example.com, whose failure or pollution answered for every
  site)
- the thumbnail quality caps finally reach the screen: the decode
  limits were only fed to the listening stream while the drawn image
  still decoded at the file's full size — a 1200x2400 piece spent 11
  MB of bitmap memory where 0.13 MB suffice, double the cache entries
  and double the disk reads. The drawn provider now carries the same
  caps, so the three-tier thumbnail quality, the mobile fullscreen
  pixel budget and extreme aspect ratios all actually behave, and the
  loaded-report can no longer fire before the visible bitmap exists
- tags from the server's grouped (extended) response keep their
  grouping and skip the category lookup entirely: every page load used
  to pay four extra requests and several hundred ms of cold-start
  latency to re-derive what the payload already carried, and a failed
  lookup could flatten every tag into the general group. An empty
  category the server still lists is dropped, so both grouping paths
  agree on shape
- the filter drawer's counts no longer drift while pushing into
  routes: the shared filter instance counted one post per route that
  tracked it instead of once per post, and the total could disagree
  with the per-rule breakdowns. The filter now keeps a single verdict
  per post id — whichever route wrote the post last owns its verdict,
  the total reads exactly that map, and popping a route drops only the
  ids nothing visible still holds. Duplicate denylist lines, which
  years of edits accumulate, no longer double the per-rule counts
  either: a post matching a line counts once against it no matter how
  many times the line is listed
- votes and favorites read back the server's authoritative counts:
  the vote response's score and the favorite response's count were
  discarded, so a concurrent vote on the same post drifted the cached
  numbers until the next refresh. The vote value itself still comes
  from the optimistic update, which the server's no-unvote reporting
  would otherwise clear
- the fullscreen gallery prefetches only the next post: the current
  one raced its own visible download for the same file, and the
  already-seen previous one re-read a cached file for no effect
- switching accounts or proxies self-heals a stuck offline verdict:
  the connection probe only re-fetched queries on an exact
  disconnected→connected flip, which rapid account switches and proxy
  hops never produced, so error states stayed latched until a manual
  refresh. Probe reports now sweep latched connection errors directly,
  and transport failures retry on their own (3 attempts, 200/400/800ms)
  while server rejections still fail fast
- the video overlay no longer stacks two spinners: the placeholder's
  leftover circular indicator sat under the play button whenever a
  player existed but had not produced its first frame, in fullscreen
  and in the embedded detail stack alike; the player itself shows the
  hexagon while loading or buffering, and keeps the play arrow only
  while nothing is open yet

### Changed
- video downloads pick a resolution: a multi-quality video asks once
  which tier to serve the whole batch, re-encodes sorted by size with
  the source file as its own row, and the file name tracks the picked
  variant's extension
- the video variant list labels same-size re-encodes with their file
  type (960x540 · mp4), so the duplicate-looking rows tell themselves
  apart
- the about page links the fork's issue tracker directly
- downloading a work that was already downloaded asks first: the
  dialog names how many of the selected works were served before,
  and its bottom-left "don't ask again" silences it for good
- the about page's icon column reads as one straight line: every
  glyph sits centered in the same fixed slot, with the brand icons
  stepped down a notch so the title text starts at the same x per row
- 26 short snackbars share one duration constant instead of 26 copies
  of the literal
- copied-id confirmations go through one helper instead of seven
  inline copies; one of them used to answer in untranslated English
- deleting a denylist entry now reports failures the way add and edit
  do instead of failing silently, and its undo lives in a method
  rather than a sixty-line closure pyramid
- the post tile subscribes to its info-bar setting directly instead
  of watching the whole settings object: flipping any unrelated
  setting no longer rebuilds every visible tile
- the developer-option counter cancels its reset timer on dispose

## [22.9.5+241] - 2026-11-24

### Fixed
- repairs the boot deadlock 22.9.5 (240) shipped with: the app opened
  into an endless loading spinner after upgrading from 22.9.3. Two of
  the 240 changes broke the boot path together — the loading shell no
  longer built the subtree that dismisses it, and the client provider
  changed type, failing every page that reads it. Both are reverted to
  their 22.9.3 behavior; the android system proxy support from 240
  stays, now resolved during app initialization instead. A boot
  regression test now fails on the broken variant

## [22.9.5+240] - 2026-11-24
### Added
- the handedness settings gain a mirror switch: the whole layout flips
  to the side of the preferred hand while text keeps reading in its
  own direction
- a grid density preference joins the card size: auto keeps the
  computed columns, dense packs one more and loose gives the cards
  more room
- the database export password prompt refuses passwords under four
  characters, and encrypting or decrypting runs under a two minute
  timeout instead of a possible endless spinner
### Fixed
- the follow timeline now sorts globally newest-first: its tag search
  splits follows into chunks of 40 tags, and the chunk-local orderings
  glued together read as a broken newest sort
- the thumbnail quality setting finally reaches the subscription grid:
  covers decoded at a fixed bound regardless of the tier, and the low
  tier now fetches the smaller preview instead of the sample
- the database management icons point the right way: export up,
  import down, instead of the reversed pair
- the decrypt prompt for an encrypted import stops after five wrong
  passwords instead of looping forever
- tag counters no longer count a post twice when cursor pagination
  hands the search two pages that share it: every tag in the drawer
  read one post too many after a filter pick
- android clients route through the system proxy when one is set: the
  cronet engine ignored it, so hosts that only resolve through the
  proxy (e621 behind a regional filter, with e926 reachable) failed
  as if the device were offline, even with the proxy up
- the loading shell no longer stacks its icon overlay on a page's own
  first-page spinner during an account switch; the covered page is
  not built while the overlay shows


## [22.9.4+239] - 2026-11-24
### Changed
- the denylist filter no longer re-runs its match rules over every
  loaded post on every refresh: switching the denylist or account used
  to push long searches through a full rematching pass that could
  overrun a frame on 500-post scrolls. Pages that did not change are
  now reused from the filter's cache, the blocked-count badge reads
  the cached verdicts instead of re-matching, and the denylist drawer
  counts entries through set lookups, keeping refreshes within budget

## [22.9.3+238] - 2026-11-23
### Fixed
- a post whose file carries zero width or height no longer decodes at
  its native size on mobile: the fullscreen decode caps now fall back
  to the pixel budget's square edge for such files instead of
  collapsing their scale math into NaN and skipping the cap entirely,
  with new widget tests covering missing width, height and both
### Changed
- the sqlite3 build hook dependency moved from 3.3.1 to 3.5.2: the
  versions from 3.3.4 on name the native asset's shared download
  directory after the asset's hash instead of a per-process hashCode,
  so clean builds no longer re-download the sqlite native library

## [22.9.2+237] - 2026-11-23
### Fixed
- switching accounts or leaving the app no longer risks the request
  engine's shutdown exception: the client now stops its in-flight
  requests through their own cancellation paths before closing the
  engine, so a follow sync caught mid-run unwinds cleanly instead of
  the engine failing under it on Android

## [22.9.1+236] - 2026-11-23
### Fixed
- post lists failed to load from the live sites: the app requests the
  api's extended mode, which answers with tags grouped by category,
  and the 2026-11 schema migration left the parser reading only the
  default flat tag list. Both shapes now parse, so the grouped one the
  app actually gets works again, with a recorded-live fixture keeping
  the parser honest
- the fake test server now answers posts requests the way the real
  one does (flat tags by default, grouped ones under
  `mode=extended`), and its vote and favourite responses carry the
  same fields the real api sends, so local green runs can no longer
  hide a live-only break like this one

## [22.9.0+235] - 2026-11-22
### Added
- the thumbnail quality setting finally does what its name says: it
  scales how sharp grid thumbnails decode while the card grid keeps
  its size, and the card size has its own setting beside it
- a swipe-to-close switch joins the interactions settings
- merged upstream 21.2.0: artist recommendations on the post detail,
  partial post summaries, skeleton loaders for lists and profiles,
  the download location display fix, and the honest vote and favorite
  failure messages
### Fixed
- the 18+ confirmation no longer reads as if e926 were adults-only
  too; the english, simplified and traditional wordings now say that
  e621 is the adult community and e926 its all-ages mirror
- the dismiss action on finished download tasks says it removes them
- the traditional interface calls log entries records and keeps
  record files for the file list, and the biometric hint no longer
  mentions a face the code never checks
- an import file without a database schema version is reported as an
  invalid backup rather than personal data
### Changed
- the onboarding tagline calls the app a full-featured booru browser
  instead of a polished one
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [22.8.1+234] - 2026-11-22
### Fixed
- a download whose retry fails no longer loses its failed record and
  error reason: the retry now replaces the old record in the same
  transaction that inserts it, so a rejected write rolls back to the
  state before the retry
- forcing a follow refresh no longer resets the refresh timestamps of
  every other account, and a canceled sync discards responses that
  arrive after the cancellation instead of writing them
- the login dialog status wraps instead of overflowing on narrow
  screens at large text scales, and the image retry set retires urls
  that recovered, so later refreshes do not rebuild healthy tiles
### Changed
- the onboarding quality options clear Android's 48dp touch target
  guidance
## [22.8.0+233] - 2026-11-21
### Changed
- the pin derivation is back to a snappy cost: the 150k round fork
  briefly tried made every cold unlock wait a second and a half, and
  against a four digit pin no affordable count buys real safety —
  the on-screen backoff and the hash never leaving the device carry
  that defense. Records hashed at the old cost realign with the new
  one on their next successful unlock, and the chinese interface now
  calls the tasks panel "download tasks" and the database section
  "personal data"
### Fixed
- an image that failed to load retries on the next refresh instead of
  pinning its broken-image tile until it scrolls out of view, and the
  about and database pages use the back arrow like every other
  second-level page

## [22.7.0+232] - 2026-11-21
### Changed
- videos load when you open one instead of while you browse: an
  opened video always plays right away, and with the auto-loading
  setting on, the videos next to it are prefetched too — neighbours
  that are not videos, or have no file, load nothing. The setting's
  description now says what it actually does
### Fixed
- unlocking with the pin no longer waits for the key derivation on
  every attempt: the session remembers the verified pin, so repeats
  answer instantly while the stored hash and its cost stay untouched.
  Removing the pin also forgets the remembered one

## [22.7.0+231] - 2026-11-21
### Changed
- the lock's pin hash is five times harder to brute force offline: the
  key derivation now runs the same 150000 rounds as the database
  export, existing installs upgrade themselves the next time the pin
  verifies, and the notes no longer claim a four digit space is
  expensive to sweep
- password-protected exports no longer freeze the screen: the cipher
  runs on the platform's native aes on android, ios and macos, and on
  a background thread everywhere else
- only web links leave the app: markup links and post sources carrying
  other schemes (market:, mailto:, …) are refused with a notice
  instead of being handed to the system
- downloads stop at two gigabytes, so a hostile upload cannot park an
  arbitrarily large file on the device
### Fixed
- a post whose original file the server dropped no longer takes the
  whole page down with it; its dimensions fall back to the tiers that
  survive
- the pin backoff cannot be talked into waiting less by pushing the
  clock forward, and a stamp written under a fake clock never locks
  the rightful owner out for longer than one maximum wait
- redacting long urls out of the logs no longer stalls the ui thread
- the history and follow lists filter by account through their index
  again instead of scanning the whole table
- the donors page avatars go through the app's image cache like every
  other image
- ios backups skip the preferences file that holds the pin hash, the
  same way android's cloud backup already does

## [22.6.0+230] - 2026-11-21
### Changed
- the age gate opens the onboarding: nothing, not even the language
  picker, comes before the confirmation anymore, and the skip
  shortcut is gone with it — the gate is where the pager starts.
  Denying the gate now restates the requirement instead of stepping
  back, keeping the confirmation as the one way forward

## [22.5.2+229] - 2026-11-21
### Changed
- the task list speaks every language the app carries: the hints that
  explain why a download failed and the notice about how long failed
  tasks stay before cleanup were hardcoded in english and now come
  from the translations
- the scrim behind a dragged-down page reads as the framework's
  standard barrier color instead of the same black spelled by hand

## [22.5.1+228] - 2026-11-20
### Fixed
- downloads work again: the transfer's temporary file name was derived
  by a path helper that rejects the server's cdn urls, so no download
  ever started; the extension now comes straight from the url. Saving
  into the Pictures folder creates the app's subfolder again (the
  folder check never matched the storage access framework spelling of
  the folder), iOS gallery saves classify by the post's true file name
  instead of whatever the temp file happens to carry, and a progress
  update can no longer reach a controller that disposed mid-transfer
- the blacklist survives the november server update: the user payload
  no longer carries blacklisted_tags, and a pull used to wipe the local
  list down to empty — it now keeps it when the field is absent, and a
  push the server refuses to accept settles as a local edit instead of
  rolling back. A blocked tag given its first follow no longer crashes
  the follow sheet
- logging in works again: the server dropped /status.json, which every
  availability and credential check used to probe; they ask the post
  list now
- videos show a normally sized play button again: an unconstrained
  icon slot let the button expand over the whole frame
- tall media stays inside the detail page: a portrait video used to
  push the bottom controls under the fold, the media box now caps at
  four fifths of the screen
- subscription covers crop instead of stretching: the decode cap
  follows the screen density and only bounds one axis
- a search's first page settles far sooner: the tag category lookups
  travel on a few parallel requests instead of one long queue, names
  the server does not know are remembered instead of re-requested on
  every page, and extreme aspect images decode inside a pixel budget,
  so a tall comic strip no longer holds its full height in memory
- voting on a comment no longer depends on the vote response's fields:
  the server moved them with its schema change, and the vote now
  leaves the response unread — the optimistic update carries the
  change
- tapping a malformed link says so instead of crashing: post sources
  and message links carry whatever their author wrote, and a url that
  does not parse now answers with a notice
- creating a ticket accepts whatever success the server answers with
  instead of demanding exactly one redirect status
- bottom sheets match the theme: they wear the dialog background and
  the same corner radius as every other pinned surface instead of the
  material 3 defaults
- a prompt closed while its action was still running no longer trips
  over the closed screen

## [22.5.1-rc.1+227] - 2026-11-20
### Fixed
- downloads work again: the transfer's temporary file name was derived
  by a path helper that rejects the server's cdn urls, so no download
  ever started; the extension now comes straight from the url. Saving
  into the Pictures folder creates the app's subfolder again (the
  folder check never matched the storage access framework spelling of
  the folder), iOS gallery saves classify by the post's true file name
  instead of whatever the temp file happens to carry, and a progress
  update can no longer reach a controller that disposed mid-transfer
- the blacklist survives the november server update: the user payload
  no longer carries blacklisted_tags, and a pull used to wipe the local
  list down to empty — it now keeps it when the field is absent, and a
  push the server refuses to accept settles as a local edit instead of
  rolling back. A blocked tag given its first follow no longer crashes
  the follow sheet
- logging in works again: the server dropped /status.json, which every
  availability and credential check used to probe; they ask the post
  list now
- videos show a normally sized play button again: an unconstrained
  icon slot let the button expand over the whole frame
- tall media stays inside the detail page: a portrait video used to
  push the bottom controls under the fold, the media box now caps at
  four fifths of the screen
- subscription covers crop instead of stretching: the decode cap
  follows the screen density and only bounds one axis
- a search's first page settles far sooner: the tag category lookups
  travel on a few parallel requests instead of one long queue, names
  the server does not know are remembered instead of re-requested on
  every page, and extreme aspect images decode inside a pixel budget,
  so a tall comic strip no longer holds its full height in memory

## [22.5.0+226] - 2026-11-19
### Added
- the blacklist page carries a filter field: typing narrows the tiles to
  the entries containing the query, so finding one entry no longer means
  scrolling the whole list, and a filter matching nothing says so instead
  of showing a bare page (upstream issue #155)
### Changed
- the app follows Material 3 (upstream issue #170)
### Fixed
- the pin pad keeps its nerve: keys register the moment the finger
  touches down anywhere on the cell — waiting for the lift dropped
  presses whenever the finger drifted, and the padding ring between the
  circles ate grazing taps — while a short scale-down answers the press,
  the keys and their gaps breathe wider, and the unlock derivation
  starts on the fourth tap instead of after a fixed beat, with only the
  verdict held back until the last dot has drawn
- presses typed while a verification is still running are buffered and
  replayed into the fresh entry, so re-entering the pin the instant a
  wrong verdict appears no longer loses the leading digits to the
  derivation window
- on iOS the gallery save no longer lies: webm (and every other container
  the photo library cannot store) refuses up front with a message naming
  the format instead of reporting a success that wrote nothing, and
  animated GIFs reach the gallery through their own creation request, so
  they save as animations instead of a still first frame (upstream
  issue #196)
- the readme states plainly that the app is not on F-Droid (upstream
  issue #182) and points at releases and Obtainium instead
- the app loads posts again: on november 19th the server replaced the
  post payload — the file moved under `files`, scores, votes and
  favorites under `stats`, the children flags under `has`, and tags
  arrived as one flat list without their categories — so every post
  list, search and detail answered "cannot load posts"; the parser
  reads the new shape now, and since the payload no longer says
  whether a tag is an artist, a character or plain general, the post
  client asks for the categories of a page's tags in one bulk lookup
  (cached for the session, chunked at a hundred names) and lets
  unresolvable tags stay general instead of failing the posts they
  belong to
- setting a pin now keeps the keys the rework promised: the cancel
  button under the setup keypad ate into the height budget the scale
  baseline was tuned for, so on a 640dp screen the setup pad shrank
  back to the pre rework size while the unlock pad stayed full — the
  surface now spends its height tighter and the setup pad renders the
  same full size keys as the unlock pad
## [22.4.0+224] - 2026-11-15
### Fixed
- the app now follows biometric enrollment live: enabling the biometric
  lock, then removing the fingerprints in the system settings while the
  app sits in the background used to leave both the lock screen and the
  settings switch with a stale answer, and the lock screen kept firing a
  prompt that could only ever fail. A shared watcher re-probes the
  sensor whenever the app returns to the foreground, the fingerprint
  shortcut only shows while prints are actually enrolled, and the pin
  pad always stays as the way back in.
## [22.3.0+223] - 2026-11-14
### Fixed
- offline refreshes are honest again beyond the first failure: the query
  package is now vendored (vendor/cached_query) with three structural
  fixes. A resubscribe used to bypass the staleness check and could flip
  an Error state back to a Success with no round trip in flight, and the
  pull verdict accepted anything that was not an Error, so a verdict that
  landed on a non-terminal Loading passed as a success. A failed fetch
  also kept the pre-failure freshness, so a later resubscribe within the
  staleness window reported the cache as fresh. All four are gone; a
  300-seed interleaving fuzz over pulls, page fetches, resubscribes and
  resumes while offline now holds every verdict at failure.
- the vendored package drops the fake in-flight Success that the fetch
  gate used to emit when it declined the round trip, and marks failed
  fetches as stale for every staleness duration, so retries actually retry.

## [22.2.0+222] - 2026-11-14
### Fixed
- the refresh indicator no longer claims success for a refresh it never
  ran: a pull that landed on a fetch which had just settled — a
  re-armed subscription, a connectivity refetch, a pagination — awaited
  that fetch's outcome instead of starting its own round trip, so after
  the first honest failure every later pull read a success whose data
  was never refreshed off the network; a verdict whose success predates
  the refresh itself is now detected and re-run, and the pull reports
  what its own round trip answered
- the fingerprint sensor is found again on android 9 and older:
  androidx.core turned FingerprintManagerCompat into a no-op that
  always answers false, which silently disabled every compat-based
  probe — local_auth's included, so the settings page reported no
  biometric hardware on devices whose reader held enrolled prints; the
  app now asks the framework's fingerprint manager directly on those
  releases and holds androidx.core at the last version whose
  compatibility manager still asks the hardware, restoring local_auth's
  own answers with it

## [22.1.0+221] - 2026-11-14
### Changed
- the 18+ confirmation moved onto its own page inside the onboarding: a
  dedicated age page now sits right before the login step, and every way
  through the onboarding — the next buttons, a swipe, the skip shortcut —
  leads through it, while the login form no longer stacks its own dialog
  on top of the page the user just confirmed; the identity page keeps its
  dialog for identities created later
- the age page names both sites it reaches, e621 and the all-ages mirror
  e926, in every language the app ships

### Fixed
- the refresh indicator reports the outcome of the refresh it actually
  ran: a query fed through its pages never registered with the cache, so
  invalidating it skipped the network round trip entirely and the first
  pull reported the failure honestly while every later one claimed
  success without reaching the network; the refresh now forces the fetch
  and reads the verdict off the fetch itself
- the biometric probe on old Android releases cross-checks more signals:
  the native fallback isolates every probe so one guarded call cannot
  erase the rest, asks the compatibility fingerprint calls and the
  androidx biometric codes alike, and every layer's answer lands in the
  log page, so a fingerprint that still reads as missing leaves its
  reason behind

## [22.0.0+220] - 2026-11-13
### Fixed
- tag suggestions complete the word the cursor is on, keep operators and
  repeated tokens straight, and leave the cursor at the end of the
  completed word instead of the end of the whole text; picking a second
  suggestion right after replaces the tag without doubling the closing
  space, and an IME composition region is left alone so lowercase
  submission no longer tramples an unfinished phrase
- the filter prompt keeps a local draft and hands it to the search once
  per debounce window: keystrokes no longer refetch on every key, an
  external change no longer throws away unapplied edits, and closing
  the prompt still applies what was typed
- the post editor and trait editors warn about unsaved changes when
  leaving, and the discard confirmation is localized like the rest of
  the interface
- selections survive content refreshes: picking by stable keys keeps a
  selection through reloads and item updates, the overlay reports its
  toggled state to screen readers, and a batch whose queue refused work
  — a canceled directory prompt or an all-duplicate batch — keeps what
  was picked
- the task list pages through its history: beyond the first page of
  finished tasks, older ones load on scroll instead of becoming
  unreachable, and a page that failed to load can be retried; the task
  page also counts the outcomes of a finished batch separately
- task bubbles announce their progress and outcome to screen readers,
  and an unknown total shows an indeterminate state instead of a fake
  zero; failed tasks are kept for seven days and then swept, with no
  cap on how many a busy day leaves behind
- canceling a running favorite aborts its request on the network, like
  downloads always could, and a file that races its cancellation into
  the gallery is removed again after the export finishes; task queue
  results also reach the post cache reliably, so a finished task no
  longer skips syncing back into it
- Android file names are cleaned of path separators before they reach
  the gallery, matching the desktop behavior
- a racing external change to the denylist no longer rolls back over
  it, and a slow pull no longer overwrites a push that landed first;
  favorites requests stop mutating the caller's query map, and a post
  with an unknown uploader or rating still parses instead of taking
  the whole page down with it
- account availability is rechecked per account, and a page it pushed
  once does not come back for the same account; a login's avatar fetch
  failing no longer takes the whole account pull down with it
- deep links are consumed only after they are dispatched successfully:
  a cold start whose first frame fails no longer loses its link, and
  one link can no longer navigate twice; the F5 key refreshes the route
  it was pressed on, not whichever page sits at the bottom of the stack
- the fullscreen image fallback stops decoding the original file at
  full size: the file path now carries the same decode cap as previews;
  follow thumbnails decode at their tile size, and the search grid
  scales its decode cap with the device pixel ratio
- history entries get an index on their visited time, so ordering and
  trimming no longer scan the whole table; the schema migrates in place
  on upgrade, and history subtitles are truncated to a sensible length
  before they reach the database, cutting at code point boundaries so
  emoji survive
- the light theme's on-primary color passes WCAG AA against the amber
  primary, and interactive dimming is strong enough to read as disabled
- DText links release their tap recognizers when their text is rebuilt:
  scrolling comment lists no longer leaks a recognizer per link, and
  link previews are provided once per page instead of per text
- the Polish translation regains its plural forms: "2–4 posts" reads
  "posty", not "postów", and the counts that were missing a few/many
  branch get one
- a user who declined notification permission is not asked again on
  every cold start, and returning to the foreground rechecks the grant
  instead of assuming it
- hardcoded prompts (discard edits, jump to page, queue failures,
  retry) are localized, and hosts input fields release their controllers
- canceling a favorite keeps the post cache and the optional upvote
  out of it: the request aborts like a download's, and a favorite the
  server never made no longer shows up as made
- a canceled download-directory prompt no longer reads as a failed
  batch: nothing is queued, nothing is reported, and the selection
  stays
- task bubbles announce their phase and outcome to screen readers
  instead of a byte readout that changed many times a second, and a
  finished batch is announced too
- task list pages no longer render a row twice while it settles
  between the live query and a history page
- the file cache keeps its most recently touched entry even when it
  alone busts the byte budget, instead of wiping itself and every
  older entry with it
- a failed desktop database export no longer leaves a half-written
  file at the picked path, and the orphan follow sweep after an
  identity deletion waits for the removal to commit so newly orphaned
  follows cannot slip through
- two denylist pushes sent at once no longer lose the original
  denylist when both fail: pushes run in order and each rolls its own
  value back
- the login probe rides the app's native network stack and user agent,
  and a Cloudflare challenge counts as unreachable instead of
  rejected, so a valid key can no longer be locked out of its own
  login form
- an iOS user who declined notifications is no longer counted as
  granted, a grant made in system settings is picked up on the next
  resume, and a launch notification waits for the navigator like a
  deep link does
- selections mark their checkmarks by stable key, so an outdated tile
  copy cannot disagree with the selection; the editors' discard
  confirmation can no longer be stacked by a double tap; a deliberate
  second tap of a deep link passes again after the duplicate grace
  instead of staying swallowed for the whole window; and server-provided
  artist names are cleaned of path separators before they reach a
  download file name
- the prompts above are translated for every language the app ships,
  the Polish log file count regains its singular, and the simplified
  Chinese stale-identity notice matches the file's terminology

### Changed
- every way into the app now confirms the 18+ gate once: a guest
  identity and the onboarding skip shortcut ask for the age
  confirmation too, since both end up browsing e621 anonymously
- the README was condensed to half its length without losing a section,
  in both languages

## [21.7.2+130] - 2026-11-11
### Fixed
- a staged import can no longer install itself: validation needs the
  user's explicit restart, and a dismissed confirmation dialog or a killed
  process keeps the current database instead
- an interrupted database swap no longer deletes the only remaining copy
  of the old database while retrying
- imported databases get their cascade triggers rebuilt and their file
  cache index emptied, so deleting an identity keeps working and a
  crafted cache row can no longer point the cleaner outside the cache
  directory
- media downloads travel without the account's credentials: images and
  thumbnails from other hosts never receive the API key or cookies
- the export reports a failed snapshot instead of quietly copying a
  possibly incomplete database file
- the history dedup window is per identity: another account's visit no
  longer swallows this one's entry
- turning the pin off also turns the biometric lock off, so a failing
  sensor can no longer lock the user out with no way back in
- the app no longer wraps its whole interface in ExcludeSemantics, so
  screen readers can see and operate it again
- a login now verifies its credentials against its host before saving
  them: a key the server rejects no longer appears as a signed-in
  account until a favorite or vote exposes it, and an unreachable host
  keeps the form open for a retry
- opening a follow notification acts on the identity that created it:
  the app switches accounts when needed and reports a removed identity
  instead of loading the post with whichever account happens to be
  active
- an Android cold start deep link is handled once: the initial link
  that both deep link entry points report no longer races into
  duplicate navigation
- searches and pools no longer end early when every post on a page is
  client-hidden (flash or fileless entries): pagination advances on the
  raw response while display filtering keeps its own rules
- iOS gallery saves check the plugin's success flag and run one at a
  time: a save Photos rejected no longer completes its task, and
  overlapping saves can no longer swallow each other's callbacks
- cancelling a save no longer deletes a file it did not create:
  overwriting an existing name is not rollback-safe, so only freshly
  created files are removed on rollback
- switching accounts or leaving the app no longer lets an older
  activation overwrite the newer account: superseded results are
  dropped
- a failed optimistic update restores the state it started from
  instead of rolling the whole item back over later successful
  updates, and mutations of the same item now run in order instead of
  interleaving
- DText link previews remove their overlay again when the underlying
  content goes away, instead of leaking on top of the app
- imported databases arrive with their pending and running tasks
  canceled: another device's download queue no longer resumes as
  executable todos on a fresh install
- database exports strip every identity header outside an explicit
  allowlist, so legacy top-level cookie headers (cloudflare clearance
  and bot-manager markers) no longer travel through backups
- request logs scrub sensitive query parameters structurally before an
  event is built: decoded tag queries with spaces can no longer smuggle
  a following secret past the redaction
- the Linux package recommends the xdg desktop portal services its
  file dialogs go through, so a minimal install can no longer start
  fine and fail at its first file dialog

### Changed
- pull-to-refresh and the optimistic mutations now report failures that
  cached_query had swallowed into the query state; the refresh indicator
  shows the failed state while offline
- the Chinese readme's secure display description now matches what the
  app actually does (FLAG_SECURE on Android, the native blur on iOS)
- the unencrypted desktop database export streams the snapshot to the
  picked file instead of buffering the whole database, the import
  probes the encryption magic from the first bytes instead of reading
  the picked file whole, and digests stream their input
- the file cache keeps a byte budget next to its entry count: the
  least recently touched entries are given up first, and entries
  without a known length count as zero
- the Ruby toolchain updates the gems with published fixes for seven
  OSV advisories; the two that need a fastlane major upgrade (excon,
  rubyzip) are recorded as a reviewed baseline, and the validation
  workflow scans the locked dependencies against OSV on every run
- the release workflow runs the reusable validation against the exact
  ref it packages, pins its actions to commit hashes, verifies the
  downloaded forum converter by checksum, enforces the committed
  lockfiles, and separates the unauthenticated conversion from the
  publishing steps

## [21.7.1+129] - 2026-11-08
### Changed
- the torn photo placeholder follows the monochrome outlined icon
  language now: a hard coded red badge no longer fights the themed icon
  row, the torn halves visibly slide apart with ragged stroked edges,
  the mountain ridge is drawn stroked like Material's image glyphs, and
  the exclamation badge is a knocked out glyph in the icon color the way
  Material composes badges

## [21.7.0+128] - 2026-11-08
### Added
- the failed image placeholder is a torn photo with an exclamation badge
  now, which stays readable at thumbnail sizes and no longer looks like a
  loading glitch

### Changed
- the biometric lock demands a pin first, so a failing sensor always
  leaves a way back into the app
- the app re-locks itself when it returns from a real absence in the
  background, and pauses playing videos underneath the lock
- empty states, the status filter and several unnamed buttons carry
  clearer icons and labels, and the onboarding steps show a scroll thumb

### Fixed
- a release tag that is not a version can no longer break the update
  check
- the database import progress dialog ignores the system back gesture
  while it works
- deleted posts without files render the placeholder instead of crashing
  the grid
- long video durations and large text scales no longer overflow the
  player bar, and a loaded video can be seeked before its first step
- the autocomplete cutout follows the fab to the left for left handed
  users
- the desktop escape key no longer pops routes hidden underneath the lock
  screen

## [21.6.0+127] - 2026-11-07
### Added
- the app pin is stored as a salted PBKDF2 hash instead of plain text, and
  existing plain text pins upgrade themselves on the next successful unlock
- consecutive wrong pins feed a persisted backoff that waits from the third
  attempt onwards; restarting the app does not reset the wait

### Changed
- the pin and export key derivations run on a background isolate, so
  unlocking, exporting and importing no longer freeze the interface on
  older phones

### Fixed
- a corrupted or forged pin record can no longer verify any pin in release
  builds
- a biometric success clears the pin backoff, and a device clock set
  backwards cannot stretch a cooldown beyond its cap
- the theme onboarding step scrolls instead of overflowing on short and
  landscape screens
- the pin keypad shrinks as a whole on landscape phones instead of folding
  its lower rows behind the scroll, and long cooldown messages stay inside
  the reserved status line
- the update checker filters desktop release assets again, so windows and
  linux no longer light up for releases without usable binaries
- the minimum android version is pinned to 7, the version the fork verifies
  its behavior against

## [21.5.0+126] - 2026-11-07
### Added
- korean, italian, polish and vietnamese translations of the whole interface,
  with plural forms following each language's own rules
- a quality step in onboarding, picking the video and thumbnail tiers before
  the first search
- the preferred hand picker explains and previews where quick actions land,
  in every language

### Changed
- the onboarding welcome and language pages merge into one: the introduction
  cross-fades through the languages as they are chosen, a compact chip grid
  carries the languages with a scrollbar standing by, and an app icon
  entrance animation eases it in
- the settings page split into one widget per section; every section header
  sits at the list edge, and video quality lives under appearance next to the
  thumbnail quality where users look for it
- video quality and tile size collapse into shared low, medium and high
  tiers; stored values migrate onto their nearest tier once, and the tier
  sizes space themselves so every tier changes the column count on phones
  where the old ladder put two tiers onto the same grid
- the posts filter leads with media specs over content attributes: what a
  post is made of narrows a search faster than what it depicts
- the PIN lock screen is redesigned: a small lock glyph, secret dots that
  fill in inside reserved rows so entering digits never shifts the keypad, an
  error line that spells itself out with a shake, haptic keys whose disabled
  state keeps the keypad silhouette, and a cancel action pinned below the
  content on short screens
- secure display returns to the upstream approach: FLAG_SECURE, a window
  flag every android release supports without any permission, hides the app's
  content from screenshots and the app switcher
- the settings enum pickers and the grid density picker share one dialog, and
  a pass of dead code left by the feature churn went away with it

### Fixed
- biometric unlock works on android: the manifest declares USE_BIOMETRIC and
  the deprecated USE_FINGERPRINT for android 7, the lock explains its three
  states (absent hardware, hardware without an enrolled print, usable lock),
  a direct FingerprintManagerCompat probe rescues devices whose plugin probe
  reports "no biometrics" while the reader holds enrolled prints, and a stale
  prompt cancellation or driver level error fails closed into the retry path
  instead of sticking the lock screen
- the incognito keyboard also switches text fields to a password style
  keyboard, which older keyboards that ignore the no-learning flag still
  respect
- the preference migrations (muted videos, quality tiers) now run in
  production; they had only ever run in tests, letting old resolution names
  collide with new tiers
- a failed thumbnail shows a dedicated broken-image glyph instead of the
  generic warning exclamation
- installing an import keeps the previous database as one recoverable
  app.db.bak generation (kept out of cloud and device-transfer backups on
  android, and out of ios backups), stale journals follow it aside, and a
  failed swap restores it instead of leaving no database
- a staged database import is stamped with the hash of its validated file and
  only that candidate is adopted at the next start; imports whose tables miss
  columns, or that smuggle triggers in, are rejected, and the sanitizer
  disarms those triggers before stripping the credentials
- downloads no longer leave their temporary files behind once the export
  consumed them, and a cancellation that raced the export removes the copy it
  actually wrote - on android through saf too - instead of guessing a path
- the export snapshot flushes the wal before its plain-copy fallback, so a
  fresh export cannot miss the newest committed rows
- a failed wiki request no longer covers up the offline tag description that
  was already available
- switching the video quality while every player slot is taken keeps the
  position and playing state through the retry instead of restarting
- the update dialog's cancel button closes the dialog again: it used to check
  the settings route instead of the dialog itself and swallowed the press
- the section headers of the settings page and the history drawer align with
  their lists again instead of drifting toward the center
- releases refuse to build when the signing secrets are missing instead of
  generating an ad-hoc keystore that could never receive an update

## [21.5.0-rc.3+125] - 2026-11-07
### Changed
- the onboarding language step lays its languages out as a compact chip grid
  with a scrollbar standing by, instead of a tall list that hid most of them
  behind the bottom bar
- the thumbnail tier is titled "thumbnail quality" in the onboarding step and
  the appearance settings, no longer borrowing the grid density's title
- the pin screen greets with a small lock glyph and pins its cancel action
  below the content, instead of an oversized badge that pushed the keypad and
  the cancel off short screens
- secure display returned to the upstream approach: FLAG_SECURE, a window
  flag every android release supports without any permission, hides the app's
  content from screenshots and the app switcher again - the previous native
  cover raced the switcher screenshot and lost on android 7

### Fixed
- the biometric lock explains three states (absent hardware, hardware without
  an enrolled print, usable lock) and rescues devices whose plugin probe
  reports "no biometrics" while the fingerprint reader holds enrolled prints:
  a direct FingerprintManagerCompat probe backs the availability check up on
  android
- a failed thumbnail shows a dedicated broken-image glyph instead of the
  generic warning exclamation
- installing an import keeps the previous database as one recoverable
  app.db.bak generation (kept out of cloud and device-transfer backups on
  android, and out of ios backups), stale journals follow it aside, and a
  failed swap restores it instead of leaving no database
- releases refuse to build when the signing secrets are missing instead of
  generating an ad-hoc keystore that could never receive an update

## [21.5.0-rc.2+124] - 2026-11-07
### Changed
- the PIN entry screen is redesigned: a themed badge, secret dots that fill in as
  digits arrive and shake with an error message that spells itself out, a
  circular keypad with haptics, a backspace key and an optional biometric
  shortcut; the third party lock sheet left the codebase with it

### Fixed
- secure display keeps its promise again: leaving the app shows a dedicated,
  themed shield card in the app switcher instead of the system's generic
  warning placeholder, and the app's content itself stays untouched; the
  previous cover raced the screenshot and lost on android 7, so the cover now
  flips natively on the user-leave hook, before the snapshot is taken
- a failed wiki request no longer covers up the offline tag description that
  was already available
- downloads no longer leave their temporary files behind once the export
  consumed them, and a cancellation that raced the export removes the copy it
  actually wrote - on android through saf too - instead of guessing a path
- a staged database import is stamped with the hash of its validated file and
  only that candidate is adopted at the next start; imports whose tables miss
  columns, or that smuggle triggers in, are rejected, and the sanitizer
  disarms those triggers before stripping the credentials
- switching the video quality while every player slot is taken keeps the
  position and playing state through the retry instead of restarting
- the export snapshot flushes the wal before its plain-copy fallback, so a
  fresh export cannot miss the newest committed rows

## [21.5.0-rc.1+123] - 2026-11-07
### Added
- korean, italian, polish and vietnamese translations of the whole interface, with plural forms following each language's own rules
- a quality step in onboarding, picking the video and thumbnail tiers before the first search
- the preferred hand picker explains and previews where quick actions land, in every language

### Changed
- the posts filter leads with media specs over content attributes: what a post is made of narrows a search faster than what it depicts
- video quality and tile size collapse into shared low, medium and high tiers; stored values migrate onto their nearest tier once
- the onboarding welcome and language pages merge into one: the introduction cross-fades through the languages as they are chosen, and an app icon entrance animation eases it in
- the PIN lock screen gained a lock glyph, themed keypad buttons and matching secret dots
- secure display draws a dedicated privacy cover over the app switcher on android, replacing the generic placeholder ROMs show for flag-secured windows; screenshot blocking on android is traded away for it, ios keeps its native blur
- the settings page split into one widget per section, and the database export and import share one porter for their drift, staging and password plumbing

### Fixed
- biometric unlock works on android: the manifest now declares the USE_BIOMETRIC permission, and android 7 fingerprints additionally need the deprecated USE_FINGERPRINT one; a device without enrolled biometrics spells that out under its dead toggle
- the incognito keyboard also switches text fields to a password style keyboard, which older keyboards that ignore the no-learning flag still respect
- the preference migrations (muted videos, quality tiers) now run in production; they had only ever run in tests, letting old resolution names collide with new tiers
- a database import that fails after validation drops its staged file again, so an error message can no longer coexist with a candidate the next boot silently adopts
## [21.4.0+122] - 2026-11-07
### Added
- the context drawer button lights up while the loaded pages hold blacklisted posts, putting the denylist switch one tap away
- a "receive the latest updates" switch in the development settings; on, update checks also offer prerelease versions, and debug builds can exercise the updater
- a page jump in the posts context drawer, reachable no matter where the list footer has scrolled to
- a community simplified chinese tag dictionary with around 4050 entries covering general, artist, species and meta tags, licensed gpl-3.0, plus a traditional chinese rendering of it

### Changed
- videos start muted again on installs that still carried the old unmuted default; a deliberately chosen sound preference survives
- the posts filter prompt groups its filters into labeled sections with active counts, and gains a reset action that clears every filter while keeping plain search tags
- update checks fall back to the releases atom feed when the github api is rate limited, so shared addresses keep receiving updates
- opening a section from the navigation drawer, a deep link, an in-app root link or a notification tap keeps the first route rooted, so backing out returns somewhere instead of leaving the app
- the navigation drawer highlights whichever section sits on top of the stack
- the last untranslated interface strings are localized across every language

## [21.3.0+121] - 2026-10-31
### Added
- a quality menu to fullscreen videos, listing every re-encoded variant of a post alongside its original file; switching quality keeps the playback position and play state
- an automatic video loading setting, off by default, so videos are only downloaded when they are actually played
- french and brazilian portuguese translations of the whole interface
- a japanese offline dictionary for common tags, and around a hundred more curated simplified chinese entries covering species, fantasy races, clothing, meta and rating tags
- optional password encryption for database exports; importing an encrypted file asks for the password again and rejects wrong ones
- an 18+ confirmation before logging in, phrased like a person and not a legal disclaimer
- swipe to close fullscreen images, an image loading progress bar and a preferred hand setting, merged from upstream
- content hero transitions between post lists and fullscreen views, merged from upstream

### Changed
- the video player pool is sized by device memory and video loads send the app user agent
- filtered overlay labels, prompts and the refresh indicator are localized
- the fullscreen video quality picker sits at the end of the video bar as an icon, and is hidden when a video has no re-encoded variants
- the video resolution setting lists plain sizes and explains that the closest available size is used
- with automatic loading off, browsing no longer fetches videos or their preview frames; a placeholder shows until a video is played

### Fixed
- the ios version probe no longer crashes the app on startup when the os reports an unexpected version format
- video durations past an hour show the hours part instead of silently dropping it, and non-standard quality keys no longer break the video player
- the file cache treats isolate-wrapped sqlite failures like direct ones instead of surfacing them as unknown errors
- download progress arriving after a task was disposed no longer touches dead state
- files exported from downloads canceled during the export are removed again
- database imports without a schema version are rejected instead of importing a potentially corrupt database
- a video route recycled for another post releases the previous player instead of holding two leases
- failed grid thumbnails show a broken image hint instead of a blank tile
- the task list retry button triggers the controller retry again
- identity stream errors are visible instead of an endless spinner
- timeline tag query failures surface an error with a retry instead of spinning forever
- detail loading failures offer a retry button
- blacklists now apply to parent/child posts, avatar posts, thumbnails, visited history and the detail view, merged from upstream
- videos no longer crash when their activity is destroyed, image pinch zoom no longer loses to page scrolling, merged from upstream
- a cancelled follow sync no longer hangs and subscriptions no longer go stale after syncing, merged from upstream
- the floating action button no longer covers inline drawers and bubbles no longer hide at the screen edge, merged from upstream

## [21.3.0-rc.5+120] - 2026-10-31
### Added
- french and brazilian portuguese translations of the whole interface
- a japanese offline dictionary for common tags, and around a hundred more curated simplified chinese entries covering species, fantasy races, clothing, meta and rating tags
- optional password encryption for database exports; importing an encrypted file asks for the password again and rejects wrong ones
- an 18+ confirmation before logging in, phrased like a person and not a legal disclaimer

## [21.3.0-rc.4+119] - 2026-10-31
### Fixed
- the ios version probe no longer crashes the app on startup when the os reports an unexpected version format
- video durations past an hour show the hours part instead of silently dropping it, non-standard quality keys no longer break the video player, and players that are refused no longer look frozen
- the file cache treats isolate-wrapped sqlite failures like direct ones instead of surfacing them as unknown errors
- download progress arriving after a task was disposed no longer touches dead state
- files exported from downloads canceled during the export are removed again
- database imports without a schema version are rejected instead of importing a potentially corrupt database
- a video route recycled for another post releases the previous player instead of holding two leases
- failed grid thumbnails show a broken image hint instead of a blank tile
- the task list retry button triggers the controller retry again
- identity stream errors are visible instead of an endless spinner
- timeline tag query failures surface an error with a retry instead of spinning forever
- detail loading failures offer a retry button

### Changed
- the video player pool is sized by device memory and video loads send the app user agent
- filtered overlay labels, prompts and the refresh indicator are localized
- the screen-lock pin is excluded from android cloud backups
- the cookie capture page no longer downgrades https identities to http
- server-provided download file names are flattened to a single safe path segment

### Added
- regression tests covering the video pool lease invariants and the download queue concurrency
- a ci check that the pinned localization output stays in sync with the arb sources

## [21.3.0-rc.3+118] - 2026-10-18
### Changed
- the fullscreen video quality button is an icon that opens the quality picker, instead of a label stating the active quality, which could crowd and misalign the video bar
- the quality button is hidden when a video has no re-encoded variants, leaving only its source file to pick

## [21.3.0-rc.2+117] - 2026-10-17
### Changed
- the fullscreen video quality picker moved to the end of the video bar, next to the fullscreen button, and its button now shows the active quality instead of an HQ icon
- the video resolution setting lists plain sizes and explains that the closest available size is used, since videos rarely come in standard resolutions

## [21.3.0-rc.1+116] - 2026-10-17
### Added
- a quality menu to fullscreen videos, listing every re-encoded variant of a post alongside its original file
- an automatic video loading setting, off by default, so videos are only downloaded when they are actually played; enabling it explains the consequences and takes effect immediately

### Changed
- switching video quality keeps the current playback position and play state
- the video resolution setting now considers all re-encoded variants of a post, preferring a smaller mp4 re-encode over the original upload when the sizes match
- with automatic loading off, browsing no longer fetches videos or their preview frames; a placeholder shows until a video is played

## [21.2.0+115] - 2026-10-03
### Added
- german and spanish translations of the whole interface
- a chinese description for common tags in the tag prompt, served offline without a wiki request

### Changed
- the japanese and russian translations received a native quality review

### Fixed
- canceling a download now aborts its network transfer, instead of letting it finish invisibly in the background
- download tasks enqueued while another download is running start immediately again; the queue had collapsed to a single lane whenever a worker was busy
- unsupported system languages fall back to english again; adding german had made the fallback pick the alphabetically first language

## [21.1.0+114] - 2026-10-03
### Added
- a system theme that follows the platform dark mode
- a language setting with full interface translations into simplified and traditional chinese, japanese and russian
- a language selection step to onboarding
- more search filters to the posts filter panel: file type, uploader, width, height, tag count and an oldest-first order
- metatag autocomplete to search inputs, suggesting values for special search terms like order:rank
- cursor pagination to post searches sorted by recency, keeping browsing stable while new posts arrive
- a page footer with page and post counts and page jumping to post lists and the follow timeline
- an offline state to post lists, plus a banner showing cached data while offline
- undo snackbars for deleted history entries and blacklist entries
- filtering of blacklisted posts out of follow previews
- a receive timeout to api and update requests

### Changed
- database exports no longer contain saved logins; database imports strip saved logins, reject files from newer app versions, check for missing app tables, and warn about accounts on unexpected hosts
- the database and its sidecar files are excluded from Android cloud backups and iOS/iCloud backups
- the cookie capture webview only navigates to its own host; off-site links and non-http schemes are blocked
- the posts filter panel applies its changes debounced, so typing an uploader name no longer refetches on every keystroke
- desktop downloads now copy files in chunks instead of buffering them entirely in memory
- pointed update checks and repository links at this fork
- tiered the in-memory image cache and capped fullscreen image decoding on android and ios, lowering memory use
- lowered the default video resolution on mobile devices, it can be raised again in the settings
- reduced the file cache from 2000 to 500 files, removing the oldest files once after updating
- excluded x86\_64 from the universal apk, shrinking it from 137 MB to about 87 MB
- post searches with non-id orderings now stop at e621's page limit instead of failing with a server error

### Fixed
- buttons repeating their action or running twice when tapped in quick succession, including the bookmark, follow and login buttons and dialog buttons
- dialog buttons dismissing the page behind them
- canceled tasks being revived when their controller was disposed, and task queue races when switching accounts during a download
- canceled downloads still saving their file to the gallery
- a crash when leaving a video while its double tap seek animation was still playing, and the video bar freezing on the previous video after the player was replaced
- the fullscreen video exit dismissing the page behind it when double tapped
- the blacklist entry undo rolling back later deletions
- videos creating endless players when swiping through many of them, and cache crashes on devices with low storage
- the home app bar logo sitting left of the screen center
- manually typed metatag filters with repeated tokens (like several -type: exclusions) being collapsed when editing any other filter
- a crash when tapping a stale tag autocomplete suggestion
- the follow timeline resetting its search when its panel rebuilt
- empty searches showing a paging footer
- the tag count filter slider stepping by 10 instead of 5
- detail page, history and user date headers not following the app language
- the video seek overlay not following the app language
- the wrong subject in the comment report failure message, and vote failure messages on timeline tiles
- translation wording of the uploader filter label, the database export notice and the follow notification counts

## [21.1.0-rc.10+113] - 2026-10-02
### Fixed
- the bookmark button repeating its action when double tapped
- canceled tasks being revived when their controller was disposed
- the blacklist entry undo rolling back later deletions

## [21.1.0-rc.9+112] - 2026-10-02
### Added
- an offline state to post lists, plus a banner showing cached data while offline
- undo snackbars for deleted history entries and blacklist entries
- a receive timeout to api and update requests

### Changed
- database exports no longer contain saved logins; they are stripped from the exported file before it is saved
- database imports strip saved logins, reject files from newer app versions, check for missing app tables, and warn about accounts on unexpected hosts
- the database and its sidecar files are excluded from Android cloud backups and iOS/iCloud backups
- the cookie capture webview only navigates to its own host; off-site links and non-http schemes are blocked
- the posts filter panel applies its changes debounced, so typing an uploader name no longer refetches on every keystroke

## [21.1.0-rc.8+111] - 2026-10-02
### Fixed
- a crash when leaving a video while its double tap seek animation was still playing
- the video bar freezing on the previous video after the player was replaced
- task queue races when switching accounts during a download, which could leave tasks stuck or marked failed
- canceled downloads still saving their file to the gallery
- the fullscreen video exit dismissing the page behind it when double tapped
- follow and login buttons repeating their action when double tapped

### Changed
- desktop downloads now copy files in chunks instead of buffering them entirely in memory
- the denylist filter cache cleans up in throttled sweeps instead of on every lookup

## [21.1.0-rc.7+110] - 2026-10-01
### Added
- an oldest-first order to the posts filter and its metatag autocomplete
- a page footer with page and post counts and page jumping to the follow timeline
- picture and video categories to the file type filter

### Fixed
- dialog buttons dismissing the page behind them or running twice when tapped in quick succession
- the home app bar logo sitting left of the screen center
- manually typed metatag filters with repeated tokens (like several -type: exclusions) being collapsed when editing any other filter
- a crash when tapping a stale tag autocomplete suggestion
- the follow timeline resetting its search when its panel rebuilt
- empty searches showing a paging footer
- the tag count filter slider stepping by 10 instead of 5
- the russian wording of the uploader filter label

## [21.1.0-rc.6+109] - 2026-10-01
### Added
- more search filters to the posts filter panel: file type, uploader, width, height and tag count
- metatag autocomplete to search inputs, suggesting values for special search terms like order:rank

## [21.1.0-rc.5+108] - 2026-10-01
### Added
- cursor pagination to post searches sorted by recency, keeping browsing stable while new posts arrive
- a page footer with page and post counts and page jumping to post lists
- translations of the remaining status and error messages

### Changed
- post searches with non-id orderings now stop at e621's page limit instead of failing with a server error

### Fixed
- detail page dates not following the app language
- a russian plural mismatch in follow notification counts

## [21.1.0-rc.4+107] - 2026-09-30
### Added
- a language selection step to onboarding
- japanese and russian translations
- a filter button to the posts app bar, exposing search filters and their query syntax
- simplified and traditional chinese translations of the post detail info section, the dtext editor toolbar, the tag drawer and wiki prompt, the post edit form, report and flag flows and the tasks page
- translations of follow notifications, the host unavailable page and desktop share and download prompts

### Changed
- merged duplicate translation keys and polished translation wording

### Fixed
- vote failure messages on timeline tiles

## [21.1.0-rc.3+106] - 2026-09-29
### Added
- simplified and traditional chinese translations of the blacklist editor, search filters and most remaining interface pages
- regression tests for the follow sync blacklist filtering

### Changed
- extended the memory friendly default video resolution tier to ios devices

### Fixed
- history and user date headers not following the app language
- the wrong subject in the comment report failure message

## [21.1.0-rc.2+105] - 2026-09-26
### Added
- a system theme that follows the platform dark mode
- a language setting with simplified and traditional chinese translations of the main interface
- filtering of blacklisted posts out of follow previews

### Changed
- pointed update checks and repository links at this fork
- tiered the in-memory image cache on ios, limiting it to 500 images and 64 MB
- capped fullscreen image decoding to 2048 pixels and about 4 megapixels on ios
- excluded x86\_64 from the universal apk, shrinking it from 137 MB to about 87 MB

## [21.1.0-rc.1+104] - 2026-09-26
### Changed
- Capped fullscreen image decoding to about 4 megapixels on Android
- Tiered the in-memory image cache on Android, limiting it to 300 images and 48 MB on 32 bit and 500 images and 64 MB on 64 bit devices
- Lowered the default video resolution to 480p on 32 bit and 720p on 64 bit Android devices, it can be raised again in the settings
- Reduced the file cache from 2000 to 500 files, removing the oldest files once after updating
- Recommended 64 bit builds in the readme

### Fixed
- Videos creating endless players when swiping through many of them
- Cache crashes on devices with low storage

## [21.2.0+108] - 2026-11-19
### Added
- Swipe to close setting
- Metatag suggestions
- Recommended posts
- Dtext post thumbnails
- Comment avatars

## [21.1.2+106] - 2026-11-18
### Fixed
- e6 API

## [21.1.1+105] - 2026-10-21
### Fixed
- Image pinch zoom

## [21.1.0+104] - 2026-10-20
### Added
- Swipe to close image
- Preferred hand setting

### Fixed
- Video player crashes
- Database export on iOS
- Blacklist not applying

## [21.0.1+103] - 2026-09-02
### Fixed
- Videos playing on after swiping away from them
- Follows staying unread after visiting them
- System bars showing and hiding

## [21.0.0+102] - 2026-08-31
### Added
- Previews for parent, child and pool posts
- Posting and reporting forum replies
- Windows and Linux releases
- Links to headings in wiki and forum pages

### Fixed
- Clearing history
- Missing bookmark and follow thumbnails
- Rewinding a video jumping to its end
- Wide tables overflowing wiki and forum pages
- Blacklist differing from the site
- Reporting posts

## [20.5.0+101] - 2026-07-06
### Added
- Onboarding flow
- Task cancel and clear
- Displaying cropped avatars

### Changed
- Faster parallel task downloads

### Fixed
- Cloudflare challenge resolution
- Post detail performance

## [20.4.0+100] - 2026-05-24
### Added
- Download and favorite task UI

### Fixed
- Tag alias crash on dynamic lookup
- DText parser edge cases

## [20.3.0+99] - 2026-05-19
### Added
- Linux as a build target
- Database import and export
- E621 forum thread link on the About page
- History clear button

### Changed
- Improved DText rendering speed
- Simplified history display

### Fixed
- Editing post sources
- User blocking
- Follow and history thumbnails
- Forum history links

### Removed
- "order:new" search shortcut
- Funding options

## [20.2.0+98] - 2025-06-07
### Added
- support for tag group searches
- blacklist comments support

### Fixed
- iOS background process crash
- downloads on some android devices
- some posts not displaying
- clearing image cache

## [20.1.1+97] - 2025-05-19
### Fixed
- Downloading and showing images in the photo gallery on Android

## [20.1.0+96] - 2025-05-14
### Added
- Forum post reading
- better blacklist performance

### Fixed
- Loading posts

## [20.0.0+95] - 2025-02-16
### Added
- bluesky source icon
- report reason explanations
- contributor tag category
- api key quick link on login screen

### Fixed
- database connection issues

### Removed
- non-e621 clients

## [19.1.0+94] - 2024-06-05
### Added
- X (formerly twitter) source icon

### Changed
- appbar filter icon

### Fixed
- light theme appbars
- post updated\_at error
- dtext newlines

## [19.0.1+93] - 2024-04-26
### Fixed
- black screens on closing search
- certain dtext errors

## [19.0.0+92] - 2024-04-23
### Added
- video resolution setting
- incognito keyboard

### Changed
- follow refresh ui
- improved history search speed

### Fixed
- dtext header issues
- secure display
- downloads on certain hosts

## [18.1.0+91] - 2024-02-25
### Added
- Donation list in about
- Secure display setting

### Changed
- Show unseen follows now persists
- Artist names UI

### Fixed
- Android downloads
- Post info setting being hidden
- Green app border
- Text editor not closing

## [18.0.0+90] - 2024-02-06
### Added
- multiple logins (identities)

### Changed
- settings layout
- log messages format

### Fixed
- cache size bloat

## [17.0.0+89] - 2023-09-15
### Added
- extra about info
- desktop search ui
- ui search filters
- desktop mouse zoom
- new follow edit screen
- more desktop ui

### Changed
- faster dtext parsing
- wiki button ui
- new video player engine

### Fixed
- editing comments

## [16.2.8+88] - 2023-08-22
### Fixed
- empty search history
- post editing inputs

## [16.2.7+87] - 2023-08-21
### Fixed
- adding history entries
- sorting tags

## [16.2.6+86] - 2023-08-21
### Fixed
- adding follows
- adding history

## [16.2.5+85] - 2023-08-20
### Fixed
- android download lag
- infinite loading

## [16.2.4+84] - 2023-08-09
### Fixed
- login for new users with no blacklist

## [16.2.3+83] - 2023-07-30
### Fixed
- downloads on android (again, for the final time)
- bookmarks being erroneously refreshed
- lag when selecting date for history search

## [16.2.2+82] - 2023-06-30
### Fixed
- bookmarks unintentionally being refreshed
- downloads crashing on some android devices

## [16.2.1+81] - 2023-06-10
### Fixed
- bookmarks showing incorrect data
- notifications failing to send

## [16.2.0+80] - 2023-06-06
### Added
- mark as read option for follow tiles
- opening posts from notifications

### Fixed
- wiki dialogs
- bookmarks appearing in timeline

## [16.1.0+79] - 2023-05-28
### Added
- Grouping notifications
- Notifications in foreground

### Changed
- Split notifications per tag
- Split Follows into Subscriptions and Bookmarks

### Fixed
- Pool order switch

## [16.0.0+78] - 2023-05-07
### Added
- notifications for follows
- log files
- more log entries
- log entry multi-select
- better server status catching

### Changed
- split timeline and follows
- hide blacklisted pool thumbnails

### Fixed
- editing follows
- app layout when opening virtual keyboards

## [15.4.2+77] - 2023-03-23
### Fixed
- performance
- settings ui jumping

## [15.4.1+76] - 2023-03-22
### Fixed
- duplicate download folders
- history sharing
- favorites displaying unavailable posts

## [15.4.0+75] - 2023-03-16
### Added
- blocking users

### Fixed
- tapping tag suggestions

## [15.3.1+74] - 2023-03-03
### Fixed
- wiki sheet actions overflowing
- removing unseen filter when marking all as read
- autocomplete breaking tags when using negatives
- autocomplete tapping on certain devices

## [15.3.0+73] - 2023-02-24
### Changed
- about screen design
- order of follows in folders and timeline

### Fixed
- cloudflare check when logged out
- adding posts to wrong host history

## [15.2.0+72] - 2023-02-16
### Added
- sheet handles
- windows installer build files
- new custom host screen
- pageview buttons for desktops

### Fixed
- search race condition
- pool history
- link ending parsing
- refreshing favorites
- follow timeline with multitag searches
- blacklist sync
- replying to comments with quotes
- history adding blacklisted posts
- layout in flag post screen

## [15.1.0+71] - 2022-12-28
### Added
- cloudflare cookie resolving
- favorite counts on user page

### Changed
- user page layouts for wide screens
- appbar design

### Fixed
- favorites for users without login
- comment upvoting
- loading parent/child posts

## [15.0.1+70] - 2022-12-11
### Changed
- pool reader mode now enabled by default

### Fixed
- error displays for when the site is down
- retrying loading items
- favorite and upvote setting

## [15.0.0+69] - 2022-11-28
### Added
- multi-select for follows
- pool thumbnails
- cancelling requests

### Changed
- dtext spoiler design
- dtext parsing
- pool tile design
- topic tile design

### Fixed
- saving logins
- parsing comments and replies with warnings

### Removed
- follows migration

## [14.0.1+68] - 2022-11-08
### Fixed
- host switch in settings

## [14.0.0+67] - 2022-11-07
### Added
- android download location
- fast follow updating algorithm

### Changed
- follows are now host dependant

### Fixed
- history entries on wrong host
- no history entry on host switch
- history link sharing
- downloads on certain android devices

## [13.0.1+66] - 2022-10-23
### Fixed
- pool parsing
- auto-vote on favoriting
- comment upvoting

## [13.0.0+65] - 2022-10-09
### Added
- follow timeline screen

### Fixed
- performance issues with favoriting
- video mute button

## [12.2.0+64] - 2022-09-06
### Added
- pool reader mode

### Fixed
- history mass-deleting

## [12.1.1+63] - 2022-09-06
### Fixed
- deleting history entries

## [12.1.0+62] - 2022-09-05
### Added
- better tablet layouts
- infinite history
- more history entry types
- pool search suggestions
- better link parsing

### Changed
- history filter drawer
- login screen design
- search button is no longer behind autocomplete

### Fixed
- history performance
- large image grid performance
- mass-favoriting
- pool search switches
- blacklist sync on login
- detail gallery swiping requesting new pages
- duplicate posts
- log file exports
- editing posts
- blacklisting avatars

### Removed
- "tiles adapt their size" grid option
- tap comment to reply

## [12.0.0+61] - 2022-07-31
### Added
- infinite history
- more history entry types
- pool search suggestions
- better link parsing

### Changed
- search button is no longer behind autocomplete

### Fixed
- detail gallery swiping requesting new pages
- duplicate posts
- log file exports
- editing posts
- blacklisting avatars

### Removed
- "tiles adapt their size" grid option
- tap comment to reply

## [11.0.0+60] - 2022-06-21
### Added
- deep link support
- app lockscreen
- logging for errors
- website link in about
- more tablet layouts

### Changed
- dtext parsing
- snackbars to material banners

### Removed
- combined follow screen

## [10.1.3+59] - 2022-04-15
### Changed
- history limit to 3'000

## [10.1.2+58] - 2022-04-15
### Changed
- history screen is no longer a root view

### Fixed
- lag when deleting history entries
- deleting history entries over limit

## [10.1.1+57] - 2022-04-06
### Added
- history link in drawer

### Changed
- dtext parsing

### Fixed
- unable to read follows while refreshing

### Removed
- fullscreen UI setting

## [10.1.0+56] - 2022-03-19
### Added
- filter for history
- history limit of 5'000 entries or older than 30 days
- better tablet layouts

### Changed
- follow and history tile sizes

## [10.0.1+55] - 2022-03-14
### Added
- history for posts, pools and tags
- http request caching
- double tap appbar to scroll to top

### Changed
- switched version number format to more closely resemble semantic versioning (1.9.10 -> 9.10.0)
- hiding post children if all are deleted

### Fixed
- downloaded posts not showing in gallery (android)
- blacklist syncrhonisation
- comment parsing
- follow tiles not updating during refresh

### Removed
- scroll to top button

## [1.9.10+53] - 2021-12-15
### Fixed
- support for android 12
- videos not muting immediately
- post reports always failing

## [1.9.9+52] - 2021-11-25
### Fixed
- gallery desynchronisation issue

## [1.9.7+50] - 2021-11-24
### Changed
- logged in user only actions are now always visible

### Fixed
- detail view swiping requesting pages

## [1.9.6+49] - 2021-11-23
### Added
- user profiles
- voting on comments
- reporting comments
- scroll to top button

### Changed
- target sdk to 30

### Fixed
- post duplication
- video ui
- forum usernames

### Removed
- double tapping appbar to scroll to top

## [1.9.5+48] - 2021-11-16
### Added
- context (right side) drawer buttons in appbars
- jump to last page button for topics

### Changed
- appbar design
- grid stagger settings name

### Fixed
- logging in
- dtext links

## [1.9.4+47] - 2021-11-14
### Added
- reporting posts
- flagging posts

### Changed
- blue color theme
- default home screen search
- default video mute

### Fixed
- editing post tags

## [1.9.3+46] - 2021-11-07
### Fixed
- android apk being invalid
- sending comments
- mass-favoriting

## [1.9.2+45] - 2021-11-01
### Fixed
- blacklisting follows
- download indicators
- downloads failing

## [1.9.1+44] - 2021-10-30
### Added
- video mute button
- mute video settings

### Changed
- video skip animation

### Fixed
- login update
- blacklist editor

## [1.9.0+43] - 2021-10-27
### Added
- blacklist sync with server (please backup your blacklist)
- advanced settings menu
- auto-upvote when favoriting
- post tile info bar
- hiding system ui in fullscreen
- experimental forum access
- right side drawer actions for pool order
- right side drawer actions for comment order
- loading screens for dtext links

### Changed
- settings options order
- app icon
- app theme colors
- dtext link parsing

### Fixed
- swiping on videos
- posts not refreshing on login/logout
- post tile size not updating
- hero animations in landscape
- updating user avatar

## [1.8.1+42] - 2021-07-07
### Added
- loading indicator for new pages
- double tapping videos to skip

### Changed
- follow appbar action location to drawer
- system ui visibility in fullscreen to visible

### Fixed
- post editing issues

## [1.8.0+41] - 2021-06-19
### Added
- following screen

### Changed
- pool ordering
- progress indicators
- landscape mode
- performance

### Fixed
- iOS video playing
- editing posts

## [1.7.4+40] - 2021-05-27
### Added
- video support on iOS
- image downloads for iOS
- blacklisting with \~

### Changed
- dtext parsing
- error message design
- light theme design

### Fixed
- image zoom reset
- wiki dialog tag subtraction

## [1.7.3+39] - 2021-04-15
### Added
- blacklist drawer
- multi-tag following
- adding tags to the current search
- more post tile grid options

### Changed
- wiki dialog design
- video player UI design
- dtext parsing
- themes

## [1.7.2+38] - 2020-11-16
### Added
- better tag search

### Fixed
- performance issues
- webm issues
- favorite / blacklist issues

## [1.7.1+37] - 2020-11-16
### Added
- post tile size configuration
- post tile staggering
- multiselecting post tiles with longpress

### Changed
- tag input design
- comments to be sorted oldest first

### Fixed
- tag input issues

## [1.7.0+36] - 2020-10-23
### Added
- video support
- ui animations
- user avatar in drawer
- opening webms

### Changed
- detail view design

## [1.6.2+35] - 2020-09-26
### Added
- user avatar in drawer
- opening webms

### Changed
- detail view design

## [1.6.1+34] - 2020-09-15
### Added
- image preloading

### Changed
- appbar design to floating

### Fixed
- lag when swiping
- keyboard closing when choosing autocomplete

## [1.6.0+33] - 2020-08-10
### Added
- writing comments
- editing comments
- replying to comments
- swichting host without page resets

### Fixed
- blacklist ignoring rating
- pool duplicate pages

## [1.5.2+32] - 2020-07-26
### Changed
- following screen design

## [1.5.1+31] - 2020-07-21
### Fixed
- post editing

## [1.5.0+30] - 2020-07-21
### Added
- editing posts
- infinite fullscreen swiping
- dtext spoilers

### Changed
- package name
- blacklist page design

### Fixed
- tag autocomplete

## [1.4.3+29] - 2020-07-11
### Added
- warning about host switching
- replacing underscores with spaces in tags

### Fixed
- multiple artists bug
- alignment of large images

## [1.4.2+27] - 2020-06-23
### Changed
- changelog to display all new versions

### Fixed
- update notification

## [1.4.1+26] - 2020-06-23
### Fixed
- system ui color changing

## [1.4.0+25] - 2020-06-23
### Added
- themes
- showing blacklisted images

### Fixed
- blacklist issues

## [1.3.5+24] - 2020-06-09
### Added
- iOS support
- colors for tags
- centering small images in detail view
- swiping between images in fullscreen
- search tab in drawer

## [1.3.4+23] - 2020-05-17
### Added
- better landscape design

### Fixed
- blacklist removing favorites
- nested nested dtext parsing

## [1.3.3+22] - 2020-05-02
### Fixed
- parsing updated\_at json

## [1.3.2+21] - 2020-05-01
### Fixed
- downloads on android 10
- nested dtext parsing

## [1.3.1+20] - 2020-04-24
### Added
- wiki dialog in search appbar
- following pools

## [1.3.0+19] - 2020-04-23
### Added
- followed tags page
- following tags in wiki dialog
- multiline editor for blacklist

## [1.2.8+18] - 2020-04-22
### Changed
- dtext parsing

## [1.2.7+17] - 2020-04-21
### Added
- blocking tags in wiki dialog
- dtext parsing

### Fixed
- wiki dialog overflow

## [1.2.6+16] - 2020-04-20
### Added
- tag autocomplete for search
- hiding blacklisted post detail images

### Fixed
- logging in

## [1.2.5+15] - 2020-04-19
### Added
- local blacklist
- comment age and edited status

### Changed
- refreshing is now pull to refresh

## [1.2.4+14] - 2020-04-17
### Added
- voting on posts
- viewing post comments

### Fixed
- displaying quotes

## [1.2.3+13] - 2020-04-16
### Added
- opening deleted post children

### Fixed
- pool pages loading
- displaying onsite links

## [1.2.2+12] - 2020-04-14
### Added
- sharing post links
- sharing pool links
- long press tags to view wiki
- viewing deleted posts
- more dtext support
- addvanced pool information

### Fixed
- settings refreshing the correct page
- downloading posts
- dtext parsing links
- opening posts from a different post causing infinite load
- post duplicates in pools

## [1.2.1+11] - 2020-04-13
### Added
- post parent links
- post children links
- clickable links in post descriptions

### Fixed
- pool page lag
- post blackscreens
- favorite button while logged out
- settings changes refreshing the app

## [1.2.0+10] - 2020-04-13
### Added
- post descriptions
- more post information
- clicking on tags to launch search
- pool links on posts
- changelogs in about screen
- update hint in drawer
- pool descriptions in pool screen
- login button in settings

### Fixed
- repeating posts

## [1.1.5+9] - 2020-04-11
### Added
- more dtext support for pool descriptions
- version check on about screen

### Changed
- settings design
- app reloading after settings change

### Fixed
- network interupts causing infinite loading

## [1.1.4+8] - 2020-04-11
### Added
- support for newer API keys

## [1.1.3+7] - 2020-04-11
### Added
- pool descriptions
- links in pool descriptions

### Changed
- app theme to be darker
- empty post pages now indicate emptyness

### Fixed
- clicking multiple artists

## [1.1.2+6] - 2020-04-10
### Fixed
- Fixed hiding webms

## [1.1.1+5] - 2020-04-10
### Added
- logout button in drawer
- setting to hide webms
- support for landscape

### Changed
- login screen design
- about screen design
- favorites screen to prompt login

### Fixed
- pool order

## [1.1.0+4] - 2020-04-10
### Added
- pool search
- clicking on artist names to launch a search

## [1.0.1+2] - 2020-03-16
### Changed
- pagination to infinite scroll

## [1.0.0+1] - 2020-03-08
### Added
- favorites and hot screens in drawer

### Changed
- post detail design
- favorite button to be floating

### Fixed
- API client bindings

[21.2.0+108]: https://github.com/clragon/e1547/compare/21.1.2+106...21.2.0+108
[21.1.2+106]: https://github.com/clragon/e1547/compare/21.1.1+105...21.1.2+106
[21.1.0-rc.6+109]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.5+108...21.1.0-rc.6+109
[21.1.0-rc.5+108]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.4+107...21.1.0-rc.5+108
[21.1.0-rc.4+107]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.3+106...21.1.0-rc.4+107
[21.1.0-rc.3+106]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.2+105...21.1.0-rc.3+106
[21.1.0-rc.2+105]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.1+104...21.1.0-rc.2+105
[21.1.0-rc.1+104]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/9d59f7d9...21.1.0-rc.1+104
[21.1.1+105]: https://github.com/clragon/e1547/compare/21.1.0+104...21.1.1+105
[21.1.0+104]: https://github.com/clragon/e1547/compare/21.0.1+103...21.1.0+104
[21.0.1+103]: https://github.com/clragon/e1547/compare/21.0.0+102...21.0.1+103
[21.0.0+102]: https://github.com/clragon/e1547/compare/20.5.0+101...21.0.0+102
[20.5.0+101]: https://github.com/clragon/e1547/compare/20.4.0+100...20.5.0+101
[20.4.0+100]: https://github.com/clragon/e1547/compare/20.3.0+99...20.4.0+100
[20.3.0+99]: https://github.com/clragon/e1547/compare/20.2.0+98...20.3.0+99
[20.2.0+98]: https://github.com/clragon/e1547/compare/20.1.1+97...20.2.0+98
[20.1.1+97]: https://github.com/clragon/e1547/compare/20.1.0+96...20.1.1+97
[20.1.0+96]: https://github.com/clragon/e1547/compare/20.0.0+95...20.1.0+96
[20.0.0+95]: https://github.com/clragon/e1547/compare/19.1.0+94...20.0.0+95
[19.1.0+94]: https://github.com/clragon/e1547/compare/19.0.1+93...19.1.0+94
[19.0.1+93]: https://github.com/clragon/e1547/compare/19.0.0+92...19.0.1+93
[19.0.0+92]: https://github.com/clragon/e1547/compare/18.1.0+91...19.0.0+92
[18.1.0+91]: https://github.com/clragon/e1547/compare/18.0.0+90...18.1.0+91
[18.0.0+90]: https://github.com/clragon/e1547/compare/17.0.0+89...18.0.0+90
[17.0.0+89]: https://github.com/clragon/e1547/compare/16.2.8+88...17.0.0+89
[16.2.8+88]: https://github.com/clragon/e1547/compare/16.2.7+87...16.2.8+88
[16.2.7+87]: https://github.com/clragon/e1547/compare/16.2.6+86...16.2.7+87
[16.2.6+86]: https://github.com/clragon/e1547/compare/16.2.5+85...16.2.6+86
[16.2.5+85]: https://github.com/clragon/e1547/compare/16.2.4+84...16.2.5+85
[16.2.4+84]: https://github.com/clragon/e1547/compare/16.2.3+83...16.2.4+84
[16.2.3+83]: https://github.com/clragon/e1547/compare/16.2.2+82...16.2.3+83
[16.2.2+82]: https://github.com/clragon/e1547/compare/16.2.1+81...16.2.2+82
[16.2.1+81]: https://github.com/clragon/e1547/compare/16.2.0+80...16.2.1+81
[16.2.0+80]: https://github.com/clragon/e1547/compare/16.1.0...16.2.0
[16.1.0+79]: https://github.com/clragon/e1547/compare/16.0.0...16.1.0
[16.0.0+78]: https://github.com/clragon/e1547/compare/15.4.2...16.0.0
[15.4.2+77]: https://github.com/clragon/e1547/compare/15.4.1...15.4.2
[15.4.1+76]: https://github.com/clragon/e1547/compare/15.4.0...15.4.1
[15.4.0+75]: https://github.com/clragon/e1547/compare/15.3.1...15.4.0
[15.3.1+74]: https://github.com/clragon/e1547/compare/15.3.0...15.3.1
[15.3.0+73]: https://github.com/clragon/e1547/compare/15.2.0...15.3.0
[15.2.0+72]: https://github.com/clragon/e1547/compare/15.1.0...15.2.0
[15.1.0+71]: https://github.com/clragon/e1547/compare/15.0.1...15.1.0
[15.0.1+70]: https://github.com/clragon/e1547/compare/15.0.0...15.0.1
[15.0.0+69]: https://github.com/clragon/e1547/compare/14.0.1...15.0.0
[14.0.1+68]: https://github.com/clragon/e1547/compare/14.0.0...14.0.1
[14.0.0+67]: https://github.com/clragon/e1547/compare/13.0.1...14.0.0
[13.0.1+66]: https://github.com/clragon/e1547/compare/13.0.0...13.0.1
[13.0.0+65]: https://github.com/clragon/e1547/compare/12.2.0...13.0.0
[12.2.0+64]: https://github.com/clragon/e1547/compare/12.1.1...12.2.0
[12.1.1+63]: https://github.com/clragon/e1547/compare/12.1.0...12.1.1
[12.1.0+62]: https://github.com/clragon/e1547/compare/12.0.0...12.1.0
[12.0.0+61]: https://github.com/clragon/e1547/compare/11.0.0...12.0.0
[11.0.0+60]: https://github.com/clragon/e1547/compare/10.1.3...11.0.0
[10.1.3+59]: https://github.com/clragon/e1547/compare/10.1.2...10.1.3
[10.1.2+58]: https://github.com/clragon/e1547/compare/10.1.1...10.1.2
[10.1.1+57]: https://github.com/clragon/e1547/compare/10.1.0...10.1.1
[10.1.0+56]: https://github.com/clragon/e1547/compare/10.0.1...10.1.0
[10.0.1+55]: https://github.com/clragon/e1547/compare/1.9.10...10.0.1
[1.9.10+53]: https://github.com/clragon/e1547/compare/1.9.9...1.9.10
[1.9.9+52]: https://github.com/clragon/e1547/compare/1.9.7...1.9.9
[1.9.7+50]: https://github.com/clragon/e1547/compare/1.9.6...1.9.7
[1.9.6+49]: https://github.com/clragon/e1547/compare/1.9.5...1.9.6
[1.9.5+48]: https://github.com/clragon/e1547/compare/1.9.4...1.9.5
[1.9.4+47]: https://github.com/clragon/e1547/compare/1.9.3...1.9.4
[1.9.3+46]: https://github.com/clragon/e1547/compare/1.9.2...1.9.3
[1.9.2+45]: https://github.com/clragon/e1547/compare/1.9.1...1.9.2
[1.9.1+44]: https://github.com/clragon/e1547/compare/1.9.0...1.9.1
[1.9.0+43]: https://github.com/clragon/e1547/compare/1.8.1...1.9.0
[1.8.1+42]: https://github.com/clragon/e1547/compare/1.8.0...1.8.1
[1.8.0+41]: https://github.com/clragon/e1547/compare/1.7.4...1.8.0
[1.7.4+40]: https://github.com/clragon/e1547/compare/1.7.3...1.7.4
[1.7.3+39]: https://github.com/clragon/e1547/compare/1.7.2...1.7.3
[1.7.2+38]: https://github.com/clragon/e1547/compare/1.7.1...1.7.2
[1.7.1+37]: https://github.com/clragon/e1547/compare/1.7.0...1.7.1
[1.7.0+36]: https://github.com/clragon/e1547/compare/1.6.2...1.7.0
[1.6.2+35]: https://github.com/clragon/e1547/compare/1.6.1...1.6.2
[1.6.1+34]: https://github.com/clragon/e1547/compare/1.6.0...1.6.1
[1.6.0+33]: https://github.com/clragon/e1547/compare/1.5.2...1.6.0
[1.5.2+32]: https://github.com/clragon/e1547/compare/1.5.1...1.5.2
[1.5.1+31]: https://github.com/clragon/e1547/compare/1.5.0...1.5.1
[1.5.0+30]: https://github.com/clragon/e1547/compare/1.4.3...1.5.0
[1.4.3+29]: https://github.com/clragon/e1547/compare/1.4.2...1.4.3
[1.4.2+27]: https://github.com/clragon/e1547/compare/1.4.1...1.4.2
[1.4.1+26]: https://github.com/clragon/e1547/compare/1.4.0...1.4.1
[1.4.0+25]: https://github.com/clragon/e1547/compare/1.3.5...1.4.0
[1.3.5+24]: https://github.com/clragon/e1547/compare/1.3.4...1.3.5
[1.3.4+23]: https://github.com/clragon/e1547/compare/1.3.3...1.3.4
[1.3.3+22]: https://github.com/clragon/e1547/compare/1.3.2...1.3.3
[1.3.2+21]: https://github.com/clragon/e1547/compare/1.3.1...1.3.2
[1.3.1+20]: https://github.com/clragon/e1547/compare/1.3.0...1.3.1
[1.3.0+19]: https://github.com/clragon/e1547/compare/1.2.8...1.3.0
[1.2.8+18]: https://github.com/clragon/e1547/compare/1.2.7...1.2.8
[1.2.7+17]: https://github.com/clragon/e1547/compare/1.2.6...1.2.7
[1.2.6+16]: https://github.com/clragon/e1547/compare/1.2.5...1.2.6
[1.2.5+15]: https://github.com/clragon/e1547/compare/1.2.4...1.2.5
[1.2.4+14]: https://github.com/clragon/e1547/compare/1.2.3...1.2.4
[1.2.3+13]: https://github.com/clragon/e1547/compare/1.2.2...1.2.3
[1.2.2+12]: https://github.com/clragon/e1547/compare/1.2.1...1.2.2
[1.2.1+11]: https://github.com/clragon/e1547/compare/1.2.0...1.2.1
[1.2.0+10]: https://github.com/clragon/e1547/compare/1.1.5...1.2.0
[1.1.5+9]: https://github.com/clragon/e1547/compare/1.1.4...1.1.5
[1.1.4+8]: https://github.com/clragon/e1547/compare/1.1.3...1.1.4
[1.1.3+7]: https://github.com/clragon/e1547/compare/1.1.2...1.1.3
[1.1.2+6]: https://github.com/clragon/e1547/compare/1.1.1...1.1.2
[1.1.1+5]: https://github.com/clragon/e1547/compare/1.1.0...1.1.1
[1.1.0+4]: https://github.com/clragon/e1547/compare/1.0.1...1.1.0
[1.0.1+2]: https://github.com/clragon/e1547/compare/1.0.0...1.0.1
[1.0.0+1]: https://github.com/clragon/e1547/releases/tag/1.0.0
[21.1.0-rc.7+110]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.6+109...21.1.0-rc.7+110
[21.1.0-rc.8+111]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.7+110...21.1.0-rc.8+111
[21.1.0-rc.9+112]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.8+111...21.1.0-rc.9+112
[21.1.0-rc.10+113]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.9+112...21.1.0-rc.10+113
[21.1.0+114]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0-rc.10+113...21.1.0+114
[21.2.0+115]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.1.0+114...21.2.0+115
[21.3.0-rc.1+116]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.2.0+115...21.3.0-rc.1+116
[21.3.0-rc.2+117]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.3.0-rc.1+116...21.3.0-rc.2+117
[21.3.0-rc.3+118]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.3.0-rc.2+117...21.3.0-rc.3+118
[21.3.0-rc.4+119]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.3.0-rc.3+118...21.3.0-rc.4+119
[21.3.0+121]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.3.0-rc.5+120...21.3.0+121
[21.3.0-rc.5+120]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.3.0-rc.4+119...21.3.0-rc.5+120
[21.4.0+122]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.3.0+121...21.4.0+122
[21.5.0-rc.1+123]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.4.0+122...21.5.0-rc.1+123
[21.5.0-rc.2+124]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.5.0-rc.1+123...21.5.0-rc.2+124

[21.5.0-rc.3+125]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.5.0-rc.2+124...21.5.0-rc.3+125
[21.5.0+126]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.5.0-rc.3+125...21.5.0+126
[21.6.0+127]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.5.0+126...21.6.0+127
[21.7.0+128]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.6.0+127...21.7.0+128
[21.7.1+129]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.7.0+128...21.7.1+129
[21.7.2+130]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.7.1+129...21.7.2+130

[21.7.3+131]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.7.2+130...21.7.3+131
[22.0.0+220]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/21.7.3+131...22.0.0+220
[22.2.0+222]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.1.0+221...22.2.0+222
[22.1.0+221]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.0.0+220...22.1.0+221
[22.3.0+223]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.2.0+222...22.3.0+223
[22.4.0+224]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.3.0+223...22.4.0+224
[22.5.0+226]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.4.0+224...22.5.0+226
[22.5.1-rc.1+227]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.5.0+226...22.5.1-rc.1+227
[22.5.1+228]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.5.0+226...22.5.1+228
[22.5.2+229]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.5.1+228...22.5.2+229
[22.6.0+230]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.5.2+229...22.6.0+230
[22.7.0+231]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.6.0+230...22.7.0+231
[22.8.1+234]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.8.0+233...22.8.1+234
[22.8.0+233]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.7.0+232...22.8.0+233
[22.7.0+232]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.7.0+231...22.7.0+232
[22.9.0+235]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.8.1+234...22.9.0+235
[22.9.1+236]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.0+235...22.9.1+236
[22.9.2+237]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.1+236...22.9.2+237
[22.9.3+238]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.2+237...22.9.3+238
[22.9.4+239]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.3+238...22.9.4+239
[22.9.5+240]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.4+239...22.9.5+240
[22.9.5+241]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.5+240...22.9.5+241
[22.10.0+242]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.9.3+238...22.10.0+242
[22.10.1-rc.1+243]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.10.0+242...22.10.1-rc.1+243
[22.10.1-rc.2+244]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.10.1-rc.1+243...22.10.1-rc.2+244
[22.10.1-rc.4+245]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.10.1-rc.2+244...22.10.1-rc.4+245
[22.10.1-rc.5+246]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.10.1-rc.4+245...22.10.1-rc.5+246
[22.10.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.10.1-rc.5+246...22.10.1+247
[22.11.0]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.10.1+247...22.11.0+248
[22.11.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.11.0+248...22.11.1+249
[22.11.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.11.1+249...22.11.2+250
[22.11.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.11.2+250...22.11.3+251
[22.11.4]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.11.3+251...22.11.4+252
[22.12.0-rc.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.11.4+252...22.12.0-rc.1+253
[22.12.0-rc.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.1+253...22.12.0-rc.2+254
[22.12.0-rc.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.2+254...22.12.0-rc.3+255
[22.12.0-rc.4]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.3+255...22.12.0-rc.4+256
[22.12.0-rc.5]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.4+256...22.12.0-rc.5+257
[22.12.0-rc.6]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.5+257...22.12.0-rc.6+258
[22.12.0-rc.7+259]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.6+258...22.12.0-rc.7+259
[22.12.0-rc.8]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.7+259...22.12.0-rc.8+260
[22.12.0-rc.9]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0-rc.8+260...22.12.0-rc.9+261
[22.12.0]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.11.4...22.12.0+262

[22.12.1-rc.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.0+262...22.12.1-rc.1+263

[22.12.1-rc.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.1+263...22.12.1-rc.2+264
[22.12.1-rc.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.2+264...22.12.1-rc.3+265
[22.12.1-rc.4]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.3+265...22.12.1-rc.4+266
[22.12.1-rc.5]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.4+266...22.12.1-rc.5+267
[22.12.1-rc.6]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.5+267...22.12.1-rc.6+268
[22.12.1-rc.7]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.6+268...22.12.1-rc.7+269
[22.12.1-rc.8]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.7+269...22.12.1-rc.8+270
[22.12.1-rc.9]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.8+270...22.12.1-rc.9+271
[22.12.1-rc.10]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.9+271...22.12.1-rc.10+272
[22.12.1-rc.11]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.10+272...22.12.1-rc.11+273
[22.12.1-rc.12]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.11+273...22.12.1-rc.12+274
[22.12.1-rc.13]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.12+274...22.12.1-rc.13+275
[22.12.1-rc.14]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.13+275...22.12.1-rc.14+276
[22.12.1-rc.15]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.14+276...22.12.1-rc.15+277
[22.12.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.1-rc.15+277...22.12.2+278
[22.12.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.2+278...22.12.3+279
[22.13.0-rc.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.0-rc.1+280...22.13.0-rc.2+282
[22.13.0-rc.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.3+279...22.13.0-rc.1+280
[22.13.0-rc.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.0-rc.2+282...22.13.0-rc.3+283
[22.13.0-rc.4]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.0-rc.3+283...22.13.0-rc.4+284
[22.13.0]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.12.3+279...22.13.0+286
[22.13.0-rc.5]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.0-rc.4+284...22.13.0-rc.5+285
[22.13.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.0+286...22.13.1+287
[22.13.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.1+287...22.13.2+288
[22.14.0]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.3+289...22.14.0+295
[22.13.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.2+288...22.13.3+289
[22.14.0-rc.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.13.3+289...22.14.0-rc.1+290
[22.14.0-rc.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.0-rc.1+290...22.14.0-rc.2+291
[22.14.0-rc.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.0-rc.2+291...22.14.0-rc.3+292
[22.14.0-rc.4]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.0-rc.3+292...22.14.0-rc.4+293
[22.14.0-rc.5]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.0-rc.4+293...22.14.0-rc.5+294
[22.14.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.0+295...22.14.1+296
[22.14.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.1+296...22.14.2+297
[22.14.3]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.2+297...22.14.3+298
[22.14.4]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.3+298...22.14.4+299
[22.14.5]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.4+299...22.14.5+300
[22.15.0-rc.1]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.14.5+300...22.15.0-rc.1+301
[22.15.0-rc.2]: https://github.com/purrfecto114-lgtm/e1547_plus/compare/22.15.0-rc.1+301...22.15.0-rc.2+302
