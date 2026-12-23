# frozen_string_literal: true

class ExternalWatchersController < ApplicationController
  before_action :find_issue, :authorize

  def create
    @external_watcher = @issue.external_watchers.build(email: params.dig(:external_watcher, :email).to_s)
    @external_watcher.save
    respond
  end

  def destroy
    @issue.external_watchers.find(params[:id]).destroy
    respond
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  private

  # ApplicationController#find_issue reads params[:id], which is the watcher here.
  def find_issue
    @issue = Issue.find(params[:issue_id])
    raise Unauthorized unless @issue.visible?

    @project = @issue.project
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def respond
    respond_to do |format|
      format.js {render :update}
      format.html do
        if @external_watcher&.errors.present?
          flash[:error] = @external_watcher.errors.full_messages.to_sentence
        end
        redirect_to issue_path(@issue)
      end
    end
  end
end
