# frozen_string_literal: true

module RedmineExternalWatcher
  class Hooks < Redmine::Hook::ViewListener
    # Last hook of the issue sidebar, right above the core watchers list.
    render_on :view_issues_sidebar_queries_bottom, partial: 'external_watchers/sidebar'
  end
end
