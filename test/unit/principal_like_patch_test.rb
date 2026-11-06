require_relative '../test_helper'

# Principal.like (behind the watcher, mention, member and zenedit user
# autocompletes) also matches email addresses. For viewers who may not see
# emails that would confirm a guessed address, so they match on login and
# name only. Fixtures: dlopper (3) is Dave Lopper, dlopper@somenet.foo;
# miscuser8 (8) is the only member of group "A Team" (10), the staff group.
class PrincipalLikePatchTest < ActiveSupport::TestCase
  STAFF = { 'staff_group_id' => '10' }

  def like_ids(q, viewer)
    User.current = viewer
    User.like(q).pluck(:id)
  ensure
    User.current = nil
  end

  test "non-staff cannot match a user by email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_not_includes like_ids('dlopper@somenet', User.find(2)), 3
      assert_not_includes like_ids('somenet.foo', User.anonymous), 3
    end
  end

  test "non-staff still match by login and name" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_includes like_ids('dlopp', User.find(2)), 3
      assert_includes like_ids('Dave Lopper', User.find(2)), 3
      assert_includes like_ids('lopper dave', User.find(2)), 3
    end
  end

  test "staff and admins still match by email" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      assert_includes like_ids('dlopper@somenet', User.find(8)), 3
      assert_includes like_ids('dlopper@somenet', User.find(1)), 3
    end
  end

  test "works through an association relation" do
    with_settings plugin_redmine_plugin_user_visibility: STAFF do
      User.current = User.find(2)
      assert_empty Project.find(1).users.like('dlopper@somenet').to_a
      assert_includes Project.find(1).users.like('dlopper').to_a, User.find(3)
    ensure
      User.current = nil
    end
  end
end
