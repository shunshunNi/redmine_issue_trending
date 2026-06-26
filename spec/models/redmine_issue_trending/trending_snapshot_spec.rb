# frozen_string_literal: true

require_relative '../../spec_helper'

RSpec.describe RedmineIssueTrending::TrendingSnapshot do
  describe '.latest' do
    it 'returns the most recent snapshot' do
      create(:trending_snapshot, calculated_at: 2.days.ago)
      new = create(:trending_snapshot, calculated_at: 1.hour.ago)
      expect(described_class.latest).to eq new
    end
  end

  describe '.cleanup_old_snapshots!' do
    it 'deletes snapshots older than 30 days' do
      create(:trending_snapshot, calculated_at: 31.days.ago)
      fresh = create(:trending_snapshot, calculated_at: 1.day.ago)
      described_class.cleanup_old_snapshots!
      expect(described_class.all).to contain_exactly(fresh)
    end
  end

  describe '.calculate!' do
    let(:project) { create(:project) }
    let(:issue)   { create(:issue, project: project) }

    it 'creates a snapshot and generates scores' do
      issue # create
      expect { described_class.calculate! }.to change(described_class, :count).by(1)
    end

    it 'generates a score for open issues' do
      issue
      snapshot = described_class.calculate!
      expect(snapshot.scores.map(&:issue_id)).to include(issue.id)
    end
  end

  describe '#populate_scores!' do
    let(:project) { create(:project) }
    let(:issue)   { create(:issue, project: project) }
    let(:user)    { create(:user) }

    it 'scores an issue with comments higher than one without' do
      issue_with_comment = create(:issue, project: project)
      create(:journal, journalized: issue_with_comment, user: user,
                       notes: 'some comment', created_on: Time.current)

      issue_no_comment = create(:issue, project: project)

      snapshot = described_class.calculate!
      score_with    = snapshot.scores.find_by(issue_id: issue_with_comment.id)&.score.to_f
      score_without = snapshot.scores.find_by(issue_id: issue_no_comment.id)&.score.to_f

      expect(score_with).to be > score_without
    end

    it "persists at most #{described_class::MAX_SCORES} scores" do
      (described_class::MAX_SCORES + 5).times { create(:issue, project: project) }

      snapshot = described_class.calculate!
      expect(snapshot.scores.count).to eq described_class::MAX_SCORES
    end
  end
end
