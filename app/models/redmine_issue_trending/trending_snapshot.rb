# frozen_string_literal: true

class RedmineIssueTrending::TrendingSnapshot < ApplicationRecord
  self.table_name = 'redmine_issue_trending_snapshots'

  has_many :scores, class_name: 'RedmineIssueTrending::TrendingScore',
                    foreign_key: :snapshot_id, dependent: :delete_all

  GRAVITY   = 1.5
  LOOK_BACK = 30.days

  # Score weights
  WEIGHT_COMMENT      = 3.0
  WEIGHT_ISSUE_LIKE   = 2.0
  WEIGHT_JOURNAL_LIKE = 1.5
  WEIGHT_UPDATE       = 1.0

  # Only the top-scoring issues are persisted per snapshot to keep the table small.
  MAX_SCORES = 100

  def self.latest
    order(calculated_at: :desc).first
  end

  def self.calculate!
    snapshot = create!(calculated_at: Time.current)
    snapshot.populate_scores!
    snapshot
  end

  def self.cleanup_old_snapshots!(keep_days: 30)
    where(calculated_at: ...keep_days.days.ago).destroy_all
  end

  def populate_scores!
    since         = LOOK_BACK.ago
    journal_base  = Journal.where(journalized_type: 'Issue')
    score_aggregates = aggregate_issue_scores(journal_base, since)
    today         = Time.zone.today
    now           = Time.current

    open_issues = Issue.open.joins(:project).merge(Project.active).pluck(:id, :updated_on)
    rows = open_issues.map do |issue_id, updated_on|
      build_score_row(issue_id, updated_on, today, now, score_aggregates)
    end
    # Keep only the highest-scoring issues so the snapshot stays bounded.
    top_rows = rows.sort_by { |row| -row[:score] }.first(MAX_SCORES)
    RedmineIssueTrending::TrendingScore.insert_all!(top_rows) if top_rows.any?
  end

  private

  def aggregate_issue_scores(journal_base, since)
    decay_sql = ->(col) { "SUM(1.0 / POWER(CURRENT_DATE - DATE(#{col}) + 1, #{GRAVITY}))" }
    # Aggregate scores at issue level in SQL to avoid returning one row per (issue × date).
    recent_comment_journals = journal_base.where.not(notes: [nil, '']).where(created_on: since..)
    {
      comment_score: recent_comment_journals.group(:journalized_id)
                                            .pluck(:journalized_id, Arel.sql(decay_sql.call('created_on'))).to_h,
      comments_count: recent_comment_journals.group(:journalized_id).count,
      journal_like_score: journal_base.joins(:reactions).where(reactions: { created_at: since.. })
                                      .group(:journalized_id)
                                      .pluck(:journalized_id, Arel.sql(decay_sql.call('reactions.created_at'))).to_h,
      issue_like_score: Issue.joins(:reactions).where(reactions: { created_at: since.. })
                             .group(:id)
                             .pluck(:id, Arel.sql(decay_sql.call('reactions.created_at'))).to_h
    }
  end

  def build_score_row(issue_id, updated_on, today, now, score_aggregates)
    days_since_update = (today - updated_on.to_date).to_i
    update_score      = 1.0 / ((days_since_update + 1)**GRAVITY)
    score = (score_aggregates[:comment_score][issue_id].to_f      * WEIGHT_COMMENT) +
            (score_aggregates[:issue_like_score][issue_id].to_f   * WEIGHT_ISSUE_LIKE) +
            (score_aggregates[:journal_like_score][issue_id].to_f * WEIGHT_JOURNAL_LIKE) +
            (update_score                                         * WEIGHT_UPDATE)

    { snapshot_id: id, issue_id: issue_id, score: score,
      comments_count: score_aggregates[:comments_count][issue_id].to_i,
      created_at: now, updated_at: now }
  end
end
