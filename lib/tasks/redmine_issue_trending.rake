# frozen_string_literal: true

namespace :redmine do
  namespace :plugins do
    namespace :redmine_issue_trending do
      desc <<~DESC
        Calculate trending scores for issues.
        Recommended crontab: 0 2 * * * cd /path/to/redmine && bundle exec rake redmine:plugins:redmine_issue_trending:calculate_scores RAILS_ENV=production
      DESC
      task calculate_scores: :environment do
        snapshot = RedmineIssueTrending::TrendingSnapshot.calculate!
        puts "Done. snapshot_id=#{snapshot.id} calculated_at=#{snapshot.calculated_at}"
      end

      desc <<~DESC
        Delete trending snapshots older than KEEP_DAYS (default: 30).
        Recommended crontab: 0 3 * * * cd /path/to/redmine && bundle exec rake redmine:plugins:redmine_issue_trending:cleanup_snapshots RAILS_ENV=production
      DESC
      task cleanup_snapshots: :environment do
        keep_days = ENV['KEEP_DAYS'].presence&.to_i || 30
        deleted = RedmineIssueTrending::TrendingSnapshot.cleanup_old_snapshots!(keep_days: keep_days)
        puts "Done. deleted #{deleted.size} snapshot(s) older than #{keep_days} days."
      end
    end
  end
end
