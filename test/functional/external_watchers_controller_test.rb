# frozen_string_literal: true

require File.expand_path('../test_helper', __dir__)

class ExternalWatchersControllerTest < Redmine::ControllerTest
  def setup
    User.current = nil
    @request.session[:user_id] = 2
    Role.find(1).add_permission!(:manage_external_watchers)
  end

  def test_create
    assert_difference 'ExternalWatcher.where(issue_id: 1).count' do
      post :create, params: {issue_id: 1, external_watcher: {email: 'client@example.org'}}, xhr: true
    end
    assert_response :success
    assert_includes response.body, 'client@example.org'
  end

  def test_create_with_invalid_email_shows_the_error
    assert_no_difference 'ExternalWatcher.count' do
      post :create, params: {issue_id: 1, external_watcher: {email: 'nope'}}, xhr: true
    end
    assert_response :success
    assert_includes response.body, 'Email is invalid'
  end

  def test_create_without_javascript
    post :create, params: {issue_id: 1, external_watcher: {email: 'client@example.org'}}
    assert_redirected_to '/issues/1'
  end

  def test_create_requires_permission
    Role.find(1).remove_permission!(:manage_external_watchers)
    assert_no_difference 'ExternalWatcher.count' do
      post :create, params: {issue_id: 1, external_watcher: {email: 'client@example.org'}}, xhr: true
    end
    assert_response :forbidden
  end

  def test_destroy
    watcher = ExternalWatcher.create!(issue_id: 1, email: 'client@example.org')
    delete :destroy, params: {issue_id: 1, id: watcher.id}, xhr: true
    assert_response :success
    assert_not ExternalWatcher.exists?(watcher.id)
  end

  def test_destroy_is_scoped_to_the_issue
    watcher = ExternalWatcher.create!(issue_id: 2, email: 'client@example.org')
    delete :destroy, params: {issue_id: 1, id: watcher.id}, xhr: true
    assert_response :not_found
    assert ExternalWatcher.exists?(watcher.id)
  end
end

class ExternalWatchersSidebarTest < Redmine::ControllerTest
  tests IssuesController

  def setup
    User.current = nil
    @request.session[:user_id] = 2
    ExternalWatcher.create!(issue_id: 1, email: 'client@example.org')
  end

  def test_hidden_without_permission
    get :show, params: {id: 1}
    assert_response :success
    assert_select '#external-watchers', 0
  end

  def test_read_only
    Role.find(1).add_permission!(:view_external_watchers)
    get :show, params: {id: 1}
    assert_select '#external-watchers li', text: 'client@example.org'
    assert_select '#external-watchers form', 0
    assert_select '#external-watchers a.delete', 0
  end

  def test_manage
    Role.find(1).add_permission!(:manage_external_watchers)
    get :show, params: {id: 1}
    assert_select '#external-watchers form'
    assert_select '#external-watchers a.delete'
  end

  def test_displayed_below_the_core_watchers
    Role.find(1).add_permission!(:manage_external_watchers)
    get :show, params: {id: 1}
    assert_select '#sidebar #watchers ~ #external-watchers', 1
  end

  def test_not_displayed_on_the_edit_page
    Role.find(1).add_permission!(:manage_external_watchers)
    get :edit, params: {id: 1}
    assert_response :success
    assert_select '#external-watchers', 0
  end

  def test_issue_list_is_unaffected
    Role.find(1).add_permission!(:manage_external_watchers)
    get :index
    assert_response :success
    assert_select '#external-watchers', 0
  end
end
