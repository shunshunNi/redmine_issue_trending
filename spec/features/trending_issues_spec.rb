# frozen_string_literal: true

require_relative '../rails_helper'

RSpec.describe 'Trending Issues', driver: :null do
  let!(:user) do
    u = create(:user, admin: true, language: 'en')
    u.password = 'password'
    u.password_confirmation = 'password'
    u.save!
    u
  end

  def login
    @playwright_page.goto('/login')
    @playwright_page.locator('#username').fill(user.login)
    @playwright_page.locator('#password').fill('password')
    @playwright_page.locator('[name="login"]').click
    @playwright_page.wait_for_url('/my/page')
  end

  before { login }

  context 'without a snapshot' do
    it 'shows the no-data message' do
      @playwright_page.goto('/trending_issues')
      expect(@playwright_page.locator('.nodata')).to have_text('No trending data available')
    end
  end

  context 'with a snapshot' do
    let!(:snapshot) { create(:trending_snapshot) }
    let!(:project)  { create(:project) }
    let!(:issue)    { create(:issue, project: project, subject: 'Test issue') }
    let!(:score)    { create(:trending_score, snapshot: snapshot, issue: issue, score: 10.0) }

    it 'displays the issue title' do
      @playwright_page.goto('/trending_issues')
      expect(@playwright_page.locator('.rit-table')).to have_text('Test issue')
    end

    it 'updates the limit URL parameter when the count select changes' do
      @playwright_page.goto('/trending_issues')
      @playwright_page.expect_navigation do
        @playwright_page.locator('select[name="limit"]').select_option(value: '10')
      end
      expect(@playwright_page).to have_url(/limit=10/)
    end

    it 'updates the snapshot_id URL parameter when the snapshot select changes' do
      older = create(:trending_snapshot, calculated_at: 1.day.ago)
      create(:trending_score, snapshot: older, issue: issue, score: 5.0)

      @playwright_page.goto('/trending_issues')
      @playwright_page.expect_navigation do
        @playwright_page.locator('select[name="snapshot_id"]').select_option(value: older.id.to_s)
      end
      expect(@playwright_page).to have_url(/snapshot_id=#{older.id}/)
    end
  end
end
