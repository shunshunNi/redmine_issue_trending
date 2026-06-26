# frozen_string_literal: true

Redmine::Plugin.register :redmine_issue_trending do
  name        'Redmine Issue Trending'
  author      'nisshy'
  description 'Shows trending Redmine issues based on reactions and comments'
  version     '1.0.0'
  url         'https://github.com/shunshunNi/redmine_issue_trending'
  author_url  'https://github.com/shunshunNi'

  requires_redmine version_or_higher: '6.1'

  menu :top_menu,
       :redmine_issue_trending,
       { controller: 'redmine_issue_trending/trending_issues', action: 'index' },
       caption: :label_trending_issues,
       if: proc { User.current.logged? }

  menu :application_menu,
       :redmine_issue_trending,
       { controller: 'redmine_issue_trending/trending_issues', action: 'index' },
       caption: :label_trending_issues,
       if: proc { User.current.logged? }
end
