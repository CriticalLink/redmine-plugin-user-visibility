module UserVisibilityRestriction
  module UsersControllerPatch
    def self.prepended(base)
      base.before_action :check_user_visibility, only: :show
    end

    private

    def check_user_visibility
      # Allow if current user is admin or viewing their own profile
      unless User.current.admin? || User.current == @user
        render_403
      end
    end
  end
end

if defined?(UsersController)
  UsersController.prepend(UserVisibilityRestriction::UsersControllerPatch)
end
