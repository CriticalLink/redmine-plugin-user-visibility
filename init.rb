require_relative 'lib/user_visibility_restriction'

Redmine::Plugin.register :redmine_plugin_user_visibility_restriction do
  name 'Redmine User Visibility Restriction'
  author 'Jonathan Cormier'
  description 'Restricts user profile visibility to admins and the user themselves'
  version '1.0.0'
  url 'https://gitlab.syr.criticallink.com/critical-link/it/redmine-plugin-user-visibility'
  author_url 'https://www.criticallink.com'
end
