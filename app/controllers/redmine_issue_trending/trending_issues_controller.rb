# frozen_string_literal: true

class RedmineIssueTrending::TrendingIssuesController < ApplicationController
  before_action :require_login, :set_snapshot, :set_limit, :set_snapshots

  def index
    @scores = @snapshot&.scores
                       &.top(@limit)
                       &.includes(issue: %i[project tracker status])
  end

  private

  def trending_params
    params.permit(:snapshot_id, :limit)
  end

  def set_snapshot
    @snapshot = if trending_params[:snapshot_id].present?
                  RedmineIssueTrending::TrendingSnapshot.find(trending_params[:snapshot_id])
                else
                  RedmineIssueTrending::TrendingSnapshot.latest
                end
  end

  def set_limit
    @limit = (trending_params[:limit] || 20).to_i.clamp(1, 100)
  end

  def set_snapshots
    @snapshots = RedmineIssueTrending::TrendingSnapshot.order(calculated_at: :desc).limit(30)
  end
end
