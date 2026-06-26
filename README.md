# redmine_issue_trending

A Redmine plugin that surfaces trending issues based on comment activity, reactions, and recent updates.

## Features

- Scores issues based on comments, reactions, and how recently they were updated
- Scores are persisted daily by a scheduled batch job — no per-request computation overhead
- Displays the top issues on a dedicated page linked from the top menu

## Requirements

- Redmine 6.1 or higher
- Ruby 3.x / Rails 7.x

## Installation

```bash
cd /path/to/redmine/plugins
git clone https://github.com/shunshunNi/redmine_issue_trending
cd ..
bundle install
bundle exec rake redmine:plugins:migrate NAME=redmine_issue_trending RAILS_ENV=production
```

Restart Redmine.

## Score Algorithm

The score algorithm is based on the Hacker News ranking algorithm.

## Scheduled Score Calculation

Run the Rake task once to bootstrap, then schedule it for daily updates:

```bash
bundle exec rake redmine:plugins:redmine_issue_trending:calculate_scores RAILS_ENV=production
```

Old snapshots are pruned by a separate task:

```bash
bundle exec rake redmine:plugins:redmine_issue_trending:cleanup_snapshots RAILS_ENV=production
```

Example crontab entries:

```
0 2 * * * cd /path/to/redmine && bundle exec rake redmine:plugins:redmine_issue_trending:calculate_scores RAILS_ENV=production
0 3 * * * cd /path/to/redmine && bundle exec rake redmine:plugins:redmine_issue_trending:cleanup_snapshots RAILS_ENV=production
```

## License

MIT
