require_relative '../test_helper'

# Fixtures: dlopper (3) shows his email, jsmith (2) hides it, miscuser8 (8)
# is the only member of group "A Team" (10), used here as the staff group.
class UserDetailsVisibilityTest < Redmine::IntegrationTest
  STAFF = { 'staff_group_id' => '10' }

  def login_and_email_shown?(target_id, as: nil, password: as)
    log_user(as, password) if as
    get "/users/#{target_id}"
    assert_response :success
    login = css_select('div.splitcontentleft li').any? { |li| li.text.strip.end_with?(": #{User.find(target_id).login}") }
    [login, response.body.include?(User.find(target_id).mail)]
  end

  def api_user(target_id, as: nil)
    headers = as ? { 'X-Redmine-API-Key' => User.find(as).api_key } : {}
    get "/users/#{target_id}.json", headers: headers
    assert_response :success
    JSON.parse(response.body)['user']
  end

  test "anonymous sees neither login nor email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_equal [false, false], login_and_email_shown?(3)
    end
  end

  test "non-staff user sees neither login nor email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_equal [false, false], login_and_email_shown?(3, as: 'jsmith')
    end
  end

  test "staff group member sees login and email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_equal [true, true], login_and_email_shown?(3, as: 'miscuser8', password: 'foo')
    end
  end

  test "staff still do not see an email the user chose to hide" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_equal [true, false], login_and_email_shown?(2, as: 'miscuser8', password: 'foo')
    end
  end

  test "group membership grants nothing when no staff group is configured" do
    with_settings plugin_redmine_plugin_user_visibility: { 'staff_group_id' => '' } do
      assert_equal [false, false], login_and_email_shown?(3, as: 'miscuser8', password: 'foo')
    end
  end

  test "user sees own login and email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_equal [true, true], login_and_email_shown?(3, as: 'dlopper', password: 'foo')
    end
  end

  test "admin sees login and email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_equal [true, true], login_and_email_shown?(3, as: 'admin')
    end
  end

  test "settings page offers the groups with the configured one selected" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      log_user('admin', 'admin')
      get '/settings/plugin/redmine_plugin_user_visibility'
      assert_response :success
      assert_select 'select[name=?] option[selected][value="10"]', 'settings[staff_group_id]', text: 'A Team'
      assert_select '.user-visibility-missing-group', 0
    end
  end

  test "settings page warns when the configured group no longer exists" do
    with_settings plugin_redmine_plugin_user_visibility: { 'staff_group_id' => '999' } do
      log_user('admin', 'admin')
      get '/settings/plugin/redmine_plugin_user_visibility'
      assert_response :success
      assert_select '.user-visibility-missing-group', text: /999/
    end
  end

  test "atom feeds leave out the author's email except for staff" do
    issue = Issue.generate!(project_id: 1, author_id: 3, subject: 'Feed email check')
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      get "/projects/ecookbook/issues.atom"
      assert_response :success
      assert_includes response.body, issue.subject
      assert_not_includes response.body, 'dlopper@somenet.foo'

      get "/projects/ecookbook/issues.atom", params: { key: User.find(8).atom_key }
      assert_response :success
      assert_includes response.body, '<email>dlopper@somenet.foo</email>'
    end
  end

  test "api: anonymous gets neither login nor mail" do
    with_settings rest_api_enabled: '1', plugin_redmine_plugin_user_visibility: STAFF do
      user = api_user(3)
      assert_equal 'Dave', user['firstname']
      assert_not user.key?('login')
      assert_not user.key?('mail')
    end
  end

  test "api: non-staff user gets neither login nor mail" do
    with_settings rest_api_enabled: '1', plugin_redmine_plugin_user_visibility: STAFF do
      user = api_user(3, as: 2)
      assert_not user.key?('login')
      assert_not user.key?('mail')
    end
  end

  test "api: staff group member gets login and mail" do
    with_settings rest_api_enabled: '1', plugin_redmine_plugin_user_visibility: STAFF do
      user = api_user(3, as: 8)
      assert_equal 'dlopper', user['login']
      assert_equal 'dlopper@somenet.foo', user['mail']
    end
  end

  test "api: admin still gets a hidden mail, as in core" do
    with_settings rest_api_enabled: '1', plugin_redmine_plugin_user_visibility: STAFF do
      user = api_user(2, as: 1)
      assert_equal 'jsmith', user['login']
      assert_equal 'jsmith@somenet.foo', user['mail']
    end
  end
end
