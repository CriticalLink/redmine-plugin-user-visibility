require_relative 'lib/user_visibility_restriction'

Redmine::Plugin.register :user_visibility_restriction do
  name 'User Visibility Restriction'
  author 'Your Name'
  description 'Restricts user profile visibility to admins and the user themselves'
  version '1.0.0'
  url 'https://example.com/plugins/user_visibility_restriction'
  author_url 'https://example.com'
end
