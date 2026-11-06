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

# Redmine loads init.rb from a to_prepare hook, so this runs again after every
# code reload, against the freshly loaded classes.
unless UserPreference < RedminePluginUserVisibility::UserPreferencePatch
  UserPreference.prepend RedminePluginUserVisibility::UserPreferencePatch
end
unless Principal.singleton_class < RedminePluginUserVisibility::PrincipalLikePatch
  Principal.singleton_class.prepend RedminePluginUserVisibility::PrincipalLikePatch
end
