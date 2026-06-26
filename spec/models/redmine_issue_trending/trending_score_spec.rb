# frozen_string_literal: true

require_relative '../../spec_helper'

RSpec.describe RedmineIssueTrending::TrendingScore do
  describe '.top' do
    it 'returns the given number of records ordered by score descending' do
      snapshot = create(:trending_snapshot)
      issue1   = create(:issue)
      issue2   = create(:issue)
      create(:trending_score, snapshot: snapshot, issue: issue1, score: 5.0)
      create(:trending_score, snapshot: snapshot, issue: issue2, score: 10.0)

      result = snapshot.scores.top(2)
      expect(result.map(&:score)).to eq [10.0, 5.0]
    end

    it 'caps the number of returned records' do
      snapshot = create(:trending_snapshot)
      3.times { create(:trending_score, snapshot: snapshot, issue: create(:issue)) }

      expect(snapshot.scores.top(2).size).to eq 2
    end
  end
end
