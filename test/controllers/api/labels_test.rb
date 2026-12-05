require "test_helper"

class Api::LabelsTest < ActionDispatch::IntegrationTest
  setup do
    @me = users(:one)
    @other = users(:two)
    @mine = @me.ratings.create!(illustration_id: "ill-1", level: 2, name: "Forest")
    @theirs = @other.ratings.create!(illustration_id: "ill-2", level: 3, name: "Island")
  end

  test "labels are created on the fly and shared between users" do
    sign_in_as @other
    put labels_api_rating_path("ill-2"), params: { names: [ "Terrain", " landscape  art " ] }, as: :json
    assert_response :success
    assert_equal [ "Terrain", "landscape art" ].sort, response.parsed_body["labels"].sort

    sign_in_as @me
    put labels_api_rating_path("ill-1"), params: { names: [ "terrain" ] }, as: :json
    assert_equal [ "Terrain" ], response.parsed_body["labels"], "reuses the existing label, ignoring case"
    assert_equal 2, Label.count

    get api_labels_path, as: :json
    assert_equal({ "Terrain" => 2, "landscape art" => 1 }, response.parsed_body.to_h { |l| [ l["name"], l["count"] ] })

    get api_state_path, as: :json
    assert_equal [ "Terrain" ], response.parsed_body["ratings"].sole["labels"]
  end

  test "only my own favorites can be labeled" do
    sign_in_as @me
    put labels_api_rating_path("ill-2"), params: { names: [ "Terrain" ] }, as: :json
    assert_response :not_found
  end

  test "removing a favorite drops its labels but keeps the label" do
    sign_in_as @me
    put labels_api_rating_path("ill-1"), params: { names: [ "Terrain" ] }, as: :json
    delete api_rating_path("ill-1"), as: :json
    assert_equal 0, RatingLabel.count
    assert Label.named("terrain")
  end

  test "changing the hearts keeps the labels" do
    sign_in_as @me
    put labels_api_rating_path("ill-1"), params: { names: [ "Terrain" ] }, as: :json
    put api_rating_path("ill-1"), params: { level: 3 }, as: :json
    assert_equal [ "Terrain" ], response.parsed_body["labels"]
  end

  test "rejects overly long names" do
    sign_in_as @me
    put labels_api_rating_path("ill-1"), params: { names: [ "x" * 31 ] }, as: :json
    assert_response :unprocessable_entity
  end

  test "favorites links open the explorer" do
    sign_in_as @me
    get favorites_path(username: "two")
    assert_response :success
    get favorites_path
    assert_response :success
  end
end
