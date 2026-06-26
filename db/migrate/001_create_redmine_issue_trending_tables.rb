# frozen_string_literal: true

class CreateRedmineIssueTrendingTables < ActiveRecord::Migration[7.2]
  def change
    create_table :redmine_issue_trending_snapshots do |t|
      t.datetime :calculated_at, null: false
      t.timestamps
    end

    create_table :redmine_issue_trending_scores do |t|
      t.references :snapshot, null: false,
                              foreign_key: { to_table: :redmine_issue_trending_snapshots }
      t.bigint :issue_id, null: false
      t.float  :score,    null: false, default: 0.0
      t.timestamps
    end

    add_index :redmine_issue_trending_scores, [:snapshot_id, :score]
    add_index :redmine_issue_trending_scores, [:snapshot_id, :issue_id], unique: true
  end
end
