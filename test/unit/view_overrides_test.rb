require_relative '../test_helper'

# The plugin's users/show views are copies of core's with only the login line
# changed (the email is hidden through UserPreference#hide_mail). Undoing that
# edit must give core's file back exactly, so a Redmine upgrade that touches
# either view fails here instead of the plugin silently serving a stale copy.
class ViewOverridesTest < ActiveSupport::TestCase
  EDITS = {
    'show.html.erb' => [
      ["  <% if RedminePluginUserVisibility.details_visible?(@user) %>\n" \
       "  <li><%=l(:field_login)%>: <%= @user.login %></li>\n" \
       "  <% end %>\n",
       "  <li><%=l(:field_login)%>: <%= @user.login %></li>\n"]
    ],
    'show.api.rsb' => [
      ["  api.login      @user.login if RedminePluginUserVisibility.details_visible?(@user)\n",
       "  api.login      @user.login\n"]
    ]
  }

  EDITS.each do |file, edits|
    test "users/#{file} is core's with only the login edit" do
      plugin = File.read(File.expand_path("../../app/views/users/#{file}", __dir__))
      core = File.read(Rails.root.join('app/views/users', file))
      edits.each do |ours, theirs|
        assert_equal 1, plugin.scan(ours).size, "edit not found once in #{file}: #{ours}"
        plugin = plugin.sub(ours, theirs)
      end
      assert_equal core, plugin
    end
  end
end
