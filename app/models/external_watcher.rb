# frozen_string_literal: true

class ExternalWatcher < ApplicationRecord
  belongs_to :issue

  normalizes :email, with: ->(email) {email.strip.downcase}

  validates :email,
            presence: true,
            length: {maximum: 254},
            uniqueness: {scope: :issue_id, case_sensitive: false}
  validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}, allow_blank: true

  scope :sorted, -> {order(:email)}
end
