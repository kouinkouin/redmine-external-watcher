# frozen_string_literal: true

require File.expand_path('../test_helper', __dir__)

class ExternalWatcherTest < ActiveSupport::TestCase
  EMAIL = 'client@example.org'

  def setup
    User.current = nil
    ActionMailer::Base.deliveries.clear
    @issue = Issue.find(1)
    @issue.external_watchers.create!(email: EMAIL)
  end

  def test_email_is_normalized_validated_and_unique_per_issue
    assert_equal 'a@b.org', ExternalWatcher.new(email: ' A@B.org ').email
    assert_not @issue.external_watchers.build(email: 'foo').valid?
    assert_not @issue.external_watchers.build(email: "a@b.org\nBcc: c@d.org").valid?
    assert_not @issue.external_watchers.build(email: 'CLIENT@example.org').valid?
    assert Issue.find(2).external_watchers.build(email: EMAIL).valid?
  end

  def test_note_is_sent_without_attribute_changes
    update_issue('Hello *client*', status_id: 2)

    mail = external_mails.sole
    assert_equal [EMAIL], mail.to
    assert_nil mail['X-Redmine-Sender']
    [mail.text_part, mail.html_part].each do |part|
      body = part.body.decoded
      assert_includes body, 'Hello'
      assert_not_includes body, 'Assigned'
      assert_not_includes body, 'Status'
    end
  end

  def test_each_address_gets_its_own_mail
    @issue.external_watchers.create!(email: 'other@example.org')
    update_issue('Hello')
    assert_equal [[EMAIL], ['other@example.org']], external_mails.map(&:to).sort
  end

  def test_note_is_sent_even_if_note_notifications_are_disabled
    with_settings notified_events: [] do
      update_issue('Hello')
    end
    assert_equal 1, external_mails.size
  end

  def test_change_without_note_is_not_sent
    update_issue('', status_id: 2)
    assert_empty external_mails
  end

  def test_private_note_is_not_sent
    update_issue('Secret', status_id: 2, private_notes: true)
    assert_empty external_mails
  end

  def test_note_is_not_sent_when_notifications_are_turned_off
    @issue.init_journal(User.find(2), 'Hello')
    @issue.current_journal.notify = false
    @issue.save!
    assert_empty external_mails
  end

  def test_link_is_only_present_when_the_issue_is_public
    update_issue('Hello')
    assert_includes external_mails.last.text_part.body.decoded, '/issues/1#change-'

    @issue.project.update!(is_public: false)
    @issue = Issue.find(1)
    update_issue('Hello again')
    assert_equal 2, external_mails.size
    assert_not_includes external_mails.last.text_part.body.decoded, '/issues/1'
  end

  def test_watchers_are_deleted_with_the_issue
    assert_difference('ExternalWatcher.count', -1) {@issue.destroy}
  end

  private

  def update_issue(notes, attributes = {})
    @issue.init_journal(User.find(2), notes)
    @issue.attributes = attributes
    @issue.save!
  end

  def external_mails
    ActionMailer::Base.deliveries.select {|mail| mail.to.any? {|to| to.end_with?('@example.org')}}
  end
end
