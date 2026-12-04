require "test_helper"

class Api::CollectionsTest < ActionDispatch::IntegrationTest
  setup do
    @me = users(:one)
    @other = users(:two)
    @other.ratings.create!(illustration_id: "ill-9", level: 3, name: "Serra Angel", artist: "Douglas Shuler")
  end

  test "private favorites are not listed nor readable" do
    sign_in_as @me
    get api_collections_path, as: :json
    assert_equal [], response.parsed_body
    get api_collection_path("two"), as: :json
    assert_response :not_found
  end

  test "shared favorites are listed by username, without email" do
    @other.update!(share_favorites: true)
    sign_in_as @me
    get api_collections_path, as: :json
    assert_equal [ { "username" => "two", "count" => 1 } ], response.parsed_body
    refute_includes response.body, @other.email_address

    get api_collection_path("TWO"), as: :json
    assert_response :success
    assert_equal [ [ "ill-9", 3 ] ], response.parsed_body.map { |c| [ c["ill"], c["level"] ] }
  end

  test "updates the profile" do
    sign_in_as @me
    patch api_profile_path, params: { username: "two" }, as: :json
    assert_response :unprocessable_entity
    assert_match(/already been taken/, response.parsed_body["error"])

    patch api_profile_path, params: { username: "" }, as: :json
    patch api_profile_path, params: { share: true }, as: :json
    assert_response :unprocessable_entity

    patch api_profile_path, params: { username: "Ana_42", share: true }, as: :json
    assert_response :success
    assert_equal({ "username" => "Ana_42", "share" => true }, response.parsed_body)
  end

  test "sign up requires a username" do
    post registration_path, params: { user: { email_address: "new@example.com", password: "password1", password_confirmation: "password1" } }
    assert_response :unprocessable_entity
    post registration_path, params: { user: { email_address: "new@example.com", username: "newbie", password: "password1", password_confirmation: "password1" } }
    assert_redirected_to root_path
  end
end
