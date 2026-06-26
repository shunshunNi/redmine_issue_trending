# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

A Redmine 6.1+ plugin that displays "trending" issues ranked by a Hacker-News-style score (time-decayed comments, reactions, and updates).
Depends on Redmine 6.x's `reactions` feature. It does not run standalone — it loads inside a Redmine host (under `<redmine>/plugins/`).
Run all Rake/RSpec/RuboCop commands from the **Redmine root**.

## Tech stack
Ruby / Rails (Redmine host), Stimulus (view JS), RSpec + FactoryBot, Capybara + playwright-ruby-client (feature specs), rubocop-rails.

## Key files
- `app/models/redmine_issue_trending/trending_snapshot.rb` — **the scoring engine**.
  Time decay `1/(days+1)^GRAVITY` aggregated in SQL, weighted sum of comments/reactions/updates, then bulk-inserts only the top-ranked rows. Tuning constants (GRAVITY/LOOK_BACK/each WEIGHT/max rows) sit at the top of the file.
- `app/models/redmine_issue_trending/trending_score.rb` — one score row per (snapshot, issue). Scores are precomputed in batch, never at request time.
- `app/controllers/.../trending_issues_controller.rb` — just reads the latest or a chosen snapshot. `limit` is clamped to 1..100.
- `app/views/.../index.html.erb` + `assets/javascripts/redmine_issue_trending.js` — Stimulus (`data-controller="trending"`) reloads on `limit`/`snapshot_id` change.
- `lib/tasks/redmine_issue_trending.rake` — `calculate_scores` / `cleanup_snapshots` (meant for cron).
- `db/migrate/` — `redmine_issue_trending_snapshots` / `_scores` tables.
- `spec/factories/redmine_factories.rb` — minimal Redmine model factories (registered only if undefined). `spec/support/playwright.rb` — exposes `@playwright_page` via a null driver.

## Commands (from Redmine root)
```bash
bundle exec rake redmine:plugins:migrate NAME=redmine_issue_trending
bundle exec rake redmine:plugins:redmine_issue_trending:calculate_scores   # likewise cleanup_snapshots
bundle exec rspec plugins/redmine_issue_trending/spec   # HEADLESS=0 to show the browser
bundle exec rubocop
```
