# frozen_string_literal: true

module RedmineExternalWatcher
  class Hooks < Redmine::Hook::ViewListener
    # Rendered at the end of the sidebar of every page, i.e. below the core
    # watchers list on an issue page. The partial skips all other pages.
    render_on :view_layouts_base_sidebar, partial: 'external_watchers/sidebar'
  end
end
