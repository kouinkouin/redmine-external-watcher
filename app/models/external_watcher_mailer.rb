# frozen_string_literal: true

class ExternalWatcherMailer < Mailer
  # +user+ is always the anonymous user: Redmine renders the mail with that
  # user's permissions, so links and macros in the note reveal nothing private.
  def note_added(user, journal, email)
    @issue = journal.journalized
    @journal = journal
    @author = journal.user
    @user = user
    if @issue.visible?(user)
      @issue_url = url_for(controller: 'issues', action: 'show', id: @issue, anchor: "change-#{journal.id}")
    end

    redmine_headers 'Project' => @issue.project.identifier, 'Issue-Id' => @issue.id
    message_id journal
    references @issue

    mail to: email,
         subject: "[#{@issue.project.name} - #{@issue.tracker.name} ##{@issue.id}] #{@issue.subject}"
    # Set by Mailer#mail; do not disclose the author's login outside.
    headers['X-Redmine-Sender'] = nil
  end

  # One mail per address, so that recipients do not see each other.
  def self.deliver_note_added(journal)
    journal.journalized.external_watchers.pluck(:email).each do |email|
      note_added(User.anonymous, journal, email).deliver_later
    end
  end
end
