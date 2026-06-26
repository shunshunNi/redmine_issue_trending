# frozen_string_literal: true

class AddCommentsCountToRedmineIssueTrendingScores < ActiveRecord::Migration[7.2]
  def change
    add_column :redmine_issue_trending_scores, :comments_count, :integer, null: false, default: 0
  end
end
