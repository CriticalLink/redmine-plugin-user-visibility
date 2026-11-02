module RedminePluginUserVisibility
  # Whether +viewer+ may see +user+'s login and email on the profile page and
  # in the users API: admins, the user themselves, and members of the staff
  # group chosen in the plugin settings. Everyone else still sees the profile,
  # minus those two fields.
  def self.details_visible?(user, viewer = User.current)
    viewer.admin? || viewer == user || staff?(viewer)
  end

  def self.staff?(viewer)
    group_id = Setting.plugin_redmine_plugin_user_visibility['staff_group_id'].to_i
    group_id.positive? && viewer.logged? && viewer.group_ids.include?(group_id)
  end
end
