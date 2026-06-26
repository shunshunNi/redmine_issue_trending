# frozen_string_literal: true

# Minimal Redmine model factories for standalone testing (without lychee-dev).
# Each factory is defined only if not already registered (e.g. by another plugin).

[
  [:issue_status, lambda {
    FactoryBot.define do
      factory(:issue_status) do
        sequence(:name) do |i|
          "issue_status_#{i}"
        end
      end
    end
  }],
  [:issue_priority, lambda {
    FactoryBot.define do
      factory(:issue_priority) do
        sequence(:name) do |i|
          "issue_priority_#{i}"
        end
      end
    end
  }],
  [:tracker, lambda {
    FactoryBot.define do
      factory :tracker do
        sequence(:name) { |i| "tracker_#{i}" }
        default_status { IssueStatus.first || FactoryBot.create(:issue_status) }
      end
    end
  }],
  [:user, lambda {
    FactoryBot.define do
      factory :user do
        sequence(:login)     { |i| "user_#{i}" }
        sequence(:mail)      { |i| "user_#{i}@example.com" }
        firstname { 'first' }
        lastname  { 'last' }
        language  { 'ja' }
      end
    end
  }],
  [:project, lambda {
    FactoryBot.define do
      factory :project do
        sequence(:name)       { |n| "Project ##{n}" }
        sequence(:identifier) { |n| "project_#{n}" }
        trackers { FactoryBot.create_list(:tracker, 1) }
      end
    end
  }],
  [:issue, lambda {
    FactoryBot.define do
      factory :issue do
        subject  { 'issue' }
        status   { IssueStatus.first   || FactoryBot.create(:issue_status) }
        priority { IssuePriority.first || FactoryBot.create(:issue_priority) }
        author   { User.logged.first   || FactoryBot.create(:user) }
        association :project

        after(:build) do |issue|
          issue.tracker = issue.project.trackers.first ||
                          FactoryBot.create(:tracker).tap { |t| issue.project.trackers << t }
        end
      end
    end
  }],
  [:journal, lambda {
    FactoryBot.define do
      factory :journal do
        journalized_type { 'Issue' }
        association :journalized, factory: :issue
        association :user
        notes { nil }
        created_on { Time.current }
      end
    end
  }]
].each do |name, definition|
  definition.call unless FactoryBot.factories.any? { |f| f.name == name }
end
