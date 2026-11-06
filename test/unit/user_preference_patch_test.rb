require_relative '../test_helper'

# Fixtures: dlopper (3) shows his email, jsmith (2) hides it, miscuser8 (8) is
# the only member of group "A Team" (10), used here as the staff group.
class UserPreferencePatchTest < ActiveSupport::TestCase
  STAFF = { 'staff_group_id' => '10' }

  def hide_mail_of(user_id, viewer)
    User.current = viewer
    User.find(user_id).pref.hide_mail
  ensure
    User.current = nil
  end

  test "reads as hidden for anonymous and non-staff viewers" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert hide_mail_of(3, User.anonymous)
      assert hide_mail_of(3, User.find(2))
    end
  end

  test "reads the user's own choice for staff, self and admins" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_not hide_mail_of(3, User.find(8))
      assert_not hide_mail_of(3, User.find(3))
      assert_not hide_mail_of(3, User.find(1))
      assert hide_mail_of(2, User.find(8))
    end
  end

  test "is never written back" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      User.current = User.anonymous
      pref = User.find(3).pref
      pref.others = pref.others.merge(no_self_notified: true)
      pref.save!
      User.current = nil
      assert_equal false, UserPreference.where(user_id: 3).pick(:hide_mail)
    end
  end

  test "an unsaved user's preference keeps its own value" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF, default_users_hide_mail: '0' do
      User.current = User.anonymous
      assert_not User.new.pref.hide_mail
    end
  end
end
