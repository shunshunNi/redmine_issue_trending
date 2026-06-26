# frozen_string_literal: true

FactoryBot.define do
  factory :trending_snapshot, class: 'RedmineIssueTrending::TrendingSnapshot' do
    calculated_at { Time.current }
  end

  factory :trending_score, class: 'RedmineIssueTrending::TrendingScore' do
    association :snapshot, factory: :trending_snapshot
    association :issue
    score { 1.0 }
    comments_count { 0 }
  end
end
