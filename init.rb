# frozen_string_literal: true

Redmine::Plugin.register :redmine_external_watcher do
  name 'External watchers'
  author 'kouinkouin'
  description 'Emails new issue notes to addresses that have no Redmine account'
  version '0.1.0'
  url 'https://github.com/kouinkouin/redmine-external-watcher'
  requires_redmine version_or_higher: '7.0'

  project_module :issue_tracking do
    permission :view_external_watchers, {}, read: true
    permission :manage_external_watchers, {external_watchers: [:create, :destroy]}, require: :member
  end
end

# This file is evaluated from a to_prepare block, so the reloadable models are
# patched again after each code reload.
Issue.include RedmineExternalWatcher::IssuePatch
Journal.include RedmineExternalWatcher::JournalPatch
RedmineExternalWatcher::Hooks
