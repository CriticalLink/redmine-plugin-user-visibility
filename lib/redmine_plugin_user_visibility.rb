module RedminePluginUserVisibility
  # Whether +viewer+ may see +user+'s login and email: admins, the user
  # themselves, and members of the staff group chosen in the plugin
  # settings. Everyone else still sees the profile, minus those fields.
  def self.details_visible?(user, viewer = User.current)
    viewer == user || sees_all_details?(viewer)
  end

  # Whether +viewer+ may see every user's login and email.
  def self.sees_all_details?(viewer)
    viewer.admin? || staff?(viewer)
  end

  def self.staff?(viewer)
    group_id = Setting.plugin_redmine_plugin_user_visibility['staff_group_id'].to_i
    group_id.positive? && viewer.logged? && viewer.group_ids.include?(group_id)
  end
end
