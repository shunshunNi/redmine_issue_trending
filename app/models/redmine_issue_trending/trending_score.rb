# frozen_string_literal: true

class RedmineIssueTrending::TrendingScore < ApplicationRecord
  self.table_name = 'redmine_issue_trending_scores'

  belongs_to :snapshot, class_name: 'RedmineIssueTrending::TrendingSnapshot'
  belongs_to :issue

  scope :top, ->(n) { order(score: :desc).limit(n) }
end
