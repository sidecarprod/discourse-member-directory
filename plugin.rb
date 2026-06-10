# frozen_string_literal: true

# name: discourse-member-directory
# about: Replaces the user directory with a configurable member card grid
# version: 0.1.0
# authors: Your Organization
# url: https://github.com/sidecarprod/discourse-member-directory

register_asset "stylesheets/common/member-directory.scss"

after_initialize do
  # Expose custom user fields to the directory API if needed
end
