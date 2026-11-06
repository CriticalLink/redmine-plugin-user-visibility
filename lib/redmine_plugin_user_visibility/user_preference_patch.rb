module RedminePluginUserVisibility
  # Every place Redmine (or a plugin) shows a user's email first checks
  # user.pref.hide_mail: the profile page, the users API, Atom feeds,
  # additionals' user macros. Reading it as true for viewers who may not see
  # the user's details hides the email everywhere at once. Only the reader
  # changes, so the stored choice is never overwritten.
  module UserPreferencePatch
    def hide_mail
      return super if user.nil? || user.new_record?

      super || !RedminePluginUserVisibility.details_visible?(user)
    end
  end
end
