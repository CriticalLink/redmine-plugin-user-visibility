require_relative '../test_helper'

class UsersControllerTest < Redmine::ControllerTest
  fixtures :users

  setup do
    @admin = User.find(1)
    @user_john = User.find(2)
    @user_jill = User.find(3)
  end

  test "admin should be able to view any user profile" do
    @request.session[:user_id] = @admin.id
    get :show, params: { id: @user_john.id }
    assert_response :success
    assert_template :show
  end

  test "user should be able to view own profile" do
    @request.session[:user_id] = @user_john.id
    get :show, params: { id: @user_john.id }
    assert_response :success
    assert_template :show
  end

  test "non-admin user should not be able to view another user profile" do
    @request.session[:user_id] = @user_john.id
    get :show, params: { id: @user_jill.id }
    assert_response :forbidden
  end

  test "anonymous user should not be able to view any user profile" do
    get :show, params: { id: @user_john.id }
    assert_response :forbidden
  end
end
