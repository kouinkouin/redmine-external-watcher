# frozen_string_literal: true

module RedmineExternalWatcher
  module JournalPatch
    extend ActiveSupport::Concern

    included do
      after_create_commit :notify_external_watchers
    end

    private

    # Private notes are never sent: external watchers have no permissions that
    # could be checked.
    def notify_external_watchers
      return if !notify? || notes.blank? || private_notes?

      ExternalWatcherMailer.deliver_note_added(self)
    end
  end
end
