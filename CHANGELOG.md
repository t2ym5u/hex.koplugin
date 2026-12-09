# Changelog

All notable changes to this project will be documented in this file.

## [1.2.2] - 2026-12-09

### Changed
- Picks up game-common 1.26.0: countdowns and timers measure fractions of a
  second (a round ends on time), and in the board zoom several short drags
  add up.

## [1.2.1] - 2026-12-09

### Changed
- Picks up game-common 1.25.0: board zoom with clue bands on every side,
  board refreshes through the screen.
- Zoomed in, the view moves onto the AI's stone (or the stone it swapped) and
  onto a suggested move when they are out of view, as in Go.
- Thick grid lines from the shared Display setting (title-bar menu →
  Display) now reach the cell outlines and the outline of White's edges.
  Thin grid lines draw exactly as before.

### Fixed
- Closing the game frees the search tree Hard keeps between its moves
  (several MB on a large board), instead of keeping it until the next game.
- A move, undo or the computer's move now repaints the board through the
  screen. It marked only the board widget dirty, which KOReader does not
  repaint (it showed only because the status line repainted the whole screen);
  `test_refresh_spec.lua` checks it.

## [1.2.0] - 2026-12-09

### Added
- Zoom for the boards whose cells are under 7 mm (11×11 and 9×9, and 7×7 in
  landscape): title-bar menu → "Zoom in on the board" shows part of the
  board magnified, cells about 8 mm wide; drag on the board to move the
  view, a grey dashed edge marks where the board goes on. Taps act on the
  cell under the finger. "Show the whole board" goes back; the choice is
  kept. Smaller boards are unchanged.
- "Suggest a move" in the menu, against the computer on your turn: the
  engine looks for your best move at the Hard level (no longer than its own
  Hard move) and shades that cell on the board without playing it. The next
  move, undo or new game clears it. With the swap rule, it also weighs
  swapping your opponent's opening stone, and says so when that is best.

### Changed
- Picks up game-common 1.24.0: the shared Display setting (larger text,
  thicker grid lines, landscape controls on the left), Records and Daily
  Challenge solves, board zoom where cells are small.


## [1.1.10] - 2026-12-09

### Changed
- Picks up game-common 1.23.0: timers and play time stop while the reader
  sleeps, and a saved game that can no longer be read offers to start a new
  one instead of keeping the game from opening.

## [1.1.9] - 2026-12-09

### Changed
- Picks up game-common 1.22.1: the category table knows the games released
  on 2026-11-30. No change to this game.

## [1.1.8] - 2026-11-30

### Changed
- Picks up game-common 1.22.0: grid topology and hexagon drawing for the new
  board variants, and the Daily Challenge's board of the day. No change to
  this game.

## [1.1.7] - 2026-11-24

### Changed
- Picks up game-common 1.20.0: a deferred action (timer tick, computer's
  move, card flip) no longer runs once the game is closed or a new game has
  started, and the game is saved a few seconds after a move instead of after
  every one, and at once on close, suspend or power-off.

## [1.1.6] - 2026-11-24

### Changed
- Picks up game-common 1.19.0: with the Dashboard installed, the title bar's
  close icon becomes a house that goes back to it.

## [1.1.5] - 2026-11-24

### Changed
- Picks up game-common 1.18.0: a status line cut off with "…" opens in full
  when tapped, so a long hint can be read.

## [1.1.4] - 2026-11-18

### Changed
- Picks up game-common 1.17.0 (a board redraw fix used by chess, binairo and
  tatami; no change in this game).

## [1.1.3] - 2026-11-12

### Changed
- Picks up game-common 1.16.0: games for two readers (new Two readers
  category) and the shared Start / Join dialog.

## [1.1.2] - 2026-11-04

### Fixed
- A game no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [1.1.1] - 2026-11-04

### Changed
- Uses less memory: the game loads when you open it, not when KOReader
  starts, so it no longer takes memory or startup time while unplayed.

## [1.1.0] - 2026-11-04

### Changed
- The computer answers in about 2.5 s at most on an e-reader, instead of up
  to 8 s per move at Hard (4 s at Medium) on 11×11. On a Kobo, Hard now
  thinks for at most 2.3 s, Medium 2 s, Easy 1 s.
- Hard keeps what it worked out between moves (the analysis of the line
  actually played), and its random playouts run ~10% faster, which wins back
  part of the shorter thinking time. On a slow e-reader Hard on 11×11 is
  weaker than before: it won 35 of 80 test games on 11×11 and 14 of 40 on
  9×9 against the old 8-second version (Medium and 7×7 Hard: unchanged). On
  a fast device, where the time cap is never reached, Hard is as strong as
  before or slightly stronger.

## [1.0.3] - 2026-11-03

### Changed
- Picks up game-common 1.11.0: the shared on-screen keyboard (where used)
  gives every key the same letter size, and the no-repeat history helper.

## [1.0.2] - 2026-11-02

### Changed
- Picks up game-common 1.10.0: the shared Tools → Games menu also lists
  the games' new "· multiplayer" entries under Party & quiz.

## [1.0.1] - 2026-11-02

### Changed
- Listed under **Tools → Games**, grouped by category, instead of its own
  entry in the Tools menu (game-common 1.9.1).

## [1.0.0] - 2026-10-30

### Added
- Hex on a 7×7, 9×9 or 11×11 rhombus of hexagons. Black joins the top and
  bottom edges (solid black bands), White the left and right edges (hollow
  bands); the winning chain is shaded once the game is won.
- Against the computer (play Black or White) or two players on one device.
- Optional swap (pie) rule: on White's first turn a "Swap" button takes over
  Black's opening stone, mirrored across the long diagonal. The computer
  swaps central openings, and opens on an edge row itself when you may swap.
- Computer opponent: Monte Carlo tree search with RAVE statistics and
  bridge-saving playouts, three levels (easy / medium / hard). It always takes
  a winning cell and always blocks a single losing one.
- Undo (against the computer, takes back its reply and your move together),
  auto-save and restore of the game in progress.
