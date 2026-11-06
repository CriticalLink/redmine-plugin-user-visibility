Redmine::Plugin.register :redmine_plugin_user_visibility do
  name 'Redmine User Visibility Restriction'
  author 'Jonathan Cormier'
  description 'Hides user logins and emails from everyone except admins, the user, and a staff group'
  version '2.1.0'
  url 'https://github.com/CriticalLink/redmine_plugin_user_visibility'
  author_url 'https://www.criticallink.com'

  requires_redmine version_or_higher: '6.1.0'

  settings default: { 'staff_group_id' => '' },
           partial: 'settings/redmine_plugin_user_visibility'
end

Rails.application.config.after_initialize do
  UserPreference.prepend RedminePluginUserVisibility::UserPreferencePatch
end
