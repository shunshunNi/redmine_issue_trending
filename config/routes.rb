# frozen_string_literal: true

get 'trending_issues', to: 'redmine_issue_trending/trending_issues#index',
                       as: :redmine_issue_trending_root
