require "test_helper"

class Admin::SettingsControllerTest < ActionDispatch::IntegrationTest
  setup { @admin = create_admin }

  test "a guest cannot reach the settings" do
    sign_in create_guest

    get admin_settings_path

    assert_redirected_to root_path
  end

  test "the admin edits the invitation" do
    sign_in @admin

    patch admin_settings_path, params: { settings: { partner_one: "Ana Sofía", dress_code: "Coctel" } }

    assert_redirected_to admin_settings_path
    assert_equal "Ana Sofía", WeddingSetting.get("partner_one")
    assert_equal "Coctel", WeddingSetting.get("dress_code")
  end

  test "keys outside the invitation are ignored" do
    sign_in @admin

    patch admin_settings_path, params: { settings: { partner_one: "Ana", smuggled_key: "value" } }

    assert_not WeddingSetting.exists?(key: "smuggled_key")
  end
end
